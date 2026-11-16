# PRD-M-Live-抖音投产管理

> **业务域**：M-Live 抖音直播投产  
> **功能模块**：单场直播为主线 · 费用/OA/财务闭环 · 作者/运营 ROI  
> **实现 SSOT（前端）**：`football-front/apps/web-ele/src/views/ops/roi/` · `football-front/docs/roi-audit-20261026.md` · `football-front/apps/web-ele/src/router/roi-tools.ts`  
> **版本**：v1.0 | 2026-10-30  
> **状态**：Draft（对齐已交付前端与后端 `/admin-api/ops/roi/**`）  
> **关联 UX**：[`UX-M-Live-抖音投产管理.md`](./UX-M-Live-抖音投产管理.md)  
> **全局规范**：[`docs/engineering/GLOBAL-CONVENTIONS.md`](../engineering/GLOBAL-CONVENTIONS.md)

---

## 0. 元信息

| 字段 | 值 |
|------|---|
| 模块代码 | **M-Live**（Football 路由名 `LiveRoiWorkbenchMenu`；菜单挂载于 **直播** 分组，见 `roi-tools.ts`） |
| 业务域 | 直播投产（LIVE-ROI） |
| 父 PRD | 与 [`PRD-业务版-v9.3.md`](./PRD-业务版-v9.3.md) 并列模块 PRD；**不**并入 M5 |
| 关联 UX | `docs/product/UX-M-Live-抖音投产管理.md` |
| 关联实现说明 | `DesignNotes.vue` §一～§八 · `PermissionsGuide.vue` |

---

## 1. 概述

### 1.1 产品愿景

以**每一场抖音直播**为主线，把账号采购与分配、排期与场次指标、费用申请与钉钉审批、财务确认成本、出纳付款清款、企微获客与现金营收归因串成一条可核对、可留痕的投产链；管理者与财务在同一租户内按岗位看到**授权范围内**的经营总览、原口径投入产出报表，以及**作者 vs 运营责任**两套 ROI 分析。

### 1.2 与 M5 财务管理的边界（必读）

| 维度 | **M-Live 抖音投产管理**（本 PRD） | **M5 财务管理**（[`PRD-M5-财务管理.md`](./PRD-M5-财务管理.md)） |
|------|-----------------------------------|---------------------------------------------------------------|
| 入口 | 菜单 **直播 → 抖音投产管理** · 路由 `/ops/roi` | 菜单 **财务管理 → 账号成本 / ROI 分析** · `/ops/finance/account-cost` · `/ops/finance/roi-analysis` |
| 数据主线 | 直播场次编号、ROI 业务主档（`kind=account/session/expense/…`）、钉钉/OA 财务域、场次级获客漏斗 | 平台账号维度 `oa_account` 采购/过程成本台账、订单归因至 IP 组/账号/人员 |
| ROI 口径 | **原投入产出报表**（DesignNotes §七）：投入产出比、成本收益率、现金回收倍数；作者/运营分析另用「有效现金收入 / 已确认唯一成本 / 费用后余额 / 现金回收倍数」 | **M5 公式**：`ROI = SUM(营收) / SUM(购买成本 + 过程成本)`（见 PRD-M5 §4.2.3） |
| API 前缀 | `/admin-api/ops/roi/**` · 财务 OA 嵌入 `/admin-api/ops/oa/**`（见 §6） | `/admin-api/ops/finance/**`（见 `API-M5-财务管理.md`） |
| 典型用户 | 账号管理员、新媒体运营、财务、出纳、运营经理、主播组负责人 | 财务、运营管理者、数据分析师 |
| 关系 | 账号采购可与 M4/M5 账号主数据**只读关联**（如 `master-accounts` 待关联提示）；**不**替代 M5 月结台账与 IP 组维度 ROI | 不承载直播场次、钉钉审批流、出纳清款计划 |

