# 作者责任与唯一费用基础层

适用：`football-selfhost` profile，基线 `c007e98e652c2453ea47b899217a90c489e7c561`。以下接口统一有 `/admin-api` 前缀。时间为 Asia/Shanghai 业务本地时间；新增业务 DATETIME 与原账号归属历史兼容，操作日志继续存 UTC。

## 1. 责任历史

基础路径 `/ops/roi/responsibility`：

| 方法/路径 | 合同 |
|---|---|
| GET bootstrap | authors、operators、capabilities.read/manage、timezone、note；ID均为字符串 |
| GET page | authorId/authorIds（逗号多选，二者同时传为交集）、operatorUserId、startDate/endDate、state、pageNo/pageSize；返回 list/total |
| GET detail/{id} | assignment、accounts、historyCoverage；账号领用有其自己的 id/version |
| GET accounts | authorId、可选 at 完整时刻；仅列该时刻有账号作者历史证明的ROI账号 |
| GET conflicts | authorId、startsAt、可选 endsAt/excludeId；返回 valid/conflicts；不代替提交事务检查 |
| POST assignments | authorId、operatorUserId、startsAt、可选 endsAt/accountIds、reason/evidence |
| POST handover | id/version、at、newOperatorUserId、reason/evidence |
| POST close | id/version、endsAt、reason/evidence |
| POST void | id/version、reason/evidence；原因与依据均必填，责任及其子领用逻辑作废 |
| POST accounts/claim | assignmentId/version、accountIds、可选 startsAt/endsAt、reason/evidence |
| POST accounts/return | **领用记录** id/version、endsAt、reason/evidence |

责任行：id、authorId/authorName、operatorUserId/operatorName、startsAt/endsAt、state、version、reason/evidence。领用行另有 accountId/accountName/assignmentId。state 只有 ACTIVE、VOID；已结束的有效历史仍为 ACTIVE，是否结束由 endsAt 判断。

规则：

- 写入需 MANAGER/ACCOUNT（或 ADMIN/OWNER）且在请求者作者范围内；运营必须是本租户有效后台员工。分配经营责任不会授予该员工角色或数据权限。
- 每个作者的有效责任区间不重叠，使用 `[startsAt, endsAt)`；NULL结束表示无限期。采用专用READ_COMMITTED审计写事务，接口禁止嵌入其他业务事务（共享RoiService事务隔离不变）。先锁已有作者行，再按账号编号排序锁账号行，最后变更领用关系；等待作者锁后区间检查及账号枚举必须读取最新已提交状态，避免审计角色查询建立旧快照造成遗漏。
- 账号领用是作者责任内的子区间；后续领用默认从现在开始，不倒填父任职起点。交接保留各账号原定归还时间和未来子区间。
- 旧账号作者历史缺失时不借用当前作者证明过去。先通过原账号生命周期保存核验后的当前归属，历史缺口仍保留。只登记作者责任可以不选择账号。
- 原 `RoiAccountLifecycleService.captureAccountSave` 同事务调用关闭领用钩子：账号换作者后，旧领用在变更时刻截止；未来旧领用作废。作者经营责任继续存在，避免账号停用后作者收入丢失。
- 当前有效领用变动会同事务投影 oa_account.operator_user_id。holder_user_id 是独立持有人字段：不由经营领用自动改写，即使与旧运营同人也不能推断没有独立保管责任。归还/作废只清除仍等于原责任运营的operator，不覆盖已被外部改成第三人的运营字段；这种冲突明确显示OUT_OF_SYNC。两字段均引用 Football system_users.id（现有DO为Long；原账号服务亦分别校验、规范这两个字段）。
- 纯过去/纯未来区间不改现任；未来自然生效/结束不通过GET改档。领用详情返回 authoritativeOperatorUserId/Name、masterOperatorUserId、masterHolderUserId、projectionStatus/Notice；旧字段仅是当前档案快照，ROI运营核算始终使用有效历史。独立保管人不是经营运营；新旧档案冲突或主档映射不唯一须显式核对，不能自动选一个人。
- 回填/修订过去区间需可核对依据；整段误填可先 VOID 再登记正确区间，原记录与审计保留。

报表Java合同：

```java
responsibility.reportIntervals(LocalDateTime fromInclusive,
    LocalDateTime toExclusive, Set<String> authorIdsOrNull)
```

返回完整授权区间（不受5000条限制）；不生成当前人员的历史快照。

## 2. 唯一费用及来源

基础路径 `/ops/roi/cost-ledger`：

