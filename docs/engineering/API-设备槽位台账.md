# API — 设备槽位台账

> **版本**：v0.1（P0-S1 纲要）  
> **状态**：草案  
> **关联 PRD**：[`PRD-设备槽位台账.md`](../product/PRD-设备槽位台账.md)  
> **关联 ADR**：[ADR-100](../adr/ADR-100-手机平台槽位台账SSOT.md) · [ADR-056](../adr/ADR-056-Football用户身份SSOT.md) · [ADR-058](../adr/ADR-058-OPS后端单仓与football-module-ops命名.md)  
> **关联规范**：[`GLOBAL-CONVENTIONS.md`](./GLOBAL-CONVENTIONS.md) · [`API-M4-账号管理.md`](./API-M4-账号管理.md)

---

## 0. 约定

| 项 | 说明 |
|----|------|
| HTTP 前缀 | `/admin-api/ops/**` |
| Controller 包（规划） | `football.module.ops.controller.slotdevice` |
| 分页 | `pageNo`（默认 1）+ `pageSize`（默认 20） |
| 用户 ID | JSON **字符串**（snowflake · ADR-056） |
| 业务错误码 | 1500 参数/状态机 · 1501 关联不存在 · 1503 字典非法 · 1504 租户 |

---

## 1. 整机分页列表

### GET `/admin-api/ops/slot-device/page`

**权限**：`@PreAuthorize("ops:slot-device:list")`

**Query**

| 参数 | 类型 | 说明 |
|------|------|------|
| `deviceCode` | String | 设备编号模糊 |
| `shelfCode` | String | 货位模糊 |
| `deviceStatus` | String | `dict_slot_device_status` |
| `primaryPlatform` | String | `dict_slot_primary_platform` |
| `onlineStatus` | String | `dict_slot_online_status` |
| `phoneId` | Long | 关联手机 |
| `keeperUserId` | Long | 责任人 |
| `slotPlatformType` | String | 与 `slotStatus` **成对**筛选 |
| `slotStatus` | String | `dict_platform_slot_status` |
| `pageNo` / `pageSize` | Integer | |

**响应** `PageResult<SlotDevicePageRespVO>`

| 字段 | 说明 |
|------|------|
| `id` | |
| `deviceCode` | |
| `shelfCode` | |
| `deviceStatus` / `primaryPlatform` / `onlineStatus` | code + 字典 label 富化 |
| `phoneId` | 可空 |
| `phoneDisplay` | 例：`D001 · 138****1111` |
| `keeperUserId` / `keeperUserName` | |
| `slotSummary` | 可选，最多 2 条 `{ platformType, slotStatus }` |
| `updateTime` | |

---

## 2. 整机详情（含 7 槽）

### GET `/admin-api/ops/slot-device/{id}`

**权限**：`ops:slot-device:get`

**响应** `SlotDeviceDetailRespVO`：整机字段同表 + `slots: SlotPlatformRespVO[7]`

**`SlotPlatformRespVO`**

| 字段 | 说明 |
|------|------|
| `id` | 槽位行 id |
| `platformType` | `dict_platform_slot_type` |
| `slotStatus` | |
| `internalAccountId` / `personalWechatId` / `weworkEmployeeId` | 三选一业务列，响应仅填生效列 |
| `accountDisplayName` | 富化 |
| `ipGroupId` / `ipGroupName` | |
| `assigneeUserId` / `assigneeUserName` | |
| `rebindCount` | 企微 |
| `cooldownUntil` | |
| `remark` | |

---

## 3. 整机创建

### POST `/admin-api/ops/slot-device/create`

**权限**：`ops:slot-device:create`

**请求体** `SlotDeviceCreateReqVO`

```json
{
  "deviceCode": "D051",
  "shelfCode": "R01-L6-P01",
  "phoneId": "1987654321098765",
  "primaryPlatform": "TBD",
  "deviceStatus": "PENDING_VERIFY",
  "onlineStatus": "UNKNOWN",
  "keeperUserId": "10001",
  "ipGroupId": 12,
  "remark": ""
}
```

**校验**

- `deviceCode` / `shelfCode` `@NotBlank`；唯一性 1500  
- `deviceStatus` `@InDict("dict_slot_device_status")`  
- `phoneId` 可选；占用冲突 1501  
- `keeperUserId` → `FootballSystemUserValidator`  
- `ipGroupId` → `assertInTenant`

**业务**：插入 `oa_slot_device` + **7 条** `oa_phone_platform_slot`（`NOT_OPENED`）

**响应**：`{ "id": "..." }`

---

## 4. 整机更新

### PUT `/admin-api/ops/slot-device/update`

**权限**：`ops:slot-device:update`

**请求体**：`SlotDeviceUpdateReqVO` = `id` + 与 create 相同字段（不含槽位）

**规则**：同 create；`id` 租户校验 1504

---

## 5. 整机删除

### DELETE `/admin-api/ops/slot-device/delete?id={id}`

