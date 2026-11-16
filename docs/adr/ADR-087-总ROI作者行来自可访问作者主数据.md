# ADR-087：总ROI 作者行来自可访问作者主数据

| 项 | 值 |
|---|---|
| 状态 | 已采纳（2026-11-12 用户确认） |
| 关联 | `RoiAnalysisService.authors` · `RoiService.listAnalysisAuthors` · `MemberAuthorReadService.listPermitted` · `PayOrderApi.pageForOps` |

## 背景

总ROI（`GET /admin-api/ops/roi/analysis`，作者维度）原先在全量权限下用 `listAuthorOptions`：只要 `roi_author_scope`、`roi_record`、`oa_ip_group_anchor_rel` 里已有作者，就只展示这些 id。没有订单、没有成本的作者不会出现。租户作者主数据远大于这份名单。

`listAuthorOptions` 还被直播作业、资金与成本、治理等下拉共用。那些下拉仍只要「已经出现在记录上的人」。

## 决策

1. **总ROI 作者行**单独走 `RoiService.listAnalysisAuthors`，不改 `listAuthorOptions`。
2. **allData**：作者集合 = 当前用户的 member `getPermittedList`（超管 / 租户管理员时为该租户作者主数据）。不直连 `author_user`。
3. **非 allData**：作者集合仍是 `authorScope()`（分配、IP 组负责人、只读委派，并与原生作者边界取交）。不把租户全集放进来。
4. **没有订单、没有成本的作者仍占一行**。收入、已确认成本、费用后余额沿用原有 0；成本为 0 时回收倍数仍为空（原公式不除以 0）。直播场次没有记录时为 0。
5. **筛选**（`authorId` / `authorIds`）只接受上述集合内的作者。
6. **收入**：作者数超过分析页默认条数（20）时，按营收时间窗调用现有 `pageForOps`（不传 `authorId`）一次汇总；不在集合内的订单不计入。不按作者扇出。不超过 20 人，或点开单一作者的订单明细时，仍用原来的按作者拉取。不新增支付接口。
7. **分页**仍用请求里的 `page` / `pageSize`（页面默认 20）。`total` 为本次作者行数（若有未归属成本则多一行），后面的页继续是 0，而不是只返回已有 ROI 记录的人。
8. **投产分析的作者筛选与总ROI行使用同一可访问作者主数据。** `GET /admin-api/ops/roi/analysis/options` 的 `authors` 走 `listAnalysisAuthors`（总ROI、作者（主播）、投入产出报表、直播场次的作者/主播条件下拉读这份名单）。资金与成本、治理，以及直播作业列表上的主播筛选，仍用 `listAuthorOptions`，不改 `GET /ops/roi/bootstrap` 的 `authors`。新增直播场次的主播使用同一可访问作者主数据。

## 后果

全量用户的总ROI 行数、以及投产分析页的作者（主播）筛选，与可访问作者主数据一致。汇总金额会包含原先被名单漏掉的作者。其他作业页下拉仍只含已出现在记录上的作者（新增直播场次的主播除外）。支付侧仍是按 `create_time` 拉单、按 `pay_time` 计入。