| 方法/路径 | 合同 |
|---|---|
| GET bootstrap | authors/operators、capabilities.read/manage、sourceTypes、note |
| GET page | authorId、operatorUserId、startDate/endDate、sourceType/status、pageNo/pageSize；list/total/summary |
| GET detail | sourceType/sourceId；cost/sources/attribution |
| GET duplicates | sourceType/sourceId；相同账号同金额±7日的提示列表，不自动合并 |
| POST link | sourceType/sourceId、canonicalType/canonicalId、sourceHash/canonicalHash、reason；已有关系必须带其 version |
| POST unlink | 关系 id/version、reason；保留关系行，state=UNLINKED |
| POST attribution | sourceType/sourceId/sourceHash、可选 version/authorId/operatorUserId/occurredAt、reason/evidence |

两类费用事实：

1. ACCOUNT_COST：既有 `oa_account_cost`；未删除、金额大于0、有发生日即可有效。使用 cost_date；旧记录仅回退既存 pay_date 并标明 legacy_pay_date。LEGACY/UNPAID/PAID 不是成本确认条件；登记付款不会改变费用核心hash。
2. ROI_EXPENSE：`roi_record.kind=expense` 且 status=confirmed、recognizedAmount>0；发生日优先 actualOccurredDate，否则 occurredDate。实际核销、付款、清款和退款记录不再另加一笔费用。

不复制金额到账外新表；新 `roi_cost_source` 将同笔费用的多条来源显式指向一个规范原账。规范身份 `expenseId=canonicalType:canonicalId`，来源唯一键 tenant/sourceType/sourceId。数值源ID须规范正整数，ROI源须规范小写UUID；禁止自身、环和来源链。金额必须一致，分摊继续在原业务入口办理。已有审批“关联手工成本”仍复用原API，因此一个原账行天然只算一次。

来源或规范费用核心hash变化、删除、冲销时，统一归集标记 SOURCE_CHANGED 并冻结，财务核对后按当前关系version重新关联。不会自动解除关系使两边重复计费。归属覆盖也受来源hash约束；变化后须重核。link/unlink先锁 roi_sequence 的租户内 COST_SOURCE_GRAPH 哨兵行，再锁费用/关系；链环检查使用FOR UPDATE当前读，避免REPEATABLE READ下旧快照遗漏刚提交的边。哨兵在首次显式写请求时创建，不修改任何费用事实。

报表Java合同：

```java
ledger.reportRows(String startDateInclusive, String endDateInclusive,
    Set<String> authorIdsOrNull)
```

返回源行 key/sourceType/sourceId/sourceHash、expenseId、canonicalType/canonicalId、amount/canonicalAmount（十进制字符串）、costDate/dateBasis/costType/period、authorId/authorName、accountId/roiAccountId/accountKey/accountName、operatorUserId/operatorName、occurredAt、attributionStatus、eligible/status、warnings、duplicateSource/sourceCount。只汇总 **eligible=true**；LINKED_SOURCE 为已去重凭据，SOURCE_CHANGED/PENDING用于完整度。金额待核对汇总按规范expenseId去重并固定取canonicalAmount，规范源物理缺失时不猜金额，另返回summary.pendingUnknownCount。

作者优先使用原财务快照；缺失时只使用覆盖费用整日且唯一的账号作者历史。运营按已核实发生时刻或财务责任快照；仅有DATE时，必须整天由同一运营连续负责才自动归属。同日交接、空档、历史缺失保持待归属，不把日期造为零点事件。

写关联/财务归属仅 FINANCE（或ADMIN/OWNER）。只读沿用作者范围及现有财务/出纳全局财务范围；最终作者归属用于列表与详情同样授权。来源候选、原审批payload、银行备注不在此接口返回。

## 3. SQL、日志及验证限制

先执行既有ROI、审批成本、20261026操作日志SQL，再执行 `sql/mysql/updates/roi_author_cost_foundation_20261029.sql`，最后发布Java。MySQL8.0.29+；四个新关系表、8个I/U审计触发器，不导入历史业务数据。回退见同名md；优先回退应用并保留新增表/日志，不删除已产生的责任或财务证据。

操作日志可按新表名 recordType + 记录 id 查询；责任module=account、费用module=finance。只投影结构白名单前后值，reason/evidence自由原文不进新操作日志。

本基础层未自动并入旧 author_cost/oa_order_attribution；这些旧cost必须先核对真实费用身份，不能直接全表相加。当前统一读取不截断总账，但会读取相关原事实及历史进行Java归集；大租户仍需结合执行计划与数据量评估聚合/索引性能。

已做隔离javac与无数据库纯逻辑检查；未执行DDL、业务确认、实际付款、真实审批或线上同步。数据库并发、触发器及真实员工范围需由统一隔离联调验收覆盖。
