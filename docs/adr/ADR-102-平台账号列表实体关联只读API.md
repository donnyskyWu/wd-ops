# ADR-102 平台账号列表实体关联只读 API（附录）

**状态**：已接受 · **日期**：2026-11-25 · **关联**：ADR-098、ADR-056

## 背景

平台账号列表列点击（公司 / 实名人 / IP 组 / 手机 / 持有人 / 运营人）需在弹窗内展示与列表场景一致的关联资产 Tab，部分实体原先无 `linked-assets` 聚合接口。

## 决策

### 新增只读端点

| 方法 | 路径 | 权限 | 聚合键 |
|------|------|------|--------|
| GET | `/admin-api/ops/ip-group/{id}/linked-assets` | `ops:ip-group:list` | `ip_group_id`：平台账号、个微、**企微员工**、设备、手机（ADR-106 修订） |
| GET | `/admin-api/ops/user/{userId}/linked-assets` | `ops:platform-account:list` | 持有人/运营人：`oa_account.holder_user_id` / `operator_user_id`；个微/企微 `manager_user_id`；手机 `keeper_id`；设备 `assignee_user_id` |

### 既有端点扩展

- **公司** `GET /admin-api/ops/company/{id}/linked-assets`：增加 `realnames[]`（`oa_realname.company_id`），供列表弹窗展示「实名人」分区。
- **手机** `GET /admin-api/ops/phone/{id}/linked-assets`：响应增加 `realnameId`、`realName`（只读回显）；补齐 `@PreAuthorize('ops:phone:list')`。

### 未纳入

- 实名人关联 **设备**：`oa_device` 无 `realname_id`（ADR-098），不扩展。
- 无新 Flyway：查询沿用现有外键列，不新增索引。

### 前端

- 统一 `LinkedAssetsPanel` + `preset`（`company-entity` / `realname-entity` / `ip-group-entity` / `user-entity` / `phone-entity`）控制分区与空态。
- 平台账号列表：`phoneId` 列 + `PhoneViewDialog`。

## 后果

- 租户隔离与 1504 校验与各 Service `linkedAssets` 一致。
- 用户 ID SSOT = Football `system_users.id`；写入侧不变，本 ADR 仅读聚合。