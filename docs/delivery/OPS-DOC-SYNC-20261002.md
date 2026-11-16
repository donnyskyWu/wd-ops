# OPS 产品文档 ↔ 实现同步报告

> **日期**：2026-10-02  
> **范围**：`football-module-ops` + `football-front/apps/web-ele/src/views/ops` + `#/api/ops`  
> **方法**：对照 Controller/DTO/Vue/SQL 与 PRD/UX/API；未臆造未上线能力  
> **代码 SSOT 路径**：ADR-058 `/admin-api/ops/**` · ADR-056 用户字段 · ADR-078 M4 抖音/快手

---

## 1. 本次修订的文件

| 文件 | 变更摘要 |
|------|----------|
| **初版（同日早些时候）** | |
| `docs/engineering/API-M4-账号管理.md` | v1.2→v1.3：路径 `/ops`；实名人；§5.8 ADR-078；§5.1 list query 注记 |
| `docs/product/PRD-M4-账号管理.md` | v1.3→v1.4：抖音/快手；列表筛选与 Controller 对齐 |
| `docs/product/UX-M4-账号管理.md` | v1.1→v1.2：Football 路由；§7.1 列表筛选 |
| `docs/engineering/API-M2-工作任务管理.md` | v0.9：行级 confirm、merge/execution、`publishAccountId`、`/ip-group/led` |
| `docs/product/PRD-M2-工作任务管理.md` | v0.9：API 表、DB 字段 publish/merge |
| `docs/README.md` | 索引与 M2/M4 状态 |
| **2026-10-02 跟进（本任务）** | |
| `docs/engineering/API-M2-内容生产.md` | v1.6：全文 `/ops/`；未实现端点标注；CHANGELOG |
| `docs/product/UX-M2-内容生产.md` | v1.6：P-M2-001~016 路由 `/ops/production/*` |
| `docs/delivery/OPS-DOC-SYNC-20261002.md` | §3 缺口状态更新 · §4 可还原性评估 |
| **DOC-UX-PAGE-FULL-01** | |
| `docs/product/UX-M6-数据分析.md` | **v1.5**：§4.0–4.9 报表 · §7–8 大屏 |
| `docs/product/UX-M8-配置管理.md` | **v2.2**：§8 九页完整规格 |
| `docs/product/UX-M7-作品监测.md` | **v1.3**：抽屉下钻 |
| `docs/product/UX-M1/M3/M5` | v1.2 / v1.2 / v1.3 薄页补全 |
| `docs/delivery/OPS-UX-PAGE-COVERAGE-20261002.md` | 计分 **62/77** ≥85 |
| **DOC-UX-PAGE-FULL-02** | |
| `docs/product/UX-M6-数据分析.md` | **v1.6**：§4.10 财务 · §5–6 漏斗/查询 |
| `docs/product/UX-M2-内容生产.md` | **v1.9**：§4.1 · §7 · §8.2–8.3 |
| `docs/product/UX-M10-数据采集.md` | **v1.3**：§2–5 `/ops/collect` |
| `docs/product/UX-M4-账号管理.md` | **v1.4**：§8–9 stub |
| `docs/delivery/OPS-UX-PAGE-COVERAGE-20261002.md` | **77/77** ≥85 · §5.4 实现例外 |
| **DOC-PRD-FULL 续批** | |
| `docs/product/PRD-M6-数据分析.md` | **v1.6**：§3.0 权限 · §3.1.1 P-M6-001~016 页级 AC |
| `docs/product/PRD-M8-配置管理.md` | **v2.3**：§2.4.1 九页 AC |
| `docs/product/PRD-M0/M1/M3/M5/M9-*.md` | 页表 + Football 路由 + 关键 AC |
| `docs/product/PRD-M2-内容生产.md` | **v1.6**：SOP/计划页级 AC |
| `docs/delivery/OPS-PRD-COVERAGE-20261002.md` | 矩阵上调 · **62/77** 估 |
| **DOC-PRD-FULL-08（2026-10-03）** | |
| `docs/product/PRD-业务版-v9.3.md` | §12 OPS 索引 · 模块 PRD 版本表 |
| `docs/product/PRD-M4/M2/M1/M6/M9/M7/M8/M10` | 页级/stub/二级面锚点 · M8 `/ops` |
| `docs/engineering/API-M8-配置管理.md` | §0.1 历史 `/oa` 对照 |
| `docs/delivery/OPS-PRD-COVERAGE-20261002.md` | **77/77** PRD 锚点 · FULL-08 ✅ |
| **2026-10-02 Slice 批次** | |
| `docs/product/UX-OPS-设计规范.md` | **v1.0** OPS 壳/组件/路由/空态 |
| `docs/product/UX-OPS-页面原型索引.md` | **v1.2** 71 菜单 · §1.2 **77/77** 覆盖摘要 |
| `docs/product/UX-M0~M10`（除 M2 已同步） | §0 链设计规范 · §1 Football 路由对齐 |
| `docs/product/UX-M7-作品监测.md` | **v1.2** 六页字段/图表/API |
| `docs/engineering/API-M0/M1/M3/M5/M6/M7/M8/M9/M10` + M2 增量 | §0 SSOT · 正文 `/ops/` |
| `docs/engineering/API-M4-账号管理.md` | **v1.4** §6–7 stub + `/ops/internal/*` |
| `docs/engineering/API-M2-内容生产.md` | **v1.7** §3.8–3.9 shelf/scheme/typeset |
| `docs/delivery/SPEC-VS-IMPL-报告-20261002.md` | GAP 级 diff（无 submodule） |

