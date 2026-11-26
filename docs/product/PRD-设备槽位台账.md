# PRD — 设备槽位台账

> **版本**：v0.1（P0-S1 Spec）  
> **状态**：草案待评审  
> **SSOT**：[ADR-107](../adr/ADR-107-手机平台槽位.md)（主路径；取代 ADR-100 独立整机日常入口）· [ADR-100](../adr/ADR-100-手机平台槽位台账SSOT.md) · [API-设备槽位台账.md](../engineering/API-设备槽位台账.md) · [PRD-公司资产管理-整合](./PRD-公司资产管理-整合.md) · [PRD-M4-账号管理](./PRD-M4-账号管理.md)  
> **范围**：P0 列表 CRUD、手机详情 Tab、只读调机看板基础；**不含** Excel 导入、飞书同步、号池、换绑向导

---

## 1. 概述

### 1.1 一句话

为公司物理手机维护 **整机台账 + 7 平台槽位占用**，支持运营日常登记、按状态筛选「可交付/异常」视图，并在手机主数据上只读/联动查看槽位。

### 1.2 背景

| 现状 | 问题 |
|------|------|
| 运营用 Excel/飞书宽表维护 50+ 机位 | 系统无对应实体；与 `oa_device`（非手机）混淆 |
| M4 已有手机、平台账号、个微、企微员工 | 无法表达「同一台机多平台槽位状态」 |
| ADR-094 手机 Option A | 不宜把货位/槽位塞进 `oa_phone` 改表 |

### 1.3 目标（P0）

| 维度 | 目标 |
|------|------|
| 数据 | `oa_slot_device` + `oa_phone_platform_slot` SSOT |
| 交互 | 独立菜单列表 + `PhoneManage` Tab「平台槽位」 |
| 运营 | 替代例表日常登记；seed 50 台骨架 |
| 看板 | 只读 KPI（设备数、各平台槽位分项） |

### 1.4 用户决议摘要

见 ADR-100：独立整机表 B、货位必填唯一 A、双入口 C、手工+seed A。

---

## 2. 角色与权限

| 角色 | 能力 |
|------|------|
| 运营管理员 | 整机 CRUD、槽位编辑、看板查看 |
| 运营只读 | 列表/详情/看板只读（若 RBAC 矩阵分配 `ops:slot-device:get` 无写权限） |

权限码：`ops:slot-device:list|get|create|update|delete|view-dashboard`（ADR-100 §6）。

---

## 3. 功能需求（FR）

### FR-SLOT-001 整机列表

**描述**：分页展示整机一行一记录；列含设备编号、货位、主用平台、整机状态、在线、关联手机（脱敏号/编号）、责任人、备注。

**筛选**：设备编号（模糊）、货位（模糊/精确）、整机状态、主用平台、在线状态、`phoneId`、责任人 `keeperUserId`、各平台槽位状态（单平台单状态，AND）。

**排序**：默认 `device_code` 升序。

**AC-SLOT-001-1**：租户 A 不可见租户 B 数据（1504）。  
**AC-SLOT-001-2**：保存筛选条件 ≈ 例表视图「企微可交付」（`WEWORK` + `slot_status=IDLE`）。  
**AC-SLOT-001-3**：列表不展示 37 列宽表；槽位摘要列可配置最多 2 个平台状态徽标（其余进详情）。

---

### FR-SLOT-002 整机新建/编辑/删除

**描述**：表单维护 `device_code`、`shelf_code`（必填）、`primary_platform`、`device_status`、`online_status`、`keeper_user_id`（UserSelect）、`ip_group_id`（IpGroupTreeSelect 可选）、`phone_id`（PhoneSelect 可选）、`remark`。

**AC-SLOT-002-1**：`device_code`、`shelf_code` 租户内重复 → 1500。  
**AC-SLOT-002-2**：删除整机软删；**存在非 `NOT_OPENED` 槽位**时禁止删除 → 1500（须先释放槽位）。  
**AC-SLOT-002-3**：`phone_id` 已被另一台账占用 → 1501。  
**AC-SLOT-002-4**：枚举字段非法值 → 1503。

---

### FR-SLOT-003 整机详情 · 7 槽位矩阵

**描述**：详情（抽屉或子页）展示固定 7 平台槽位卡片；每槽：状态、账号选择器、IP 组、使用人、企微换号次数（只读或编辑视平台）。

**账号选择器**：

| 平台 | 组件 |
|------|------|
| 企微 | `WeworkEmployeeSelect` |
| 个微 | `PersonalWechatSelect` |
| 抖音/快手/公众号/服务号/视频号 | `InternalAccountSelect`（按 `dict_platform_type` 过滤） |

**AC-SLOT-003-1**：保存槽位时强关联校验（1501）。  
**AC-SLOT-003-2**：`slot_status=IDLE` 时清空账号与人/组；否则拒绝（1500）。  
**AC-SLOT-003-3**：新建整机后 **自动插入 7 行槽位**，默认 `NOT_OPENED`。  
**AC-SLOT-003-4**：企微 `rebind_count` 手工改不得超过 2 除非状态为 `DEPRECATED`（1500）。

---

### FR-SLOT-004 手机详情 Tab「平台槽位」

