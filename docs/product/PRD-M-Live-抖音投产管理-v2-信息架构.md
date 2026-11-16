# PRD-M-Live-抖音投产管理 v2 · 信息架构与功能地图

> **版本**：v2.0 | 2026-10-31  
> **状态**：Draft（仅 IA / 功能拆分；**不**新增 handoff 02 未列 API/字段）  
> **取代关系**：**不**替代 [`PRD-M-Live-抖音投产管理.md`](./PRD-M-Live-抖音投产管理.md) 与 [`docs/handoff/roi-20261030/01-产品PRD.md`](../handoff/roi-20261030/01-产品PRD.md)；本文件为 **导航与产品边界** 重设计 SSOT  
> **关联 UX**：[`UX-M-Live-抖音投产管理-v2-页面设计.md`](./UX-M-Live-抖音投产管理-v2-页面设计.md)  
> **核算与接口 SSOT**：handoff [`02-技术逻辑开发方案.md`](../handoff/roi-20261030/02-技术逻辑开发方案.md) · [`01-产品PRD.md`](../handoff/roi-20261030/01-产品PRD.md)

---

## 0. 设计动机（相对 v1 / 现状）

| 问题（现状） | v2 原则 |
|--------------|---------|
| 单页 `/ops/roi` 挂 **14+ Tab**，分析、作业、资金、治理混排 | 按 **四域** 拆分心智与路由，每域 ≤5 个二级入口 |
| `author-roi` 同时承载 **分析 + 责任维护 + 费用核对** | **分析** 只保留作者/运营 ROI；责任与费用核对归入 **治理 / 资金** |
| `bootstrap.capabilities` 与 **原生岗位范围**（客服/MEDIA/IP）两套叙事并存 | 菜单可见性仍用 capabilities；**数据范围文案与拒绝** 以原生 scope + 服务端为准（handoff 01 §3、02 §7） |
| 「投产比 / ROI / 现金回收倍数」在 **报表三公式** 与 **作者分析** 混用 | 各页面 **固定口径徽章**（见 §5） |
| `/ops/authorized-data` 与 ROI 壳无 IA 关系 | 纳入 **治理 · 授权数据查询**，与 ROI bootstrap **解耦**（handoff 03 §2） |

---

## 1. 四域功能地图

```
M-Live 抖音投产（Football 菜单：直播 → 抖音投产管理）
├── A. 经营分析（读为主）
├── B. 直播作业（写主档、排期、获客）
├── C. 资金与成本（OA 财务 + 费用台账核对）
└── D. 治理与权限（范围、责任、委派、审计、原生只读）
```

### 1.1 A · 经营分析

| 功能 ID | 名称 | 用户目标 | 数据/接口 SSOT | 原 workbench |
|---------|------|----------|----------------|--------------|
| A-001 | 经营总览 | 按开播日看场次、成本、营收、漏斗、回本预测 | `GET /ops/roi/report` 类 overview 查询 · `GET /ops/roi/forecast` | `overview` |
| A-002 | 投入产出报表 | 三周期独立筛选；原 17 列报表三比例 | `GET /ops/roi/report` · FR-M-Live-003 | `report` |
| A-003 | 作者 ROI | 作者维度有效现金收入、唯一成本、费用后余额、**现金回收倍数** | `GET /ops/roi/analysis` dimension=author | `author-roi` 子 Tab `author` |
| A-004 | 运营责任 ROI | 按责任运营汇总；下钻责任区间与订单/费用 | 同上 dimension=operator · details kind | `author-roi` 子 Tab `operator` |
| A-005 | 分析导出 | 汇总/订单/费用/客户 CSV | `GET /ops/roi/analysis/export` · MEDIA/局部成本 **禁用**（handoff 01 §7） | author-roi 内 |

**Out of scope（保持 handoff 不变）**：单账号/单场精确营收排行、完整因果获客、将作者总收入复制到各账号（handoff 01 §2、§6）。

### 1.2 B · 直播作业

| 功能 ID | 名称 | 用户目标 | 数据/接口 SSOT | 原 workbench |
|---------|------|----------|----------------|--------------|
| B-001 | 账号管理 | 采购档案、库存、分配主播、封禁、审批发起 | `GET/POST /ops/roi/records` kind=account · `master-accounts` | `account` |
| B-002 | 新媒体运营（场次） | 排期、指标、鱼塘/小风车、OCR、**直播费用草稿**（MEDIA 路径） | kind=session/expense · `POST /ops/roi/records/expense` + 分类字段 | `session` |
| B-003 | 费用申请与审批 | 报销/预支/欠款钉钉流 | OA finance 嵌入 · `GET /ops/oa/roi-permissions` | `expense` |
| B-004 | 开播 IP 与黑名单 | 开播前 IP 风险提示 | `GET /ops/roi/ip/*` | `ip` |
| B-005 | 企微获客 | 链接、欢迎语、客户列表 | `GET/POST /ops/roi/wecom*` | `wecom` |

**MEDIA 约束（产品，非新规则）**：仅见已分类抖音直播局部成本；草稿保存不触发财务确认（handoff 01 §7 · 02 §5 · `POST .../expense`）。