> **命名提示**：历史 CSV/UAT 中 `/ops/roi-analysis` 指向 **M5** `RoiAnalysis`，与本模块 `/ops/roi` **不同路由**，勿混用（见 [`OPS-MENU-ROUTE-INDEX.md`](../delivery/OPS-MENU-ROUTE-INDEX.md) 6147 行备注）。

### 1.3 术语表

| 术语 | 定义 |
|------|------|
| **工作台（workbench）** | 单页 `/ops/roi` 内 Tab；URL 查询参数 `?workbench=<key>` 深链 |
| **capabilities** | `GET /ops/roi/bootstrap` 返回的岗位能力布尔集（如 `report`、`finance`、`auditRead`），服务端鉴权 SSOT |
| **三个独立时间区间** | **营收周期**（收入发生）、**成本周期**（成本发生）、**注册周期**（用户注册）；报表与导出共用一组条件（DesignNotes §二） |
| **有效现金收入** | 作者/运营 ROI 分析口径：按支付成功时间统计的现金订单（与同作者多账号去重规则见 UX） |
| **已确认唯一成本** | 财务确认后、按来源去重的成本；预支与最终费用不得重复计入（DesignNotes §五） |
| **责任运营** | 按「领用与交接历史」有效区间，将收入/费用归集到当时负责的新媒体运营（非因果证明） |

### 1.4 目标与可观测指标

| 维度 | 目标 | 说明 |
|------|------|------|
| 闭环 | 场次—费用—审批—确认—付款可追踪 | 关键状态分离：审批通过 ≠ 财务确认 ≠ 出纳付款 |
| 权限 | 岗位 + 授权主播双重约束 | 列表/详情/导出/日志同范围；见 ADR-056 用户 SSOT |
| 可审计 | 业务写操作与日志一致 | 日志只读；历史完整性边界见 §FR-M-Live-007 |
| 分析 | 原报表 + 作者/运营双维 | 与 M5 聚合 ROI 并存、不互相覆盖 |

---

## 2. 用户与数据范围

角色职责与数据范围以 **`DesignNotes.vue` §三** 与 **`PermissionsGuide.vue`** 为准；下表为 PRD 摘要。

| 岗位 / 角色 | 主要职责 | 数据范围 | 典型默认工作台（无 `workbench` 参数时） |
|-------------|----------|----------|----------------------------------------|
| 总管理员（ADMIN/OWNER） | 全租户主播、账号、场次、费用、财务、出纳、企微、权限 | 当前租户全部 | `overview`（有 `manage` 时） |
| 账号管理员（ACCOUNT） | 采购账号、分配主播、库存与封禁 | 账号岗位 + 授权范围 | `account` |
| 新媒体运营（MEDIA） | 排期、场次指标、费用申请、企微（本人范围） | **仅分配给自己的主播** | `session` |
| 财务（FINANCE） | 审批核对、成本确认、核销、应付与清款计划 | 全部主播财务域数据 | `finance` |
| 出纳（CASHIER） | 登记付款、流水、退款凭证 | 已核准应付范围 | `cashier` |
| 运营经理（MANAGER） | 跨主播经营查看、督办 | 全部主播（查看；写入另授） | `overview` |
| 研发负责人 / 全局只读（VIEW_ALL） | 接入与经营只读 | 全部主播 | `overview` |
| 主播组 / IP 负责人（GROUP_VIEW） | 本组场次与漏斗 | 组内已授权主播 | `overview` 或 `report`（有 `report` 时） |
| 人事协作（PROJECT_VIEW） | 人事 OA，与财务费用区分 | 项目协作；经营另授 | 无投产 Tab 时仅 `permissions` |
| 外部兼职（CONTRACTOR） | 由内部登记任务与费用 | 无默认后台账号 | Out of Scope 登录 |

