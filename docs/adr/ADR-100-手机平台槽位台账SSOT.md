# ADR-100 · 手机平台槽位台账 SSOT

**状态**：已接受（草案 · P0-S1 Spec）  
**日期**：2026-11-24  
**决策者**：产品 + 研发（用户决议见下文）  
**关联**：[`PRD-设备槽位台账.md`](../product/PRD-设备槽位台账.md) · [`API-设备槽位台账.md`](../engineering/API-设备槽位台账.md) · [ADR-094](./ADR-094-公司资产管理模块整合.md) · [ADR-056](./ADR-056-Football用户身份SSOT.md) · [ADR-098](./ADR-098-公司资产四类账号统一主数据关联.md) · [ADR-096](./ADR-096-资产盘点IP组维度挂接.md)  
**输入**：运营例表 `设备槽位台账例表20261121.xlsx`（2026-11-21）

---

## 背景

运营以 Excel/飞书维护 **「一机一行 × 7 平台槽位」** 矩阵（设备编号、货位、整机状态 + 企微/个微/抖音/快手/公众号/服务号/视频号各槽位的账号、状态、使用人）。整机单一状态无法表达分平台占用；与现网 **`oa_device`**（非手机硬件，V223）域不同，**不得**用设备管理表承载手机槽位。

仓库内此前 **零**「设备槽位」产品 Spec；M2「槽位」为版式语义，与本需求无关。

---

## 用户决议（2026-11-24）

| 议题 | 选项 | 决议 |
|------|------|------|
| 整机 SSOT | A 扩展 `oa_phone` / **B 独立整机主表 + FK `oa_phone`** | **B** |
| 货位 | A 必填且租户内唯一 / B 可选 / C 必填不唯一 | **A** |
| 入口 | A 独立菜单 / B 仅手机 Tab / **C 独立菜单 + 手机 Tab** | **C** |
| 数据进系统 | A 手工 CRUD + seed / B Excel 导入 | **A**（不做 Excel 导入） |

---

## 决策

### 1. 实体与 ER（SSOT）

**整机台账主表** `oa_slot_device`（命名表达「槽位账本中的物理机」，≠ `oa_device`）：

| 列 | 类型 | 约束 | 说明 |
|----|------|------|------|
| `id` | BIGINT | PK | 雪花 |
| `tenant_id` | BIGINT | NOT NULL | 租户隔离 |
| `device_code` | VARCHAR(32) | NOT NULL | 运营设备编号，例 `D001`；**租户内唯一** |
| `shelf_code` | VARCHAR(32) | NOT NULL | 货位，例 `R01-L1-P01`；**租户内唯一**（用户决议 A） |
| `phone_id` | BIGINT | NULL, FK → `oa_phone.id` | 关联 M4 手机主数据；**0..1**，不反向改写 `oa_phone` 列 |
| `primary_platform` | VARCHAR(32) | NULL | `@InDict("dict_slot_primary_platform")` |
| `device_status` | VARCHAR(32) | NOT NULL | `@InDict("dict_slot_device_status")`；默认 `PENDING_VERIFY`（待核实） |
| `online_status` | VARCHAR(32) | NULL | `@InDict("dict_slot_online_status")`；默认 `UNKNOWN` |
| `keeper_user_id` | BIGINT | NULL | 整机责任人 · UserSelect · ADR-056 |
| `ip_group_id` | BIGINT | NULL | 可选整机归属 IP 组（近「使用部门」；非强制） |
| `remark` | VARCHAR(512) | NULL | |
| 审计列 | | | `creator` / `create_time` / `updater` / `update_time` / `deleted` |

**平台槽位子表** `oa_phone_platform_slot`（一机每平台 **至多一行**）：

| 列 | 类型 | 约束 | 说明 |
|----|------|------|------|
| `id` | BIGINT | PK | |
| `tenant_id` | BIGINT | NOT NULL | |
| `slot_device_id` | BIGINT | NOT NULL, FK → `oa_slot_device.id` | |
| `platform_type` | VARCHAR(32) | NOT NULL | `@InDict("dict_platform_slot_type")` · 固定 **7** 值 |
| `slot_status` | VARCHAR(32) | NOT NULL | `@InDict("dict_platform_slot_status")`；默认 `NOT_OPENED` |
| `internal_account_id` | BIGINT | NULL | 抖音 / 快手 / 公众号 / 服务号 / 视频号 → `oa_account` |
| `personal_wechat_id` | BIGINT | NULL | 个微 → `oa_personal_wechat_account` |
| `wework_employee_id` | BIGINT | NULL | 企微 → `oa_wework_employee` |
| `ip_group_id` | BIGINT | NULL | 槽位使用部门（IP 组，可选） |
| `assignee_user_id` | BIGINT | NULL | 槽位使用人 · UserSelect |
| `rebind_count` | INT | NOT NULL DEFAULT 0 | 企微换号次数；**仅企微槽位**维护 |
| `cooldown_until` | DATETIME | NULL | 冷却到期（P1 换绑流程写入） |
| `remark` | VARCHAR(512) | NULL | |
| 唯一键 | | `uk_slot_device_platform (tenant_id, slot_device_id, platform_type)` | |