**未改但相关 SSOT**：`docs/adr/ADR-078-M4-抖音快手双状态与登录密码.md` · `docs/delivery/OPS-MENU-ROUTE-INDEX.md` · `docs/delivery/PLAN-M4-douyin-kuaishou-import-v0928.md`

---

## 2. 功能清单（核心模块）

| 模块 | 功能 | PRD | API | UX | 代码入口 |
|------|------|-----|-----|-----|----------|
| M4 | 实名人 CRUD + 分页脱敏 | FR-M4-002 · AC-M4-002-0 | `GET /admin-api/ops/realname/list` | P-M4-003 | `RealnameController` · `RealnameManage.vue` |
| M4 | 平台账号 CRUD/替换 | FR-M4-005 | `PlatformAccountController` `/account/*` | P-M4-008 | `InternalAccountManage.vue` |
| M4 | 抖音/快手 持有人·运营人·双状态·密码 | PRD §4.5.2b · ADR-078 | API-M4 §5.8 · V205/V206 | UX §7.3b | `AccountCreateReq` · `AccountRespVO` |
| M4 | 公众号扩展/续费/粉丝 | FR-M4-005 | `/ops/account/wechat-cert-renewal` · `mp-followers` | UX §7 | 同 PlatformAccount |
| M2 | 工作任务登记/确认/撤回（行级） | FR-M2-010 · PRD-M2 | `/ops/work-task/sheet/*` | P-M2-016 Tab1 | `WorkTaskController` · `work-task/index.vue` |
| M2 | 合并执行 / 取消合并 | PRD v0.9 · V194 | `merge-execution` · `unmerge-execution` | UX §1.1 | `WorkTaskServiceImpl` |
| M2 | 任务执行视图 | PRD v0.9 | `GET /ops/work-task/execution` | Tab execution | `WorkTaskExecutionRowVO` |
| M2 | 任务矩阵/统计 | FR-M2-010 | `/matrix` · `/matrix/summary` | Tab matrix | `WorkTaskMatrixTable`（组件） |
| M2 | 登记行发布账号 | V205 | `publishAccountId` in save | 登记表列 | `WorkTaskAssignmentSaveReq` |
| M2 | 组长 IP 组 | PRD §4.3 | `GET /ops/ip-group/led` | `scope="led"` | `IpGroupController` |
| M2 | 内容列表/审核/按任务加载 | FR-M2-003 | `/ops/content/list` · `/by-task` | P-M2-006/008 | `ProductionContentController` |
| M1 | 账号分析 operator 筛选 | API-M1 §4.1 | `operatorUserId` query | M1 UX | `AccountAnalysisController` |

