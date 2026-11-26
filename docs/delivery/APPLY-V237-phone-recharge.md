# 本地应用 Flyway V237（手机话费流水）

**脚本**：`football-module-ops-server/src/main/resources/db/migration/V237__oa_phone_recharge_log.sql`

## 前置

- 本机 `ops-server` 已跑通至 **V236**（`oa_account_claim_log`）。
- MySQL 可访问 `shenyu-ops` 与 `shenyu-sys`（字典写入在 `shenyu-sys`）。

## 推荐（自动）

重启或启动 `football-module-ops-server`（integration 本地栈），Flyway 会自动执行 V237。

```powershell
cd d:\self\sy\运营数据平台\202606\wd\football-backend-saas
# 按项目惯例启动 ops-server，例如 integration preflight 后起服务
```

## 手动（仅当 Flyway 未自动跑）

在 `shenyu-ops` 库执行迁移文件中 **建表** 段；在 `shenyu-sys` 执行 **字典** 段（或整文件在具备跨库权限的会话中执行）。

## 验证

```sql
SHOW TABLES LIKE 'oa_phone_recharge_log';
SELECT type FROM `shenyu-sys`.system_dict_type WHERE type = 'dict_phone_recharge_type' AND deleted = 0;
SELECT value, label FROM `shenyu-sys`.system_dict_data WHERE dict_type = 'dict_phone_recharge_type' AND deleted = 0;
```

## 回滚（仅本地开发）

```sql
DROP TABLE IF EXISTS oa_phone_recharge_log;
-- 字典一般保留；若需清理请按 value RECHARGE/DEDUCT 软删 system_dict_data
DELETE FROM flyway_schema_history WHERE version = '237';
```