# DATA-VA — 虚拟资产数据模型扩展

> **版本**：v1.0 | 2026-08-28  
> **Flyway SSOT**：`football-module-ops-server/src/main/resources/db/migration/V186__*.sql` 起

---

## 1. 既有表扩展

### 1.1 `oa_sim_card`（V186a）

| 列 | 类型 | 说明 |
|----|------|------|
| `realname_id` | BIGINT NULL | FK → oa_realname，冗余 |
| `activated_at` | DATE NULL | 开卡 |
| `monthly_rent` | DECIMAL(10,2) NULL | 月租 |
| `payment_cycle` | VARCHAR(32) NULL | dict_payment_cycle |
| `next_payment_date` | DATE NULL | 下次缴费 |

索引：`idx_oa_sim_next_pay (tenant_id, next_payment_date)`

### 1.2 `oa_company`（V186b）

| 列 | 类型 |
|----|------|
| `contact_name` | VARCHAR(64) |
| `contact_phone_encrypted` | VARCHAR(128) |
| `annual_review_cycle` | VARCHAR(32) |
| `next_annual_review_date` | DATE |
| `custodian_user_id` | BIGINT |

### 1.3 `oa_account`（V186c）

| 列 | 类型 |
|----|------|
| `registered_at` | TIMESTAMP NULL |
| `operator_user_id` | BIGINT NULL |
| `auth_expiry_time` | TIMESTAMP NULL |
| `annual_review_date` | DATE NULL |
| `custodian_user_id` | BIGINT NULL |

### 1.4 `oa_account_cost`（V186d）

| 列 | 类型 |
|----|------|
| `handler_user_id` | BIGINT NULL | 采购提交人 |

**约束**：`UNIQUE (tenant_id, account_id, cost_type)` where cost_type=PURCHASE and deleted=0 — 应用层 + 部分索引（MySQL 8 functional）或业务校验 1510。

### 1.5 `oa_realname`（V186e）

| 列 | 类型 |
|----|------|
| `id_card_hash` | VARCHAR(64) NULL | 反向穿透精确查 |

索引：`idx_oa_realname_id_hash (tenant_id, id_card_hash)`

---

## 2. 新表

### 2.1 `oa_account_risk_event`（V187）

| 列 | 类型 |
|----|------|
| id | BIGINT PK |
| tenant_id | BIGINT |
| account_id | BIGINT |
| event_type | VARCHAR(32) |
| event_time | TIMESTAMP |
| description | VARCHAR(1000) |
| platform_ref | VARCHAR(256) |
| handler_user_id | BIGINT |
| status | VARCHAR(32) |
| attachment_keys | TEXT |

### 2.2 `oa_asset_custody`（V188）

| 列 | 类型 |
|----|------|
| id | BIGINT PK |
| tenant_id | BIGINT |
| asset_type | VARCHAR(16) |
| asset_id | BIGINT |
| custody_action | VARCHAR(16) |
| status | VARCHAR(16) |
| from_user_id | BIGINT NULL |
| to_user_id | BIGINT |
| start_time | TIMESTAMP |
| expected_return_time | TIMESTAMP NULL |
| actual_return_time | TIMESTAMP NULL |
| reason | VARCHAR(500) |
| attachment_keys | TEXT |

索引：`idx_custody_asset (tenant_id, asset_type, asset_id, status)`

### 2.3 `oa_document_archive`（V189）

| 列 | 类型 |
|----|------|
| id | BIGINT PK |
| tenant_id | BIGINT |
| doc_type | VARCHAR(32) |
| owner_type | VARCHAR(16) |
| owner_id | BIGINT |
| file_key | VARCHAR(512) |
| file_name | VARCHAR(256) |
| tags | JSON |
| ocr_result_json | JSON NULL |
| remark | VARCHAR(500) |

### 2.4 `oa_asset_alert_rule`（V190）

| 列 | 类型 |
|----|------|
| id | BIGINT PK |
| tenant_id | BIGINT |
| alert_type | VARCHAR(32) |
| advance_days | INT |
| enabled | TINYINT |
| notify_keepers | TINYINT |
| notify_custody_holders | TINYINT |
| notify_ip_leaders | TINYINT |
| notify_fixed_admins | TINYINT |

### 2.5 `oa_asset_alert_log`（V191）

| 列 | 类型 |
|----|------|
| id | BIGINT PK |
| tenant_id | BIGINT |
| rule_id | BIGINT |
| alert_type | VARCHAR(32) |
| asset_type | VARCHAR(16) |
| asset_id | BIGINT |
| trigger_date | DATE |
| due_date | DATE |
| recipient_user_ids | TEXT |
| status | VARCHAR(16) |
| handled_at | TIMESTAMP NULL |
| handled_by | BIGINT NULL |

UNIQUE：`(tenant_id, rule_id, asset_type, asset_id, trigger_date)`

---

## 3. 字典 Seed（V192）

| dict_type | 值示例 |
|-----------|--------|
| dict_payment_cycle | MONTHLY, QUARTERLY, YEARLY |
| dict_annual_review_cycle | ANNUAL, BIENNIAL |
| dict_risk_event_type | BAN, VIOLATION, RISK_TAG |
| dict_risk_event_status | OPEN, CLOSED |
| dict_asset_type | PHONE, SIM, ACCOUNT |
| dict_custody_action | ASSIGN, HANDOVER, RETURN |
| dict_custody_status | DRAFT, ACTIVE, RETURNED, CANCELLED |
| dict_doc_type | ID_CARD_FRONT, ID_CARD_BACK, BUSINESS_LICENSE, ... |
| dict_asset_alert_type | SIM_PAYMENT_DUE, ACCOUNT_AUTH_EXPIRY, ... |
| dict_asset_alert_log_status | PENDING, HANDLED, IGNORED |

---

## 4. sys_param Seed（V193）

| key | 说明 |
|-----|------|
| `ocr.aliyun.access-key-id` | OCR |
| `ocr.aliyun.access-key-secret` | OCR |
| `ocr.aliyun.endpoint` | 默认 ocr-api.cn-hangzhou.aliyuncs.com |
| `asset.alert.fixed-admin-user-ids` | JSON 数组字符串 |

---

## 5. ER 关系（增量）

```
oa_realname ──< oa_sim_card.realname_id (冗余)
oa_account ──< oa_account_risk_event
oa_account ──< oa_asset_custody (asset)
oa_realname ──< oa_document_archive (owner)
oa_company ──< oa_document_archive
oa_asset_alert_rule ──< oa_asset_alert_log
```

---

## 6. 迁移顺序

V186a→e → V187 → V188 → V189 → V190 → V191 → V192 → V193