**权限**：`ops:slot-device:delete`

**规则**：任一槽位 `slot_status` ∉ `{ NOT_OPENED, IDLE }` → 1500

---

## 6. 单槽位更新（Patch）

### PUT `/admin-api/ops/slot-device/{slotDeviceId}/slot/{platformType}`

**权限**：`ops:slot-device:update`

**路径**

- `platformType`：`dict_platform_slot_type` 七值之一

**请求体** `SlotPlatformUpdateReqVO`

```json
{
  "slotStatus": "IN_USE",
  "internalAccountId": null,
  "personalWechatId": null,
  "weworkEmployeeId": "20002",
  "ipGroupId": null,
  "assigneeUserId": "10003",
  "rebindCount": 0,
  "remark": ""
}
```

**校验**

- `slotStatus` `@InDict("dict_platform_slot_status")`  
- `IDLE` → 账号 FK、`assigneeUserId`、`ipGroupId` 必须全空 1500  
- 非 `IDLE` → 对应平台 **恰好一个** 账号 FK 必填 1500  
- 账号 ID `assertInTenant` + 平台类型匹配 1501  
- 企微 `rebindCount`：0–2 或状态 `DEPRECATED` 1500

**响应**：`SlotPlatformRespVO`

> **备选**（实现可二选一，Slice 锁定）：`PUT .../slot/update` body 带 `slotId`，路径参数与本节语义等价。

---

## 7. 按手机查台账（手机 Tab）

### GET `/admin-api/ops/phone/{phoneId}/slot-device`

**权限**：`ops:slot-device:get`（或 `ops:phone:get` 只读 — P0-S3 与权限矩阵对齐）

**响应**

- 有关联：`SlotDeviceDetailRespVO`（同 §2）  
- 无关联：`null` 或 `{ "linked": false }`（前端空态）

---

## 8. 调机看板（只读）

### GET `/admin-api/ops/slot-device/dashboard`

**权限**：`ops:slot-device:view-dashboard`

**响应** `SlotDashboardRespVO`

```json
{
  "deviceTotal": 50,
  "deviceIdleCount": 0,
  "platformSlotStats": [
    {
      "platformType": "WEWORK",
      "notOpenedCount": 0,
      "idleCount": 49,
      "inUseCount": 1,
      "abnormalCount": 0,
      "totalCount": 50
    }
  ],
  "weworkDeliverableHint": "P1_NUMBER_POOL_REQUIRED",
  "manualParamsSupported": false
}
```

| 字段 | P0 口径 |
|------|---------|
| `deviceTotal` | 未删整机数 |
| `deviceIdleCount` | `device_status = IDLE` |
| `platformSlotStats[].notOpenedCount` | `slot_status = NOT_OPENED` |
| `platformSlotStats[].idleCount` | `slot_status = IDLE` |
| `platformSlotStats[].inUseCount` | `slot_status = IN_USE` |
| `platformSlotStats[].abnormalCount` | 已绑定槽位且绑定账号运营态非正常（平台号 `dict_account_status`·ADR-109；个微 `dict_account_risk_status`；企微 `dict_company_status`） |
| `weworkDeliverableHint` | P0 固定提示；P1 返回实数 |
| `manualParamsSupported` | P0 `false` |

---

## 9. 看板手工参数（P0-S6 / OQ-100-01）

### GET `/admin-api/ops/slot-device/dashboard-params`

**权限**：`ops:slot-device:view-dashboard`

**P0**：可返回空对象或 501 Not Implemented（PRD 占位）。

### PUT `/admin-api/ops/slot-device/dashboard-params`

**权限**：`ops:slot-device:update`

**P0**：**不实现**；文档预留 `demandUnits`、`dailyBurnRate`。

---

## 10. 选择器支撑（复用，无新端点）

槽位编辑复用既有：

| 用途 | API |
|------|-----|
| 手机 | `GET /ops/phone/simple-list` |
| 平台账号 | `GET /ops/internal-account/simple-list?platformType=` |
| 个微 | 个微 simple-list |
| 企微员工 | 企微 simple-list |
| IP 组 | IP 组树 |
| 用户 | Football UserSelect API |

---

## 11. Seed 与测试钩子（P0-S5）

- Flyway 后 `scripts/integration-config/seed-slot-device.sql`（或同类）插入 50 行整机 + 350 槽位。  
- IT：`SlotDeviceServiceImplTest` — 租户隔离、空闲槽清空规则、`phone_id` 唯一。

---

## 12. Out of Scope API

| 能力 | 说明 |
|------|------|
| `POST .../import` | Excel — **禁止** |
| 飞书 webhook | **禁止** |
| `oa_wework_number_pool/*` | P1 |
| `oa_slot_rebind_log/page` | P1 |

---

## 13. 修订记录

| 版本 | 日期 | 说明 |
|------|------|------|
| v0.1 | 2026-11-24 | P0-S1 纲要：page / get / CRUD / slot patch / phone 反查 / dashboard |