**服务端角色代码**（bootstrap `roles`）：`ADMIN`、`OWNER`、`MANAGER`、`FINANCE`、`CASHIER`、`ACCOUNT`、`MEDIA`、`VIEW_ALL`、`GROUP_VIEW`、`PROJECT_VIEW`、`HOST` 等；**HOST** 仅主播视角时隐藏「岗位权限说明」等 Tab（`hostOnly`）。

---

## 3. 范围

### 3.1 In Scope

| FR 编号 | 名称 | 优先级 | 工作台 key |
|---------|------|--------|------------|
| FR-M-Live-001 | 投产管理工作台壳、菜单与 bootstrap 能力 | P0 | （壳） |
| FR-M-Live-002 | 经营总览与回本预测 | P0 | `overview` |
| FR-M-Live-003 | 投入产出报表（三周期） | P0 | `report` |
| FR-M-Live-004 | 作者 / 运营 ROI 与责任、费用核对 | P0 | `author-roi` |
| FR-M-Live-005 | 账号管理工作台 | P0 | `account` |
| FR-M-Live-006 | 新媒体运营工作台（场次） | P0 | `session` |
| FR-M-Live-007 | 费用 / 财务 / 出纳（OA 财务域嵌入） | P0 | `expense` · `finance` · `cashier` |
| FR-M-Live-008 | 开播 IP 与场次黑名单 | P1 | `ip` |
| FR-M-Live-009 | 企微获客 | P1 | `wecom` |
| FR-M-Live-010 | 人员与主播权限 | P0 | `scope` |
| FR-M-Live-011 | 操作日志（只读） | P0 | `audit` |
| FR-M-Live-012 | 岗位权限说明（只读） | P2 | `permissions` |

页面内 **`DesignNotes`** 折叠说明为产品规则 SSOT 的 UI 镜像，随版本更新。

### 3.2 Out of Scope / Phase 2

1. ❌ **M5 账号成本台账 CRUD**、IP 组维度 ROI 趋势（见 M5 PRD Out of Scope 的反向：本模块不实现 M5 页面）
2. ❌ **M10 数据采集**、外部 SSO、独立登录页（Phase Gate 全局 Out of Scope）
3. ❌ 操作日志的增删改（仅 GET；见 `roi-audit-20261026.md`）
4. ❌ 自动创建兼职人员后台账号或授予 MEDIA 权限（DesignNotes §三末）
5. ❌ 人事 OA 主流程（独立路由 `/ops/hr-oa`，见 `roi-tools.ts`；非本模块 FR）
6. ❌ 将未知历史审计字段补造为完整前后值

---

## 4. 路由与导航

| 项 | 值 |
|----|-----|
| Football 路由 | `/ops/roi` |
| 组件 | `ops/roi/index`（`index.vue`） |
| 菜单 | **直播** 分组下 **抖音投产管理**（`appendRoiToolMenus` 注入；复用员工已有 Live 菜单，不新建 permission 分组） |
| 深链 | `/ops/roi?workbench=<key>`，`changeTab` 同步 `router.replace` |
| Tab 标题 | 当前工作台中文名（`setTabTitle`） |
| 默认 landing | 见 §2 表；实现顺序：`manage→overview`，`finance→finance`，`cashier→cashier`，`account→account`，`session→session`，`ipUse→ip`，否则 `overview` |

---

## 5. 工作台清单与用途

