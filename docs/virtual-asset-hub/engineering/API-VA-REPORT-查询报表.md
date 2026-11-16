# API-VA-REPORT — 虚拟资产查询报表

> **版本**：v1.0 | 2026-08-28  
> **Base Path**：`/admin-api/ops/report/asset`  
> **只读**：全部 GET，禁止写操作

---

## 1. 账号穿透

### GET `/report/asset/account/page`

列表搜索（跳转详情前）。

**Query**：`platformType`, `accountName`, `externalAccountId`, `ipGroupId`, `realnameId`, `companyId`, `status`, `pageNo`, `pageSize`

### GET `/report/asset/account/{accountId}/panorama`

**Response** `AccountPanoramaResp`：

```json
{
  "basic": { "id", "platformType", "accountName", "externalAccountId", "status", "registeredAt", ... },
  "purchase": { "amount", "payDate", "handlerUserName", "attachmentUrl" },
  "realname": { "id", "realName", "idCardMasked", "intermediaries": [] },
  "company": { ... },
  "phone": { ... },
  "simCard": { ... },
  "organization": { "ipGroupName", "operatorUserName", "adminName", "authExpiryTime", "certExpiryTime" },
  "custody": { "current": {}, "history": { "list": [], "total": 0 } },
  "riskEvents": { "list": [], "total": 0 },
  "alerts": { "pendingCount": 2, "list": [] },
  "liveSummary": { "sessionCount": 120, "recentSessions": [] },
  "costSummary": { "purchaseTotal", "processTotal", "grandTotal" },
  "archives": []
}
```

---

## 2. SIM 穿透

### GET `/report/asset/sim/page`

### GET `/report/asset/sim/{simCardId}/panorama`

```json
{
  "sim": { "operator", "packageName", "monthlyRent", "nextPaymentDate", "realname": {} },
  "phone": { "deviceNumber", "keeperUserName" },
  "linkedAccounts": [],
  "linkedCompanies": [],
  "custodyHistory": [],
  "alerts": []
}
```

复用并扩展现有 `/sim-card/{id}/linked-accounts` 逻辑。

---

## 3. 执照穿透

### GET `/report/asset/company/page`

### GET `/report/asset/company/{companyId}/panorama`

```json
{
  "company": { "companyName", "creditCode", "legalName", "contactName", "nextAnnualReviewDate", ... },
  "archives": [],
  "linkedAccounts": [],
  "linkedSims": [],
  "linkedRealnames": [],
  "alerts": []
}
```

---

## 4. 实名人反向穿透

### GET `/report/asset/realname/panorama`

**Query**（二选一）：

- `realName` — 模糊，≥2 字
- `idCard` — 18 位精确；后端 hash 匹配

**Response** `RealnamePanoramaResp`：

```json
{
  "realname": { "id", "realName", "idCardMasked", ... },
  "simCards": [],
  "accounts": [],
  "companies": [],
  "custodyRecords": [],
  "riskAndAlerts": []
}
```

**错误**：

- 两者皆空 → 400
- 多条姓名匹配 → 返回 `candidates[]` 供二次选择（≤10 条）

---

## 5. 导出

### GET `/report/asset/account/export`

同 page 筛选，CSV 流式；最大 5000 行。

---

## 6. 性能

- `panorama` 接口内部并行 Feign/DB（CompletableFuture）
- 可选 `@Cacheable` 60s key=`tenant:panorama:account:{id}`
- 子列表默认 `limit=20`

---

## 7. 权限

| API | Permission |
|-----|------------|
| account/* | `oa:asset-report:account` |
| sim/* | `oa:asset-report:sim` |
| company/* | `oa:asset-report:company` |
| realname/panorama | `oa:asset-report:realname` |

数据权限：IP 组 filter 注入（复用 `IpGroupAccessSupport`）。

---

## 8. Controller

`AssetReportController` — `/report/asset/**`