完整菜单 71 项见 [`OPS-MENU-ROUTE-INDEX.md`](./OPS-MENU-ROUTE-INDEX.md)（M6/M7/M10 等未在本轮逐条改 Spec）。

---

## 3. Delta（Spec ↔ 实现）

### 3.1 实现有 / Spec 无（或 Spec 过时）— 已写入本次修订

- ADR-078 字段、`holderUserId` 与 Excel 持有人语义（原 PRD 未单列）
- 工作任务：`merge-execution`、`unmerge-execution`、`GET /execution`、confirm/withdraw 的 `assignmentIds`
- `publish_account_id`（V205）登记行
- API 规范前缀 `/admin-api/ops/**`（原 API-M4/M2 大量 `/oa/`）
- 实名人 `idCardMasked`/`phoneMasked` + `pageNo`/`pageSize`
- 平台账号 list 使用 `accountName` 筛选（非旧稿 `accountType`/`ipGroupId` 组合）

### 3.2 实现有 / Spec 仍缺或未全文替换

| 项 | 状态 | 说明 |
|----|------|------|
| `API-M2-内容生产.md` 正文路径 | ✅ 2026-10-02 跟进 | v1.6 已 `/ops/`；`confirm` / `publish-*` / `ai-prompt-options` / `knowledge/search` 保留为 **Spec 历史 / 未实现** 节 |
| `UX-M2-内容生产.md` 页面表 | ✅ 2026-10-02 跟进 | P-M2-001~016 已 `/ops/production/*` |
| 平台账号 list `ipGroupId` 筛选 | ✅ 2026-10-02 跟进 | PRD/API/UX 标注 Spec 历史；list query 以 `accountName` 等为准 |
| M4 个人账号 / 三方关联 | ✅ 2026-10-02 Slice | `API-M4` v1.4 §6–7 **`/ops/internal/*` + ADR-060 stub**；UX P-M4-010/011 Football 路由 |
| 工作任务 matrix `authorIds` | ⏳ 未改 | 旧 PRD 有；**Controller 无** |
| Penpot/Figma | ✅ 策略落地 | 无 Penpot 文件；**Spec 级线框** = [`UX-OPS-设计规范.md`](../product/UX-OPS-设计规范.md) + [`UX-OPS-页面原型索引.md`](../product/UX-OPS-页面原型索引.md) + `delivery-screenshots/` |
| API-M2 增量端点文档 | ✅ 2026-10-02 Slice | API-M2 **v1.7** §3.8–3.9；详规仍见 `API-M2-AI排版增量.md` |
| ENG-SPEC-DIFF Controller↔API 路径 | ✅ 2026-10-02 跟进 | 见 [`SPEC-VS-IMPL-报告-20261002.md`](./SPEC-VS-IMPL-报告-20261002.md) §3（**226/61/191**） |

### 3.3 Spec 有 / 实现无或待核实

| 项 | 说明 |
|----|------|
| `GET /work-task/led-ip-groups` | Spec 草案路径；**实现**为 `/ops/ip-group/led` |
| 0928 导入粉丝/成本字段 | ADR-078 Out of Scope；脚本未写 DB |
| M6 漏斗 export body/query | 见 [`SPEC-VS-IMPL-报告-20260609.md`](./SPEC-VS-IMPL-报告-20260609.md) P0-5（未在本轮复测） |

---

## 4. 可还原性评估（2026-10-02 诚实审计）