| workbench key | 名称 | 目的 | 可见条件（capabilities / 角色） |
|---------------|------|------|----------------------------------|
| `author-roi` | 作者 / 运营 ROI | 作者主线收入 vs 运营责任区间归集；领用交接、唯一费用核对 | `report` 或 `readAll` 或 `account` 或 `finance` 或 `manage` |
| `overview` | 经营总览 | 按开播日期统一查场次、成本、营收、获客漏斗与回本预测 | `report` 或 `readAll` |
| `report` | 投入产出报表 | 三周期独立筛选；汇总/场均/展开场次；原报表比例字段 | `report` 或 `readAll` |
| `account` | 账号管理工作台 | 采购档案、库存关联、封禁、分配主播、审批发起 | `account` 或 `readAll` |
| `session` | 新媒体运营工作台 | 排期、直播指标、鱼塘/小风车、截图 OCR、费用关联场次 | `session` 或 `readAll` |
| `expense` | 费用申请与审批 | OA **finance** 域：报销/预支/欠款等申请与钉钉轨迹 | `session` 或 `account` 或 `finance` 或 `readAll` |
| `finance` | 财务工作台 | OA **finance** 域：成本确认、核销、应付、清款计划 | `finance` 或 `readAll` |
| `cashier` | 出纳工作台 | OA **finance** 域：付款登记、渠道合并清款、退款 | `cashier` 或 `readAll` |
| `ip` | 开播 IP 与场次 | 当前 IP、前三段黑名单、开播前风险提示 | `ipUse` 或 ADMIN/OWNER/MANAGER/VIEW_ALL |
| `wecom` | 企微获客 | 链接、欢迎语、客户列表；与主播/场次关联 | `wecom` 或 `readAll` |
| `scope` | 人员与主播权限 | 运营—主播范围、岗位能力配置（写需 `manage` / `configureRoles`） | `manage` |
| `audit` | 操作日志 | 组合筛选、详情、业务行内入口；只读 | `auditRead` |
| `permissions` | 岗位权限说明 | 岗位—范围—允许/禁止对照；不修改授权 | 非 `hostOnly` |

**只读提示**：拥有 `readAll` 但无对应写 capability 时，业务工作台以只读方式打开（`readOnlyPage`）。

---

## 6. 指标与公式

### 6.1 投入产出报表（`report` / DesignNotes §七）

沿用**原投入产出报表**字段；金额、人数、次数分开统计；跨场人数合计**不得**当作全周期去重人数。

| 指标 | 公式 | 分母为 0 |
|------|------|----------|
| **投入产出比** | （营收 − 成本）÷ 营收 | 显示「—」 |
| **成本收益率** | （营收 − 成本）÷ 成本 | 显示「—」 |
| **现金回收倍数** | 营收 ÷ 成本 | 显示「—」 |

现金营收与平台音浪/虚拟币等分开；缺少场次归因的收入不强行分摊到某一场。

### 6.2 作者 / 运营 ROI（`author-roi` · `GET /ops/roi/analysis`）

| 指标 | 含义 | 公式/说明 |
|------|------|-----------|
| 有效现金收入 | 支付成功时间落在营收周期 | 同作者同期多账号只计一份收入（页面提示） |
| 已确认唯一成本 | 成本发生日期落在成本周期 | 采购只记一次；待确认/冲突另列 |
| 费用后余额 | 非「公司净利润」 | 收入 − 确认成本 |
| 现金回收倍数 | 分析卡片与构成说明 | 收入 ÷ 确认成本；分母 0 或未知为「—」 |

高级筛选可开关 **独立营收 / 成本 / 注册周期**（与 `report` 三周期语义一致）。注册周期为空表示不限，仅作客户队列筛选。

### 6.3 与 M5 ROI 对照

- **M5**：`SUM(pay_amount) / (SUM(购买成本)+SUM(过程成本))`，维度 IP 组/账号/人员，5min 刷新趋势。  
- **M-Live**：场次与直播费用/OA 闭环 + 上表两套口径；**禁止**在 M-Live 页面宣称使用 M5 分母公式，或在 M5 页面宣称包含钉钉清款状态。

---

## 7. FR-M-Live-004 作者 vs 运营责任（摘要）

### 7.1 子 Tab（`AuthorOperatorRoi.vue`）

