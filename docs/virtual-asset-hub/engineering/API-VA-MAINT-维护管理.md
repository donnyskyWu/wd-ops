# API-VA-MAINT — 虚拟资产维护管理

> **版本**：v1.0 | 2026-08-28  
> **Base Path**：`/admin-api/ops`  
> **关联 PRD**：[`PRD-VA-MAINT-维护管理.md`](../product/PRD-VA-MAINT-维护管理.md)

---

## 0. 约定

- 鉴权：`@PreAuthorize` + Football userId（ADR-056）
- 错误码：1500–1504 沿用 GLOBAL-CONVENTIONS；新增 1510–1515（见 §8）
- JSON 中 snowflake ID **字符串**传输

---

## 1. 档案字段（扩展既有 API）

### 1.1 SIM — 扩展 `SimCardCreateReq` / `UpdateReq`

新增字段：

```json
{
  "realnameId": "9001",
  "activatedAt": "2024-01-15",
  "monthlyRent": 59.00,
  "paymentCycle": "MONTHLY",
  "nextPaymentDate": "2026-09-01"
}
```

**响应 warnings**（200 成功时可选）：

```json
{
  "code": 0,
  "data": { "id": "1001" },
  "warnings": [{ "code": "REALNAME_MISMATCH", "message": "SIM 实名人与绑定账号不一致，以账号为准" }]
}
```

### 1.2 Company — 扩展 `CompanyCreateReq`

```json
{
  "contactName": "王五",
  "contactPhone": "13800138000",
  "annualReviewCycle": "ANNUAL",
  "nextAnnualReviewDate": "2027-06-01",
  "custodianUserId": "10001"
}
```

### 1.3 Account — 扩展 `PlatformAccountCreateReq`

```json
{
  "registeredAt": "2023-05-01T00:00:00",
  "operatorUserId": "10002",
  "authExpiryTime": "2026-12-31T23:59:59",
  "annualReviewDate": "2026-11-01"
}
```

`custodianUserId` **只读**（custody 生效写入，create/update 忽略传入）。

---

## 2. M5 采购 SSOT

### 2.1 POST `/finance/cost/create`（扩展）

PURCHASE 类型额外校验：

- 同 `accountId` 已有 PURCHASE → **1510**
- `handlerUserId` 必填（PURCHASE 时）

```json
{
  "accountId": "2001",
  "costType": "PURCHASE",
  "amount": 5000.00,
  "payMethod": "TRANSFER",
  "payDate": "2026-01-10",
  "handlerUserId": "10003",
  "attachmentArchiveId": "3001"
}
```

### 2.2 GET `/finance/cost/purchase-summary`

**Query**：`accountId`

**Response**：

```json
{
  "accountId": "2001",
  "purchaseAmount": 5000.00,
  "payDate": "2026-01-10",
  "handlerUserId": "10003",
  "handlerUserName": "李四",
  "attachmentArchiveId": "3001",
  "attachmentUrl": "https://..."
}
```

无 PURCHASE 时 `purchaseAmount=null`。

---

## 3. 风险事件 `/account/risk-event`

| Method | Path | 说明 |
|--------|------|------|
| GET | `/list?accountId=&pageNo=&pageSize=` | 分页 |
| GET | `/{id}` | 详情 |
| POST | `/create` | 创建 |
| PUT | `/{id}` | 更新 |
| DELETE | `/{id}` | 删除（OPEN 或 admin） |

**CreateReq**：

```json
{
  "accountId": "2001",
  "eventType": "BAN",
  "eventTime": "2026-08-01T10:00:00",
  "description": "平台封禁7天",
  "platformRef": "DY-xxx",
  "handlerUserId": "10001",
  "status": "OPEN",
  "attachmentKeys": ["file/key1"]
}
```

---

## 4. 资产领用 `/asset-custody`

| Method | Path | 说明 |
|--------|------|------|
| GET | `/page` | 列表筛选 |
| GET | `/{id}` | 详情 |
| POST | `/create` | 草稿 |
| PUT | `/{id}` | 更新（仅 DRAFT） |
| POST | `/{id}/activate` | 确认生效 → ACTIVE |
| POST | `/{id}/return` | 归还 |
| POST | `/{id}/cancel` | 作废草稿 |
| GET | `/history?assetType=&assetId=` | 历任 |

**CreateReq**：

```json
{
  "assetType": "ACCOUNT",
  "assetId": "2001",
  "custodyAction": "ASSIGN",
  "toUserId": "10005",
  "startTime": "2026-08-28T00:00:00",
  "expectedReturnTime": "2027-08-28T00:00:00",
  "reason": "主播领用抖音号",
  "attachmentKeys": ["custody/receipt1"]
}
```

**activate 副作用**：

- 写 account/phone/sim 对应 custodian/keeper/assigned 字段
- 同资产其他 ACTIVE 单自动 RETURNED

---

## 5. 证件存档 `/document-archive`

| Method | Path | 说明 |
|--------|------|------|
| GET | `/page` | ownerType+ownerId+docType |
| POST | `/create` | 上传后 create |
| DELETE | `/{id}` | 软删 |

---

## 6. OCR `/ocr`

### POST `/ocr/recognize`

```json
{
  "ocrType": "ID_CARD_FRONT",
  "fileKey": "upload/xxx.jpg",
  "ownerType": "REALNAME",
  "ownerId": "9001"
}
```

**Response**：

```json
{
  "fields": [
    { "key": "realName", "value": "张三", "confidence": 0.95 },
    { "key": "idCard", "value": "330101199001011234", "confidence": 0.92 }
  ],
  "archiveId": "4001"
}
```

`ocrType`：`ID_CARD_FRONT` | `ID_CARD_BACK` | `BUSINESS_LICENSE`

---

## 7. 资产预警

### 7.1 规则 `/config/asset-alert/rule`

CRUD 同 ThresholdConfig 模式。

**RuleReq**：

```json
{
  "alertType": "SIM_PAYMENT_DUE",
  "advanceDays": 7,
  "enabled": true,
  "notifyKeepers": true,
  "notifyCustodyHolders": true,
  "notifyIpLeaders": false,
  "notifyFixedAdmins": true
}
```

### 7.2 日志 `/config/asset-alert/log/page`

Query：status, alertType, assetType, dateRange

### 7.3 POST `/config/asset-alert/log/{id}/handle`

```json
{ "action": "HANDLED", "remark": "已续费" }
```

### 7.4 定时 Job

`AssetAlertScanJob`（XXL-JOB）：每日 08:00 租户 batch。

---

## 8. 业务错误码

| 码 | 含义 |
|----|------|
| 1510 | 账号已有采购成本记录 |
| 1511 | 领用单状态不允许该操作 |
| 1512 | 资产已有 ACTIVE 领用单（ASSIGN 冲突） |
| 1513 | OCR 服务不可用 |
| 1514 | OCR 识别失败 |
| 1515 | 证件存档 owner 不存在 |

---

## 9. Controller 规划

| Controller | Prefix |
|------------|--------|
| `AccountRiskEventController` | `/account/risk-event` |
| `AssetCustodyController` | `/asset-custody` |
| `DocumentArchiveController` | `/document-archive` |
| `OcrController` | `/ocr` |
| `AssetAlertRuleController` | `/config/asset-alert/rule` |
| `AssetAlertLogController` | `/config/asset-alert/log` |

扩展既有：`SimCardController`, `CompanyController`, `PlatformAccountController`, `AccountCostController`。
