# 本地应用 Flyway V239（手机平台槽位）

**脚本**：`football-module-ops-server/src/main/resources/db/migration/V239__phone_platform_slot_on_phone.sql`

## 前置

- 本机 Flyway 已至 **V238**。
- MySQL：`shenyu-ops`（root/root）、`shenyu-system`（菜单段）。

## 自动

启动 `football-module-ops-server`，Flyway 执行 V239。

## 手动

1. 在 **shenyu-ops** 执行建表/改表 + `sys_param` 段。
2. 在 **shenyu-system** 执行菜单 `6464` 隐藏（或使用 `scripts/integration-config/patch-hide-slot-device-menu-v239-shenyu-system.sql`）。

## 验证

```sql
SHOW COLUMNS FROM oa_phone LIKE 'shelf_code';
SHOW COLUMNS FROM oa_phone_platform_slot LIKE 'phone_id';
SHOW TABLES LIKE 'oa_phone_slot_bind_log';
SELECT param_value FROM sys_param WHERE param_key='ops.phone.slot.wework_rebind_max' AND deleted=0;
SELECT id, visible FROM `shenyu-system`.system_menu WHERE id=6464;
```