| 子 Tab | name | 目的 | 读权限 |
|--------|------|------|--------|
| 作者 ROI | `author` | 按作者维度汇总、排行、趋势、成本结构 | `capabilities.report` 或 `readAll` |
| 运营责任 ROI | `operator` | 按责任运营维度；可下钻责任区间 | 同上 |
| 领用与交接历史 | `responsibility` | 作者—运营有效区间、账号领用/归还 | `report` 或 `account` 或 `manage` |
| 唯一费用与来源核对 | `costs` | 费用来源、确认状态、跳转核对 | `report` 或 `finance` 或 `account` |

### 7.2 业务规则

- **作者**为收入核算主线；**运营**按当时有效责任区间归集，**不代表**证明某账号或投流导致收入（页面 Alert SSOT）。
- 未归属收入/成本通过 `quality.unassignedRevenue` / `unassignedCost` 入口单独查看，不以 0 补齐。
- 明细抽屉支持导出同口径 CSV（`GET /ops/roi/analysis/export`）。

### 7.3 验收标准（节选）

**AC-M-Live-004-1**（作者维度查询）  
- Given 用户具备 `report`  
- When 在作者 ROI 选择营收/成本周期并查询  
- Then `GET /ops/roi/analysis` 返回 `summary`、`rows`、`trend`；无数据时表格空态文案为「当前范围没有可核验数据」

**AC-M-Live-004-2**（运营责任下钻）  
- When 在运营 ROI 打开「责任区间」明细  
- Then 调用 `GET /ops/roi/responsibility/page` 或 analysis details kind=`responsibilities`

**AC-M-Live-004-3**（三周期高级模式）  
- When 开启「独立营收/成本/注册周期」并分别选择日期  
- Then 请求参数含 `revenueStart/End`、`costStart/End`、可选 `registerStart/End`

---

## 8. FR-M-Live-007 OA 财务域（费用 / 财务 / 出纳）

三个工作台嵌入 **`OaWorkbench`**，`domain="finance"`，`embedded=true`：

- **expense**：运营/账号发起报销、预支、渠道欠款等；钉钉模板权限以 `GET /ops/oa/roi-permissions` 核验后方可发起。
- **finance**：财务确认成本、预支核销、渠道应付；**不能**登记出纳付款图。
- **cashier**：在已确认应付范围内登记付款、合并清款、退款凭证。

审批编号与钉钉实例 ID 分别保存；状态链：审批通过 → 财务确认 → 出纳付款（DesignNotes §五）。  
审计日志中 OA 实例类型 `recordType=ops_oa_instance`，审批成本候选 `ops_oa_cost_candidate`（见 `roi-audit-20261026.md`）。

---

## 9. API 面（高层）

> HTTP 前缀：**`/admin-api`** + 下表路径（前端 `requestClient` 已省略此前缀）。  
> **不**在本 PRD 发明未在 `api.ts` / `author-roi-api.ts` / `responsibility-api.ts` / 审计文档出现的请求体字段。

### 9.1 `/admin-api/ops/roi/**`

| 分组 | 方法 | 路径 | 用途 |
|------|------|------|------|
| 壳 | GET | `/bootstrap` | 用户、roles、capabilities、authors、processes、counts |
| 主档 | GET | `/records?kind=` | kind：`account` `session` `expense` `channel` `approval` `payment` `blacklist` |
| 主档 | GET/POST | `/records/{id}` · `/records/{kind}` | 详情与保存（乐观锁 `version`） |
| 报表 | GET | `/report` | 三周期投入产出报表 |
| 预测 | GET | `/forecast` | 回本预测（overview 内嵌） |
| 分析 | GET | `/analysis` · `/analysis/details` · `/analysis/export` | 作者/运营 ROI |
| 责任 | GET/POST | `/responsibility/bootstrap` · `/page` · `/detail/{id}` · `/accounts` · `/conflicts` · `/assignments` 等 | 领用与交接 |
| 库存 | GET | `/master-accounts` | 待关联原平台账号 |
| IP | GET | `/ip/current` · `/ip/check` | 开播 IP |
| 企微 | GET/POST | `/wecom` · `/wecom/options` · `/wecom/links` · `/wecom/welcome` · `/wecom/members` | 获客配置 |
| 权限 | GET/POST | `/scopes` | 主播数据范围 |
| 财务动作 | POST | `/expense/review` · `/payments` | 财务确认 · 出纳付款 |
| 审批 | POST/GET | `/approval/start` · `/approval/sync` · `/approval/link` | 钉钉关联 |
| 附件 | POST/GET | `/attachments` · `/attachments/{id}` | 上传与下载 |
| OCR | POST | `/ocr/recognize` | 下播截图识别 |
| 审计 | GET | `/audit-logs` · `/audit-logs/{id}` · `/audit-logs/groups` · `.../events` | 只读日志 |

