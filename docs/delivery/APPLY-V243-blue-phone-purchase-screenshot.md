# 本地应用 Flyway V243（接蓝改号手机 + 采购截图）

**脚本**：`football-module-ops-server/src/main/resources/db/migration/V243__oa_account_blue_phone_purchase_screenshot.sql`

## 前置

- 本机 `ops-server` 已跑通至 **V242**（或至少 **V241** 已含 `seller_wechat_name`）。
- 若本机 `spring.flyway.enabled=false`，需 **手动** 执行下列 DDL。

## 手动 DDL（Flyway 关闭时）

在 `shenyu-ops` 库执行迁移文件全文：

```sql
ALTER TABLE oa_account
    ADD COLUMN blue_change_phone_id BIGINT NULL COMMENT '接蓝改号关联手机 oa_phone.id' AFTER seller_wechat_name,
    ADD COLUMN purchase_screenshot_key VARCHAR(512) NULL COMMENT '收号采购截图 infra file key' AFTER blue_change_phone_id;
```

可选登记 Flyway 历史（与团队约定一致时再执行）：

```sql
INSERT INTO flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, execution_time, success)
SELECT COALESCE(MAX(installed_rank),0)+1, '243', 'oa account blue phone purchase screenshot', 'SQL', 'V243__oa_account_blue_phone_purchase_screenshot.sql', NULL, 'manual-local', 0, 1
FROM flyway_schema_history;
```

## 验证

```sql
SHOW COLUMNS FROM oa_account LIKE 'blue_change_phone_id';
SHOW COLUMNS FROM oa_account LIKE 'purchase_screenshot_key';
```

## 功能验证

1. 抖快 **新建/编辑弹窗**：接蓝改号 `PhoneSelect` 保存 → 详情「接蓝改号手机」脱敏展示。
2. 抖快 **新建/编辑弹窗**：上传采购截图 → 详情缩略图可预览。
3. 无效/跨租户/停用手机 id → API **1500/1501/1504**。
4. 购买日期/价格仍在 **成本管理 PURCHASE**；详情只读展示（非账号表内联字段）。