**P1 实体（本 ADR 定名，P0 不建表）**：

| 表 | 用途 |
|----|------|
| `oa_wework_number_pool` | 企微号池（例表 Sheet「企微号池」） |
| `oa_slot_rebind_log` | 槽位换绑审计（例表 Sheet「槽位换绑记录」） |

### 2. ER 图

```mermaid
erDiagram
  oa_slot_device ||--o{ oa_phone_platform_slot : has
  oa_slot_device }o--o| oa_phone : phone_id
  oa_phone_platform_slot }o--o| oa_account : internal_account_id
  oa_phone_platform_slot }o--o| oa_personal_wechat_account : personal_wechat_id
  oa_phone_platform_slot }o--o| oa_wework_employee : wework_employee_id
  oa_slot_device }o--o| oa_ip_group : ip_group_id
  oa_phone_platform_slot }o--o| oa_ip_group : ip_group_id
```

### 3. 平台集合（`dict_platform_slot_type`）

与例表列块一致，**P0 固定 7 项**（不按 `dict_platform_type` 全量展开）：

| 字典值 | 标签 | 账号 FK 列 |
|--------|------|------------|
| `WEWORK` | 企微 | `wework_employee_id` |
| `PERSONAL_WECHAT` | 个微 | `personal_wechat_id` |
| `DOUYIN` | 抖音 | `internal_account_id` |
| `KUAISHOU` | 快手 | `internal_account_id` |
| `OFFICIAL_ACCOUNT` | 公众号 | `internal_account_id` |
| `SERVICE_ACCOUNT` | 服务号 | `internal_account_id` |
| `CHANNEL` | 视频号 | `internal_account_id` |

### 4. 状态枚举（对齐例表「状态字典」Sheet）

| 字典 | 值（code → 含义） |
|------|-------------------|
| `dict_slot_device_status` | `PENDING_VERIFY` 待核实 · `IDLE` 空闲 · `IN_USE` 在用 · `REPAIR` 维修 · `SCRAPPED` 报废 |
| `dict_platform_slot_status` | `NOT_OPENED` 未开通 · `IDLE` 空闲 · `IN_USE` 使用中 · `THROTTLED` 限流 · `COOLDOWN` 冷却 · `BANNED` 已封 · `DEPRECATED` 已弃用 |
| `dict_slot_primary_platform` | `TBD` 待定 · `WEWORK_PRIMARY` 企微主用 · `DOUYIN_PRIMARY` 抖音主用 · （P1 可扩） |
| `dict_slot_online_status` | `UNKNOWN` 未知 · `ONLINE` 在线 · `OFFLINE` 离线 |

### 5. 业务规则（写入校验）

1. **强关联（1501）**：槽位账号列仅能经对应选择器提交 ID；保存前 `assertInTenant` + 账号存在且启用策略与 M4 一致。
2. **空闲槽位（1500）**：`slot_status = IDLE` 时 **`assignee_user_id`、`ip_group_id`、三类账号 FK 必须为空**；否则拒绝。
3. **企微换号**：`rebind_count >= 3` 时禁止将状态改为非 `DEPRECATED`（P1 换绑向导强化；P0 手工编辑须遵守）。
4. **`device_code` / `shelf_code`**：租户内唯一；格式 **不** 在 DB CHECK 强制，运营规范 `Dxxx`、`Rxx-Lx-Pxx` 由 seed/培训保证。
5. **`phone_id`**：可选；若填写则同一 `phone_id` 在租户内 **至多关联一台** `oa_slot_device`（1:0..1）。
6. **用户字段**：`keeper_user_id` / `assignee_user_id` 经 `FootballSystemUserValidator.resolveStorableUserId`；回显 `resolvePresentableUserId`（ADR-056）。
7. **全表 `tenant_id`**（1504）。

### 6. 菜单与权限（用户决议 C）

| 项 | 决策 |
|----|------|
| 独立菜单 | 公司资产管理 · 分组 **6461 终端与通信号** 下新增叶子 **设备槽位台账**，path `slot-device`，component `ops/company-asset/SlotDeviceManage`（menu_id 在 P0-S2 Flyway 分配，本文不写死 id） |
| 手机 Tab | `PhoneManage` 详情抽屉 Tab **「平台槽位」**；有 `phone_id` 关联时展示只读/快捷跳转；无关联时提示「未建档」并可选「从手机创建台账」 |
| 看板 | 子路由 `slot-device/dashboard` 或同页 Tab **调机看板**；P0 **只读** 聚合 |
| 权限前缀 | `ops:slot-device:list|get|create|update|delete`；槽位 patch `ops:slot-device:update`；看板 `ops:slot-device:view-dashboard` |

### 7. 数据进入方式（用户决议 A）