### 1.3 C · 资金与成本

| 功能 ID | 名称 | 用户目标 | 数据/接口 SSOT | 原 workbench |
|---------|------|----------|----------------|--------------|
| C-001 | 财务工作台 | 成本确认、核销、应付、清款计划 | OA finance 嵌入 | `finance` |
| C-002 | 出纳工作台 | 付款登记、合并清款、退款凭证 | OA finance · `POST /ops/roi/payments` | `cashier` |
| C-003 | 费用总账与来源核对 | 分页台账、来源去重、归属、**业务分类** | `GET/POST /ops/roi/cost-ledger/*` · 表 `roi_cost_source` / `roi_cost_attribution` / `roi_cost_classification` | 原 `author-roi` → `costs` |
| C-004 | 费用状态链说明 | 审批通过 ≠ 确认成本 ≠ 出纳付款 | DesignNotes §五 · handoff 02 §3 | 各资金页页眉 |

### 1.4 D · 治理与权限

| 功能 ID | 名称 | 用户目标 | 数据/接口 SSOT | 原入口 |
|---------|------|----------|----------------|--------|
| D-001 | 经营责任（领用/交接） | 作者—运营有效区间、账号领用/归还/交接 | `GET/POST /ops/roi/responsibility/*` · 表 `roi_author_operator_assignment` 等 | `author-roi` → `responsibility` |
| D-002 | 人员与主播范围 | 运营—主播授权、岗位能力配置 | `GET/POST /ops/roi/scopes` · bootstrap `manage` | `scope` |
| D-003 | 新媒体只读委派 | 单跳 MEDIA_READ 授予/撤销 | `GET/POST /ops/roi/media-delegations/*` | `media-delegations` |
| D-004 | 授权业务数据（原生只读） | 客服/IP 等按原生边界查订单/客户/料码/IP 组 | **非** ROI bootstrap · `/admin-api/.../native-read*` · 路由 `/ops/authorized-data` | 独立页 |
| D-005 | 操作日志 | 组合筛选、详情只读 | `GET /ops/roi/audit-logs*` | `audit` |
| D-006 | 岗位权限说明 | 岗位—范围—允许/禁止对照 | 只读 · `PermissionsGuide` | `permissions` |

**权限铁律**：未配置原生范围 → 明确拒绝，**不回退全站**（handoff 01 P17 · 02 §7）。

---

## 2. 路由与产品拆分（v2 提案）

> 实现阶段再落 router PR；此处为 **产品路由族**，字段与 API **不增不减**。

| 路由 | 产品名 | 域 | 懒加载理由 |
|------|--------|-----|------------|
| `/ops/roi` | 投产管理首页（重定向） | — | 按角色默认 landing（§3） |
| `/ops/roi/analytics` | 经营分析 | A | ECharts + 大查询与作业表单分离 |
| `/ops/roi/analytics/report` | 投入产出报表 | A | 三周期报表独立 chunk |
| `/ops/roi/analytics/author` | 作者 ROI | A | `AuthorOperatorRoi` 分析半部 |
| `/ops/roi/analytics/operator` | 运营责任 ROI | A | 同上 |
| `/ops/roi/operations/account` | 账号管理 | B | 大表单 + 附件 |
| `/ops/roi/operations/session` | 新媒体运营 | B | 场次 + OCR |
| `/ops/roi/operations/expense` | 费用申请 | B | OA 嵌入 |
| `/ops/roi/operations/ip` | 开播 IP | B | 轻量 |
| `/ops/roi/operations/wecom` | 企微获客 | B | 集成面板 |
| `/ops/roi/finance/desk` | 财务工作台 | C | OA 嵌入 |
| `/ops/roi/finance/cashier` | 出纳工作台 | C | OA 嵌入 |
| `/ops/roi/finance/ledger` | 费用总账与核对 | C | `CostLedgerReview` |
| `/ops/roi/governance/responsibility` | 经营责任 | D | 写操作与只读分析分离 |
| `/ops/roi/governance/scope` | 人员与范围 | D | `PersonnelWorkbench` |
| `/ops/roi/governance/delegations` | 新媒体只读授权 | D | `MediaDelegations` |
| `/ops/roi/governance/audit` | 操作日志 | D | 只读大表 |
| `/ops/roi/governance/permissions` | 岗位说明 | D | 静态对照 |
| `/ops/authorized-data` | 授权业务数据 | D | **独立 bootstrap**（native-read） |

**兼容深链（过渡期）**：`?workbench=` 映射到上表路径（与 v1 PRD §4 一致），映射表见 UX v2 §2。

**服务号工作台**：仍走 [`service-account-workspace`](../handoff/roi-20261030/03-页面UIUX规范.md) 既有路由，**不**并入 ROI 四域菜单。

---

## 3. 角色默认入口（Landing）

鉴权仍 SSOT：`GET /ops/roi/bootstrap`（作业/分析/资金/治理子页）+ 原生 scope（`/ops/authorized-data`）。下表为 **产品推荐**，与 v1 UX §1.3 对齐并细化域。

