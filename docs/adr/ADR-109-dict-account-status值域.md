# ADR-109：`dict_account_status` 平台账号状态值域

| 项 | 内容 |
|----|------|
| 状态 | 已采纳 |
| 日期 | 2026-11-26 |
| 关联 | `oa_account.status`、M4 平台账号管理、ADR-078（`shortVideoStatus`/`liveStatus` 为抖快原文字段） |

## 背景

业务要求平台账号 **状态**（`oa_account.status`）使用统一字典 `dict_account_status`，与抖快 **短视频状态**（`shortVideoStatus`）原文列区分。

## 决策

### 值域（存储 value）

| label | value |
|-------|-------|
| 正常 | `NORMAL` |
| 限流 | `RATE_LIMIT` |
| 冷却 | `COOLING` |
| 已弃用 | `DEPRECATED` |
| 封1天 | `BAN_1D` |
| 封3天 | `BAN_3D` |
| 封7天 | `BAN_7D` |
| 封15天 | `BAN_15D` |
| 封30天 | `BAN_30D` |
| 封3年 | `BAN_3Y` |
| 永封 | `BAN_FOREVER` |

### 迁移

- **软增**：Flyway `V245` + `scripts/integration-config/patch-dict-account-status-shenyu-system.sql` 幂等插入。
- **不删旧值**：`DISABLED` 及历史文档值 `ABNORMAL`/`BANNED`/`CANCELLED` 保留，`remark` 标注建议映射（见 patch SQL）。
- **校验**：`@InDict("dict_account_status")`（`AccountCreateReq`/`AccountUpdateReq`、`PhoneListReq` 槽位筛选）读 shenyu-system Feign。

### 非本字典

- `shortVideoStatus`、`liveStatus`：抖快 Excel 原文，**无** `@InDict`（ADR-078）。

## 实施清单

- [x] shenyu-system 字典补丁
- [x] Flyway V245
- [x] 前端 mock + 列表/筛选/导出
- [x] `InDictValidator` 单测