- **P0**：UI 手工 CRUD + `seed-slot-device`（对齐例表 50 台骨架：`D001–D050`、货位 `R01-L1-P01`…）。
- **禁止**：Excel/飞书全量导入、双向同步。
- **P1 可选**：列表导出 Excel（只导出，无导入）。

### 8. 与 ADR-094 的关系（和解条款）

| ADR-094 条款 | ADR-100 立场 |
|--------------|--------------|
| **手机 Option A**：P0 不修改 `oa_phone` 表结构 | **维持**：槽位整机字段落在 **`oa_slot_device`**，**不**向 `oa_phone` 增货位/槽位列 |
| 手机管理（6151）仍为 M4 手机 CRUD | **不变**；通过可空 `phone_id` **松耦合**关联 |
| 设备管理（6438）管非手机硬件 | **`oa_device` 不承载** 本矩阵；语义冲突以本 ADR 为准 |
| 「2 终端与通信号」分组 | 槽位台账与该组 **手机、设备并列** |

**结论**：ADR-094 §3.2「本期不调整 `oa_phone`」与决议 **B** 不冲突——独立主表避免动手机 schema，同时满足运营「D001 / 货位」账本 SSOT。

### 9. 调机看板口径（P0 只读）

聚合自 `oa_slot_device` + `oa_phone_platform_slot`（**不含**号池表 P0）：

| 指标 | 口径 |
|------|------|
| 设备总数 | `count(oa_slot_device)` 未删 |
| 设备空闲 | `device_status = IDLE` |
| 各平台槽位分项 | 按 `platform_type` × `slot_status` 计数 |
| 可立即交付（企微） | `platform_type=WEWORK` 且 `slot_status=IDLE` 的槽位数（**P0 不算**号池 `min`；P1 接入号池后对齐例表公式） |
| 手工参数 | **P0 不实现**（OQ-100-01 / OQ-100-05）；仅展示聚合 + P1 号池占位；`demand_units` / `daily_burn_rate` 留待 P0-S6 或 P1 |

### 10. 非目标（P0 / 本期 Spec）

- Excel / 飞书导入与同步  
- 奥创 / 采集 **在线状态** 自动回填  
- 槽位写入 `oa_device`  
- 企微号池 CRUD、换绑向导（→ P1）  
- 资产总览 KPI 卡片联动（→ P1 可选）

### 11. 开放项（P0-S2 前须关闭或写入 Flyway Slice）

| ID | 议题 | 决议（2026-11-24 · P0-S2） |
|----|------|--------------------------|
| OQ-100-01 | 看板手工参数存储位置 | **P0 不实现**手工参数编辑；看板为**只读查询统计页**（管理用），仅 `GET /slot-device/dashboard` 聚合；`manualParamsSupported=false`；PATCH `dashboard-params` 推迟 **P0-S6 / P1** |
| OQ-100-02 | 创建整机是否必须同时绑定 `phone_id` | **否** — **先建档**；`phone_id` 可空；允许后补手机 |
| OQ-100-03 | 平台账号选择器是否按平台过滤 `dict_platform_type` | **是**；槽位写入校验采用决议 **A**：`platformType` 匹配 **且** 关联实体在租户内 **启用**（`oa_account` 等为 `NORMAL`/`ENABLED`，对齐 M4） |
| OQ-100-04 | 手机 ↔ 整机双向关联方式 | **不修改 `oa_phone` 表**（ADR-094 Option A）；整机侧 `oa_slot_device.phone_id` 可选 FK；手机侧反查经 **`GET /admin-api/ops/phone/{id}/slot-device`**（与手机 Tab 同一数据）；**不**增 `oa_phone.slot_device_id` |
| OQ-100-05 | 调机看板交互 | **只读**；P0 **无** Excel 导入、**无**看板手工参数表单 |

**OQ-100-02 / OQ-100-04 补充**：手机管理与槽位台账 **均可** 维护 `phone_id` 关联（整机 update 可填/改/清；手机 Tab「创建设备台账」预填 `phone_id`），受租户内 `phone_id` 唯一约束。

---

## 后果

- **正面**：运营矩阵有规范化 SSOT；M4 账号强关联一致；不动 `oa_phone` schema。  
- **负面**：`device_code` 与 `oa_phone.device_number` 可能短期不一致，需运营规范或后续对账工具。  
- **风险**：双入口（列表 + 手机 Tab）须保证 `phone_id` 1:1 关联约束与跳转一致。

---

## 验收（ADR 级）

- [ ] P0-S1：PRD / API / 本 ADR 评审通过  
- [x] P0-S2：Flyway 两表 + 字典 seed（V233）+ 菜单权限（V234）+ 后端 CRUD 骨架  
- [ ] P0-S3–S6：见 [`PRD-设备槽位台账.md`](../product/PRD-设备槽位台账.md) DoD  

---

## 参考

- [`PRD-公司资产管理-整合.md`](../product/PRD-公司资产管理-整合.md) §3.2  
- 例表：`设备槽位台账例表20261121.xlsx`（6 Sheets）