| 角色倾向 | 默认路由 | 次要常去 |
|----------|----------|----------|
| 总管理员 / `manage` | `/ops/roi/analytics`（总览 Tab） | governance/scope · finance/ledger |
| 财务 `finance` | `/ops/roi/finance/desk` | finance/ledger · analytics/author |
| 出纳 `cashier` | `/ops/roi/finance/cashier` | — |
| 账号 `account` | `/ops/roi/operations/account` | governance/responsibility |
| 新媒体 `session` / MEDIA | `/ops/roi/operations/session` | finance/ledger（仅草稿）· **无** 全量 ROI 导出 |
| 运营经理 / `report` | `/ops/roi/analytics` | analytics/operator |
| 组负责人 `GROUP_VIEW` | `/ops/roi/analytics/report` | analytics/author |
| 客服 / 原生只读（无 ROI Tab） | `/ops/authorized-data` | — |
| HOST 主播 | `/ops/roi/operations/session`（若授） | 隐藏 governance/permissions |

---

## 4. 功能清单 ↔ FR 追溯（不新增 FR）

| 域 | 覆盖 FR（v1 PRD） | 备注 |
|----|-------------------|------|
| A | FR-M-Live-002 · 003 · 004（分析部分） | 004 的 responsibility/costs **迁至 D/C** |
| B | FR-M-Live-005 · 006 · 007（expense）· 008 · 009 | — |
| C | FR-M-Live-007（finance/cashier）· 004 费用核对 | — |
| D | FR-M-Live-004（责任）· 010 · 011 · 012 · handoff 授权数据 | D-004 无 v1 FR 编号，以 handoff 03 为准 |

---

## 5. 口径展示规范（各「面」固定文案）

| 页面族 | 主指标名 | 公式/含义 SSOT | 禁止用语 |
|--------|----------|----------------|----------|
| A-002 投入产出报表 | 投入产出比、成本收益率、现金回收倍数 | PRD-M-Live §6.1（DesignNotes §七） | 不得称「作者有效现金口径」 |
| A-003/A-004 作者/运营分析 | 有效现金收入、已确认唯一成本、费用后余额、**现金回收倍数** | handoff 01 §5 · 02 §3 · `GET /analysis` | 不得称「公司净利润」；不得用 M5 分母 |
| B-002 MEDIA 局部视图 | 已分类直播成本（局部） | handoff 01 §7 · quality.costScope | 不展示全成本余额/倍数 |
| M5 `/ops/finance/roi-analysis` | ROI（账号/IP 组） | PRD-M5 §4.2.3 | 见 UX v2 §6 交叉链 |

页眉 **口径徽章**：`口径：{名称} · 版本 {quality.version 或报表版本} · 数据覆盖 {historyStart—End}`（handoff 03 §4）。

---

## 6. Out of Scope（与 v1 / handoff 一致，不重述业务）

1. M5 账号成本台账 CRUD、M5 页内公式替代本模块分析  
2. M10 采集、外部 SSO、独立登录页（Phase Gate）  
3. 单账号/单场收入归因排行、推广计划替代真实场次（handoff 02 §5）  
4. 按退款发生日冲减、部分退款分摊（handoff 02 §3）  
5. 旧 member/pay 全量页未适配能力（handoff 01 P18 · route inventory）  
6. 在生产用试写角色/财务完成验收（handoff 01 §9）

---

## 7. 已知逻辑/交付缺口（IA 设计 **不** 填补）

> 完整度审计摘要；详见父任务结论与 handoff 02 §1、§8、§9。

| 类别 | 说明 | 引用 |
|------|------|------|
| 部署 | 权限补丁 SQL 未执行、xht 未部署新后端 | 02 §8 · README |
| 人员 ACL | 真实 manifest 未配置 | 01 §1 · 02 §8 |
| 生产架构 | SaaS `ops-server` 尚未承载 ROI 域 | 02 §8 |
| 性能 | 全作者查询 ~17–19s，非秒级 BI | 02 §9 |
| UI 证据 | 浏览器/视觉/a11y 未全量验收 | 03 §1、§10 |
| 旧页适配 | 594 旧端点窄范围失败关闭 | 02 §7 · P18 |

v2 IA **仅重组已有能力入口**；上表缺口仍按 handoff 迭代，不在本 PRD 发明新 API。

---

## 8. 与 M5 的产品关系（交叉链）

- 菜单：**直播 → 抖音投产管理**（M-Live） vs **财务管理 → ROI 分析**（M5）  
- 数据：M-Live 场次/OA/作者责任链；M5 `oa_account` 台账与 IP 组聚合  
- 分析域页脚固定链接：「账号/IP 维度 ROI 见 [财务管理 → ROI 分析](/ops/finance/roi-analysis)（M5 口径）」

---

## CHANGELOG

| 日期 | 版本 | 说明 |
|------|------|------|
| 2026-10-31 | v2.0 | 首版：四域 IA、路由族、角色 landing、口径面拆分、FR 追溯；不替代 v1/handoff PRD |

---

*实现切片时：先改路由与壳组件，API/字段以 handoff 02 §6 与 v1 PRD §9 为唯一合同。*
