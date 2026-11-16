# 2026-10-25 审批详情、筛选与直播业务关联

本轮把钉钉审批镜像里的结构化表单整理为可读明细；不改写钉钉原始审批，不代替钉钉审批流，不自动确认成本或付款。

## 部署顺序

1. 在 `shenyu-ops` 执行 `sql/mysql/updates/20261025_oa_cost_links.sql`（可重复执行、只新增表）。
2. 根任务的 `20261025_roi_approval_field_map.sql` 独立维护钉钉控件映射；请按其说明执行，保留已有映射。
3. 发布后端，再发布配套前端。Java 编译保留 `-parameters`。
4. 验证新表结构、真实管理员登录财务/出纳列表、旧审批明细、关联保存及当前角色/租户限制。

回退时先回退应用。保留新增表及已写入的业务关联、审计记录；不删原始镜像或已有账务数据。

## 接口

- `GET /admin-api/ops/oa/bootstrap?domain=finance` 新增 `filters`：`anchors`、`sessions`、`accounts`、`originators`、`approvers`、`categories`。数据来自当前租户、当前权限范围和已同步真实审批；不是创建员工或授予权限。
- `GET /instances` 增加 `anchorId`、`category`、`originatorId`、`approverId`、`sessionId`，兼容 `authorId`、`feeType`、`originatorUserId`、`approverUserId`。筛选互为交集，匹配后分页并返回准确总数。抄送人不作为审批人。
- `GET /instances/{id}` 继续返回 `fields`，表格字段增加 `rows:[{lineKey,fields}]`，附件只给可读名称/类型/大小；银行卡号和原始提供方 JSON 不返回。原件仍通过钉钉查看。历史 `payload_json` 在读取时解析，无须重同步旧审批。
- 列表与详情增加 `amountStateLabel`、`createdAtDisplay/Precision/Note/Zone`、`originatorId`、`categories/categoryNames`、`anchorIds/anchorNames`、`projectNames`、`associations`、`sessionIds`。原 `amount` 与 `amountState` 保留，不把申请额当付款额。
- 有时区的时间按北京时间转换，分钟精度不补造秒；无时区的时间保留其原本时刻并标注。日期筛选按相同的展示日期，例如 `2026-10-25T19:01Z` 展示和筛选日期为 `2026-10-26 03:01`。
- `POST /instances/{id}/associations`：`{domain:'finance',items:[{lineKey,anchorId,category,project,sessionId?,accountId?,amount?}]}`。仅总管理员/财务可保存，出纳、运营经理和只读用户不能改写。支持一笔审批多明细、多主播、多场次；`items:[]` 明确解除本地关联。单笔最多 100 条、lineKey 唯一；金额合计不超过已知申请额。关联对象需是本租户真实、可读、主播匹配的台账。账号采购必须选具体账号，但不要求绑定场次。

固定分类：`contractor` 兼职运营、`realname` 兼职实名、`traffic` 投流、`account` 账号采购、`license` 营业执照、`fish` 鱼塘、`other` 其他。原费用表仍沿用既有财务审核、确认、付款流程。

已有钉钉原文里填写的“关联主播”、“费用类型”或“费用类别”可供筛选；原文里的“直播编号”只按当前租户真实 `business_key` 唯一匹配，再执行场次读取、主播 ID 与抖音账号校验。已有 `roi_record_id` 仅接受真实可读的费用或场次，费用还需核验主播/账号与场次一致。投影来源分别标为 `dingtalk_field`、`legacy_record`，手动保存标为 `manual`，同明细行手动配置优先。表格行继承表头业务字段，各行可以明确不同主播/编号，不合并成一场。冲突、不存在、无权限、重复编号只返回待核对提示。不按标题、名字或相似时间猜场次；这些关联均不自动计成本或付款。

直播台账保存同时拒绝只填下播时间不填开播时间；原先的直播日期一致、下播晚于开播、账号状态、主播授权和开播 IP 校验继续执行。

## 验证

- `OpsOaPresentationChecks`：151 条断言，执行真实投影、详情、列表筛选、关联校验及保存路径；使用离线伪 DB 和伪事务，禁止真实钉钉 API、生产 DB 和账务写入。
- `OpsOaAdminBindingChecks`：325 条断言，原管理员/财务/出纳本地读取与个人钉钉发起隔离，增加目录/关联查询仍受租户约束的回归。
- `RoiApprovalPermissionsChecks`：个人可发起权限交集、未知状态关闭及分页回归通过。
- 新增表、接口接通及钉钉模板发布结果以部署后的真实验证回执为准；离线断言不表示真实审批、付款已执行。

## 专用钉钉模板及本轮映射

4个专用模板已保留原控件ID和原流程更新并回读，当前839个未删除主播档案选项完整。原通用费用报销模板因管理接口未返回完整控件结构，本轮未覆盖。

`20261025_roi_approval_field_map.sql`同时为现有4个roi_process补author_selection/project_name/实际直播起止时间/分摊主播及分类字段，并将已通过企业App Token读取验证的4个专用模板登记进财务OA目录。无新增个人角色、无以模板可见性授予后台业务权限。租户1与当前组织、processCode和既有启用映射必须匹配；存在不同值冲突先列清单，不覆盖。

后台发起使用真实台账主播、项目和场次起止时间生成这些字段；清款和付款的每行各自保留主播及费用类别。没有直播结束时间时不伪造；真实收款、审批与付款仍走原专用流程。
