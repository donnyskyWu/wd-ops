# 本地应用 Flyway V241（卖家微信 + 列表采购只读）

**脚本**：`football-module-ops-server/src/main/resources/db/migration/V241__oa_account_seller_wechat_name.sql`

## 前置

- 本机 `ops-server` 已跑通至 **V240**。
- 若本机 `spring.flyway.enabled=false`，需 **手动** 执行下列 DDL。

## 手动 DDL（Flyway 关闭时）

在 `shenyu-ops` 库执行迁移文件全文（仅 `ALTER TABLE oa_account … seller_wechat_name`）。

可选登记 Flyway 历史（与团队约定一致时再执行）：

```sql
-- 仅示例；checksum 以实际文件为准
INSERT INTO flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, execution_time, success)
SELECT COALESCE(MAX(installed_rank),0)+1, '241', 'oa account seller wechat name', 'SQL', 'V241__oa_account_seller_wechat_name.sql', NULL, 'manual-local', 0, 1
FROM flyway_schema_history;
```

## 验证

```sql
SHOW COLUMNS FROM oa_account LIKE 'seller_wechat_name';
```

## 功能验证

1. 抖快账号新建/编辑保存「卖家微信」→ 列表列有值。
2. 成本管理录入 PURCHASE → 列表「购买日期」「购买价格」有值（未录入显示「—」）。