### 9.2 `/admin-api/ops/oa/**`

| 方法 | 路径 | 用途 |
|------|------|------|
| GET | `/roi-permissions` | 当前员工钉钉模板发起权限 |

其余 OA 实例读写由 **`OaWorkbench`（finance 域）** 调用，路径以该组件及后端 OA 模块为准；E2E 与 API Spec 切片时再落 `API-M-Live-*.md`。

---

## 10. 页面清单与页级 AC

| 页面 ID | 名称 | Football 路由 | FR |
|---------|------|---------------|-----|
| P-M-Live-001 | 抖音投产管理（多工作台单页） | `/ops/roi` | FR-M-Live-001～012 |

**AC-M-Live-P001**（无权限空态）  
- Given bootstrap 成功但 `tabs` 为空  
- Then 展示「当前账号尚未分配投产管理权限」警告

**AC-M-Live-P002**（workbench 深链）  
- When 访问 `/ops/roi?workbench=audit` 且具备 `auditRead`  
- Then 激活操作日志 Tab 且 Tab 标题为「操作日志」

**AC-M-Live-P003**（M5 隔离）  
- When 用户仅有 `oa:roi:list`（M5）  
- Then 可打开 `/ops/finance/roi-analysis`，**不**自动获得 `/ops/roi` 菜单（除非另授 Live 菜单与 bootstrap 能力）

---

## 11. 非功能需求

| 项 | 要求 |
|----|------|
| 租户隔离 | 全表 `tenant_id`；bootstrap 与 records 按租户 + 岗位范围 |
| 用户 SSOT | 写入/回显用户 ID 遵循 ADR-056 |
| 时间 | 业务展示北京时间；无时区历史保留原墙上时间（审计文档） |
| 失败策略 | 请求失败清空当前业务行；快速切换忽略过期响应（审计文档） |
| 敏感字段 | 日志与详情脱敏（身份证、银行卡、令牌等） |

---

## 12. 交叉引用

| 文档 | 关系 |
|------|------|
| [`PRD-M5-财务管理.md`](./PRD-M5-财务管理.md) | 互补：账号台账 ROI vs 直播投产 |
| [`UX-M5-财务管理.md`](./UX-M5-财务管理.md) | P-M5-003 ROI 分析 UI 独立于 P-M-Live-001 |
| [`UX-M-Live-抖音投产管理.md`](./UX-M-Live-抖音投产管理.md) | 本模块交互与线框 |
| [`OPS-MENU-ROUTE-INDEX.md`](../delivery/OPS-MENU-ROUTE-INDEX.md) | Football 路由索引（含运行时注入 `/ops/roi`） |
| `football-front/docs/roi-audit-20261026.md` | 操作日志契约 |

---

## CHANGELOG

| 日期 | 版本 | 说明 |
|------|------|------|
| 2026-10-30 | v1.0 | 首版：自 DesignNotes / index.vue / AuthorOperatorRoi / api.ts 与 M5 边界整理 |

---

*下一步（按 Phase 方法，非本任务）：`API-M-Live-抖音投产管理.md` · `SLICES-M-Live-*` · `CHECKLIST-M-Live` · `TESTCASES-M-Live`。*