> **结论（总）**：**部分** — **不能**仅凭当前 Spec 无代码地完整还原 **全部 66 个 OPS 菜单页** 的前后端；**M2 核心 + M4 账号主链路** 接近「可 Spec 驱动重写」，其余模块多为 **⚠️ 有文档但路由/API/页面粒度未对齐现网** 或 **❌ UX 过薄**。
>
> **审计边界**：OPS Java/Vue 在 **`wd/football-backend-saas`**、**`wd/football-front`**（嵌套独立 Git，非兄弟目录）；2026-10-02 **ENG-SPEC-DIFF** 已扫 **67** Controller。路由 SSOT 仍用 [`OPS-MENU-ROUTE-INDEX.md`](./OPS-MENU-ROUTE-INDEX.md)；字段级 P0 仍见 [`SPEC-VS-IMPL-报告-20260609.md`](./SPEC-VS-IMPL-报告-20260609.md)（**未在本轮复验 IT**）。

### 4.1 直接回答

| 维度 | 是否足够「可还原开发」 | 说明 |
|------|------------------------|------|
| **全部 OPS UI/UX** | **否** | 13 份 UX md 存在，但 **仅 M1/M2/M4** 具备控件级/弹窗级规格；M7 等仅通用布局；**无 Penpot/Figma** 专用原型 |
| **全部 OPS 后端 API** | **否** | 18 份 API-M* 存在；**M2/M4 主路径已 `/admin-api/ops/**`**，其余模块正文仍以 **`/admin-api/oa/**` 为主**（与 ADR-058 终态不一致） |
| **不读 Vue/Java 重写 FE+BE** | **否（整体）** | 路由：UX 中显式 `/ops/...` 仅 **~28** 条，与菜单 **56** 条 Football 路由 **大量不一致**（多数 UX 仍写 standalone 扁平路径，如 `/account-analysis`、`/collect/task`） |
| **M2+M4 主链路** | **部分可以** | 2026-10-02 同步后，工作任务/平台账号/实名人/内容列表等与 Spec 对齐度最高；仍缺 AI 排版/上下架等 **增量端点正文**、M4 §6–7 **/oa/** 遗留 |

### 4.2 模块分级（PRD · UX · API · 可还原性）

| 模块 | 菜单页约数 | PRD | UX 深度 | API `/ops` 对齐 | 综合 |
|------|-----------|-----|---------|-----------------|------|
| **M0 首页** | 1 | 有 | 布局级 | API-M0 全 `/oa/` | ⚠️ 部分 |
| **M1 运营管理** | 6 | ✅ 试点 | ✅ 控件级（**路由过时**：UX 写 `/ops/ip-group` 等，菜单为 `/ops/operations/*`） | ❌ API-M1 **48× `/oa/`、0× `/ops/`** | ⚠️ 部分 |
| **M2 内容生产** | 11 | ✅ + 工作任务 v0.9 | ✅ P-M2-001~016 + 字段/选择器 | ✅ API-M2 正文 **58× `/ops/`**；增量见 AI排版/Shenyu **仍 `/oa/`** | ⚠️ **最接近 ✅**（非 100%） |
| **M3 绩效核算** | 5 | 有 | 表格/弹窗级 | API-M3 全 `/oa/` | ⚠️ 部分 |
| **M4 账号管理** | 6 | ✅ v1.4 | ✅ §7 平台账号细 | ⚠️ §1–5 **`/ops/`**；§6–7 个人账号/三方 **`/oa/internal/*` 未对照** | ⚠️ 部分 |
| **M5 财务管理** | 3 | 有 | 中等 | API-M5 全 `/oa/` | ⚠️ 部分 |
| **M6 数据分析** | 9 | 有 | 中等（15 页 ID；路由 `/analysis/*` vs 菜单 `/ops/analysis/*`） | API-M6 **38× `/oa/`** | ⚠️ 部分 |
| **M7 作品监测** | 7 | 有 | ❌ **薄**（通用筛选+抽屉，**路由与菜单不一致**，无逐页字段表） | API-M7 全 `/oa/` | ❌ 缺失/ stale |
| **M8 配置管理** | 9 | 有 | Tab/表格级（**扁平 `/config-*` vs `/ops/config/*`**） | API-M8 全 `/oa/` | ⚠️ 部分 |
| **M9 系统(OA)** | 2 菜单 | 有 | 偏 Football 系统（`/system/*`） | API-M9 `/oa/` | ⚠️ **OPS 壳外** |
| **M10 数据采集** | 5 | 有 | 列表级 | API-M10 以 `/oa/` 为主 | ⚠️ 部分（质量等曾 stub） |

**L4/L5 交付包**：仅 **M1** 在 `docs/README.md` 标为 8 文档齐全；M2/M4 有 CHECKLIST/SLICES 但 **CHECKLIST 多项未勾选** — Spec 存在 ≠ 验收 closure。

### 4.3 UI/UX 能否不看 Vue 重建？

| 标准 | 判定 |
|------|------|
| 页面级路由与菜单一致 | **否**（除 M2/M4 2026-10-02 修订段）；须以 **OPS-MENU-ROUTE-INDEX** 为准反查 UX |
| 列表/表单字段 + 选择器组件 | **M1/M2/M4： largely 是**；**M7/M0/M10：不够** |
| 交互（Tab、行级 confirm、合并执行、审核流） | **M2 工作任务、M4 抖音/快手：是**；SOP 审核等仍有 **实现 mock / Spec 分叉** 记录 |
| 视觉稿 | **否** — 仅 md + [`UI设计与开发规范.md`](../开发规范/UI设计与开发规范.md) |

### 4.4 后端 API 能否不看 Controller 重建？

| 标准 | 判定 |
|------|------|
| 路径前缀 SSOT | **仅 M2（+ M4 主干）**；其余模块文档与 Gateway **`/ops/**` 迁移不同步 |
| 请求/响应字段 | M1/M2/M4 较完整；**SPEC-VS-IMPL P0**（知识库 404、漏斗 export body、OpsUserVO 命名）**未声明在本轮已修复** |
| 未文档化现网端点 | **有** — `shelf-on/off`、`football-scheme`、`ai-semantic/typeset` 等（见 §3.2） |

### 4.5 距「可还原开发」仍缺什么（Concrete）

1. **路由 SSOT 批量修正**：M1/M3/M5–M10/M7/M8 UX §1 全部改为 **OPS-MENU-ROUTE-INDEX「Football 完整路由」**（或每页增加「菜单 SSOT」列）。  
2. **API 前缀迁移篇**：M1/M3/M5/M6/M7/M8/M10/M0 + M2 增量（AI排版、计划、知识库独立 md）**`/oa/` → `/ops/`** 并与 Controller  diff（需检出 `football-module-ops`）。  
3. **M4 API §6–7**：个人账号 / 企微 / 三方关联 — 路径、是否 stub、与 `wechat-analysis` 分流 **写清或标 Out of Scope**。  
4. **M7 UX 加厚**：6 个分析页 **列定义、图表类型、下钻 API**（对齐 API-M7）。  
5. **M2 API 补篇**：上下架、Football 方案同步、AI 语义排版 — 从 CHANGELOG/ADR 迁入 API-M2 正文。  
6. **Spec↔实现复扫**：对 54 Controller 跑一轮 automated diff（替代 2026-06 SPEC-VS-IMPL）。  
7. **（可选）Penpot URL** 或接受「md wireflow only」并写入 PRD Out of Scope。

### 4.6 建议工作包（Slice 级）

| Slice | 目标 | 产出 |
|-------|------|------|
| **DOC-ROUTE-SYNC-01** | UX-M1/M3/M5–M8/M10/M0/M7 §1 路由与 OPS-MENU 对齐 | 13 个 UX 文件 §1 + CHANGELOG |
| **DOC-API-OPS-PREFIX-01** | API-M1 + API-M6 全文 `/ops/`（最高流量） | 2 个 API md + OPS-DOC-SYNC delta |
| **DOC-API-OPS-PREFIX-02** | M3/M5/M7/M8/M10/M0 + M2 增量 md | 批量前缀 + 未实现标注 |
| **DOC-M4-INTERNAL-01** | M4 §6–7 与实现对照 | API-M4 v1.4 + UX P-M4-010/011 |
| **DOC-M7-UX-DEEP-01** | M7 六页字段/交互 | UX-M7 v1.2 |
| **DOC-M2-ENDPOINT-01** | shelf / scheme / typeset 正文 | API-M2 v1.7 + 链到 AI排版增量 |
| **ENG-SPEC-DIFF-01** | ✅ 路径级 diff（2026-10-02） | [`SPEC-VS-IMPL-报告-20261002.md`](./SPEC-VS-IMPL-报告-20261002.md) §3；DTO 级待续 |

---

## 7. Slice Tracker（2026-10-02 批次）

| Slice | 状态 | 产出 / 备注 |
|-------|------|-------------|
| **Foundation** UX-OPS 设计规范 + 原型索引 | ✅ | `UX-OPS-设计规范.md` v1.0 · `UX-OPS-页面原型索引.md` v1.0 · 全 UX-M* §0 交叉引用 |
| **DOC-ROUTE-SYNC-01** | ✅ | M0/M1/M3/M5/M6/M7/M8/M10 §1 Football 路由；M2/M4 此前已对齐；M9 保持 Football `/system/*`（OPS 壳外） |
| **DOC-API-OPS-PREFIX-01** | ✅ | API-M1 + API-M6 §0 + 正文 `/ops/` |
| **DOC-API-OPS-PREFIX-02** | ✅ | M0/M3/M5/M7/M8/M9/M10/M11 + M2 增量 md；M4 §1–5 此前已 `/ops/` |
| **DOC-M4-INTERNAL-01** | ✅ | API-M4 v1.4 · UX P-M4-010/011 |
| **DOC-M7-UX-DEEP-01** | ✅ | UX-M7 v1.2 |
| **DOC-M2-ENDPOINT-01** | ✅ | API-M2 v1.7 §3.8–3.9 |
| **ENG-SPEC-DIFF-01** | ✅ 路径级 | [`SPEC-VS-IMPL-报告-20261002.md`](./SPEC-VS-IMPL-报告-20261002.md) §3：**67** Controller · matched **226** / doc-only **61** / code-only **191**（未做 DTO/方法级 diff） |
| **DOC-UX-PAGE-FULL-01** | ✅ | [`OPS-UX-PAGE-COVERAGE-20261002.md`](./OPS-UX-PAGE-COVERAGE-20261002.md)：**62/77** ≥85；`UX-M6` v1.5 · `UX-M8` v2.2 · `UX-M7` v1.3 · `UX-M1/M3/M5` |
| **DOC-UX-PAGE-FULL-02** | ✅ | 同上覆盖审计 **77/77** ≥85（Spec Checklist）；`UX-M6` v1.6 · `UX-M2` v1.9 · `UX-M10` v1.3 · `UX-M4` v1.4 · Vue 抽检 `football-front/.../ops`；**实现例外**（M4 stub · M10 质量弹窗 · M2 SOP 时间轴）见覆盖 §5.4 |
| **DOC-PRD-FULL-01** | ✅ | [`OPS-PRD-COVERAGE-20261002.md`](./OPS-PRD-COVERAGE-20261002.md)：**~62/77** 页级可测 AC（~81%）；含首批 M7/M10/M2 v1.5 + 续批 **M6 v1.6 · M8 v2.3 · M0/M1/M3/M5/M9 · M2 v1.6** |
| **DOC-PRD-FULL-02** | ✅ | `PRD-M2-内容生产` **v1.6** §3.3.1：P-M2-001/002 SOP 列表·DAG 编辑 · P-M2-011 计划管理页级 AC |
| **DOC-PRD-FULL-08** | ✅ | `PRD-业务版-v9.3.md` §12 · [`OPS-PRD-COVERAGE`](./OPS-PRD-COVERAGE-20261002.md) **77/77** PRD 锚点 · M4/M2/M1/M6/M9 二级面/stub · M8 §2.3 `/ops` |

### 7.1 代码仓位置（2026-10-02 跟进）

| 仓 | 文档常写路径 | 本机实测 |
|----|--------------|----------|
| `football-backend-saas` | `d:\self\sy\运营数据平台\202606\football-backend-saas`（兄弟目录） | ❌ 不存在 |
| | `wd` 子模块 | ❌ 无 `.gitmodules` |
| | **`wd/football-backend-saas/`** | ✅ 独立 `.git` · `football-module-ops/` 含 **67** `*Controller.java` |
| `football-front` | 兄弟目录 | ❌ 不存在 |
| | **`wd/football-front/`** | ✅ 独立 `.git` · `apps/web-ele/src/views/ops/` **104+** Vue |

**下一会话建议**：DTO/VO 字段级 diff · 补 Penpot URL · 复验 SPEC-VS-IMPL P0 · 监测页截图补拍 · `codegraph sync`（backend 仓）。

---

## 5. 如何 Review

1. **M4**：打开 `#/ops/internal/internal-account` 抖音 Tab，对照 UX-M4 §7.3b 与 API-M4 §5.8；实名人列表翻页对照 AC-M4-002-0。  
2. **M2 工作任务**： `#/ops/production/work-task` 三 Tab；Network 过滤 `work-task`、`ip-group/led`。  
3. **API 契约**：后端 `WorkTaskController.java`、`PlatformAccountController.java` 与上述 md 同 diff。  
4. **Git**：本次 **未 commit**；`git diff docs/` 查看全文。

---

## 6. 建议下一步

1. **M4 §6–7**：个人账号 / 三方关联路径与实现对照（仍含 `/oa/internal/…`）。  
2. **M4 list 筛选（可选 FR）**：若产品要恢复 `ipGroupId` / `accountType` 服务端筛选，开 FR + `PlatformAccountController` + IT。  
3. **API-M2 补篇**：`shelf-on/off`、`football-scheme`、排版/AI 语义端点写入 Spec（非仅 CHANGELOG）。  
4. **Penpot**：若设计有独立文件，在本 md 或 `docs/product/README` 登记 URL；否则维持 md wireflow。  
5. **codegraph sync**：改 Java/Vue 后建议 `codegraph sync` 刷新索引。

---

## CHANGELOG

| 日期 | 说明 |
|------|------|
| 2026-10-03 | §7 **DOC-PRD-FULL-08 ✅** · OPS-PRD-COVERAGE **77/77** · `PRD-业务版-v9.3` |
| 2026-10-02 | FULL-02 闭合：覆盖执行摘要 · 原型索引 v1.2 §1.2 |
| 2026-10-02 | §7 **DOC-PRD-FULL-01 ✅ · FULL-02 ✅**：续批 M6/M8/薄模块/M9 · M2 SOP/计划 · OPS-PRD-COVERAGE **62/77** |
| 2026-10-02 | §7 **DOC-PRD-FULL-01 部分**：PRD-M7/M10/M2 对齐 UX v1.3/v1.9 · OPS-PRD-COVERAGE 矩阵更新 |
| 2026-10-02 | §7 DOC-UX-PAGE-FULL-02 · **77/77** UX Checklist · OPS-UX-PAGE-COVERAGE §5.4 |
| 2026-10-02 | §7 DOC-UX-PAGE-FULL-01 覆盖审计 · OPS-UX-PAGE-COVERAGE-20261002 |
| 2026-10-02 | §7.1 代码仓位置 · ENG-SPEC-DIFF-01 路径 diff 闭环 |
| 2026-10-02 | §7 Slice Tracker · UX-OPS 双文档 · 路由/API/M7/M4/M2 批次同步 |
| 2026-10-02 | §4 可还原性评估（全模块诚实审计；结论：**部分**） |
| 2026-10-02 | 跟进：API-M2 `/ops/` 全文；UX-M2 路由；M4 list `ipGroupId` Spec 标注 |
| 2026-10-02 | 初版：M2 工作任务 + M4 账号 ADR-078 对齐 |