**描述**：`PhoneManage` 详情增加 Tab；若存在 `oa_slot_device.phone_id = 当前手机`，展示与 FR-SLOT-003 相同矩阵（**可编辑** 权限与独立菜单一致）；若无关联，展示空态 + 按钮「创建设备台账」（预填 `phone_id`，跳转新建整机）。

**AC-SLOT-004-1**：Tab 只读模式在无 `update` 权限时禁用保存。  
**AC-SLOT-004-2**：与独立菜单同一 API `GET /phone/{id}/slot-device`，数据一致。

---

### FR-SLOT-005 调机看板（只读 · P0 基础）

**描述**：展示设备总数、整机空闲数、**各平台**槽位按状态计数表（空闲/使用中/异常合计）；异常 = `THROTTLED` + `BANNED` + `COOLDOWN` + `DEPRECATED`。

**AC-SLOT-005-1**：数据来自聚合 API，**不可** Excel 导入。  
**AC-SLOT-005-2**：「可立即交付组合」「号池可用」「缺口」「库存支撑天数」— **P0 展示「待 P1 号池」占位文案**，不造假数据。  
**AC-SLOT-005-3**：刷新间隔前端 60s 或手动刷新即可。

---

## 4. 非功能

- 分页默认 `pageSize=20`（对齐平台账号列表习惯）。  
- 列表响应富化：`keeperUserName`、`phoneDisplay`（设备编号 + 脱敏手机号）、各槽 `accountDisplayName`（不回传凭证）。  
- 审计：整机与槽位变更写 ops 操作日志（复用框架 `@ApiAccessLog`）。

---

## 5. 范围

### 5.1 In Scope（P0 切片）

| Slice | 交付 |
|-------|------|
| **P0-S1** | 本文档 + ADR-100 + API v0.1 |
| P0-S2 | Flyway + 字典 seed |
| P0-S3 | 后端 CRUD + 槽位 patch |
| P0-S4 | 前端 `SlotDeviceManage` + 手机 Tab |
| P0-S5 | `seed-slot-device` 50 台 |
| P0-S6 | 看板只读页 |

### 5.2 Out of Scope（显式 OUT）

| 项 | 说明 |
|----|------|
| **Excel 导入** | 用户决议 A；历史与公司资产 PRD 一致拒绝 |
| **飞书多维表格 / API 同步** | 运营可继续外部维护；系统不做双向同步 |
| 企微号池 CRUD | P1 · 例表 Sheet「企微号池」 |
| 槽位换绑向导与 `oa_slot_rebind_log` | P1 |
| 列表导出 Excel | P1 |
| 资产总览 KPI 卡片 | P1 可选 |
| 修改 `oa_phone` 表结构 | ADR-094 + ADR-100 |
| `oa_device` 槽位字段 | 禁止 |

### 5.3 P1 预告（无 AC）

- 换绑：已封 → 冷却 → 换号，写审计；第 3 次 → `DEPRECATED`。  
- 号池：绑定 `device_code` ↔ `slot_device_id`。  
- 看板：`min(企微空闲槽, 可用号)` 实算。

---

## 6. 数据项摘要

### 6.1 整机 `oa_slot_device`

| 字段 | UI | 必填 |
|------|-----|------|
| `device_code` | Input | ✅ |
| `shelf_code` | Input | ✅ |
| `phone_id` | PhoneSelect | ❌ |
| `primary_platform` | DictSelect `dict_slot_primary_platform` | ❌ |
| `device_status` | DictSelect `dict_slot_device_status` | ✅ |
| `online_status` | DictSelect `dict_slot_online_status` | ❌ |
| `keeper_user_id` | UserSelect | ❌ |
| `ip_group_id` | IpGroupTreeSelect | ❌ |
| `remark` | Textarea | ❌ |

### 6.2 槽位 `oa_phone_platform_slot`

| 字段 | UI | 必填 |
|------|-----|------|
| `platform_type` | 只读（7 槽固定） | — |
| `slot_status` | DictSelect `dict_platform_slot_status` | ✅ |
| 账号 FK | 平台选择器 | 状态非空闲时必填 |
| `ip_group_id` | IpGroupTreeSelect | ❌ |
| `assignee_user_id` | UserSelect | ❌ |
| `rebind_count` | InputNumber（企微） | 系统默认 0 |

---

## 7. 菜单

| 名称 | 父级 | path | 组件 |
|------|------|------|------|
| 设备槽位台账 | 6461 终端与通信号 | `slot-device` | `ops/company-asset/SlotDeviceManage` |
| 调机看板 | 同上或子 Tab | `slot-device/dashboard` | `ops/company-asset/SlotDashboard`（实现二选一，UX Slice 锁定） |

手机管理 6151：**不变**；增 Tab「平台槽位」。

---

## 8. 验收清单（P0 Gate）

- [ ] FR-SLOT-001～005 对应 **P0 用例** 100%（`TESTCASES` 在 P0-S3 起编写）  
- [ ] Seed 50 台与例表货位一一对应抽检 ≥3 台  
- [ ] 手机 Tab 与列表详情数据一致  
- [ ] Excel/飞书导入入口 **不存在**  
- [ ] `mvn verify` 槽位模块 IT 绿（P0-S3+）

---

## 9. 参考

- 例表：`设备槽位台账例表20261121.xlsx` — Sheets：设备槽位矩阵、调机看板、企微号池、槽位换绑记录、状态字典、使用说明