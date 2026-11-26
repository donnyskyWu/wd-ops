# ADR-096：资产盘点 IP 组维度挂接（P0）

**状态**：已接受  
**日期**：2026-11-24  
**关联**：各资产盘点表.xlsx gap · PRD-M4 FR-M4-003 / FR-M4-006 · ADR-094 · Flyway `V228__ops_asset_ip_group.sql`

## 背景

平台账号（`oa_account`）已有 `ip_group_id` 与 `IpGroupTreeSelect`。Excel 盘点 Sheet「IP组」要求手机、个微、企微员工与平台账号对齐，可按 IP 组筛选与归档。

## 决策

1. **Schema**：为 `oa_phone`、`oa_personal_wechat_account`、`oa_wework_employee` 增加可空 `ip_group_id BIGINT`，租户索引 `(tenant_id, ip_group_id)`。
2. **校验**：写入时若 `ipGroupId` 非空，`assertIpGroupInTenant`（存在 + 同租户），语义对齐 `DeviceServiceImpl`，**不**强制 `assertIpGroupAccessible`（可选字段）。
3. **API**：三实体 list 增加可选 query `ipGroupId`；分页响应增加 `ipGroupId` + `ipGroupName`。
4. **前端**：`PhoneManage`、`PersonalAccountManage`（个微 / 企微员工）表单与列表使用 `IpGroupTreeSelect`（`scope="accessible"`）。
5. **Out of scope**：Excel 批量导入、密码列、三方关联、好友数 SSOT、资产总览聚合改造。

## 后果

- 历史行 `ip_group_id` 为 NULL，不影响现有 CRUD。
- 列表按 IP 组筛选为精确匹配，不含子组展开（与设备管理一致）。

## 参考

- `docs/product/PRD-M4-账号管理.md` §4.3 / §4.6（2026-11-24 增补）
- `docs/product/PRD-公司资产管理-整合.md` §4.5