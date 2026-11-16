# OPS 内容编辑 — AI 排版与模板排版开发指南

> **版本**：v1.0 | 2026-10-09  
> **读者**：接手 M2 内容编辑、版式工作台、AI/一键排版的 FE/BE/QA  
> **性质**：工程 SSOT 汇总（Spec + 配置键名 + 代码索引）；**不含**真实密钥  
> **代码 SSOT（monorepo 布局）**：`wd/football-backend-saas/football-module-ops/` · `wd/football-front/apps/web-ele/` · 本仓库 `wd/docs/**`

---

## 0. 本仓库可见性与阻塞项

| 资源 | 本仓库 `wd` | 说明 |
|------|-------------|------|
| Spec（PRD / UX / API / ADR / SLICES） | ✅ `docs/**` | 实现以 Spec 为准；未写明字段 **禁止推断** |
| 运行配置片段 | ✅ `BOOT-INF/classes/application*.yaml` | JAR 解压公共项；文档 **只写属性键名**，值用 env 注入 |
| `football-module-ops` / `football-front` 源码 | ✅ `wd/football-backend-saas/` · `wd/football-front/` | 入口见 **附录 A**（2026-10-09 与仓库对齐） |
| football-layout taxonomy | ✅ `docs/football-layout/`（若存在） | AUTO / FOOTBALL_AI 分段 SSOT |

### 0.1 Spec / 验收阻塞（接手必读）

| # | 项 | 状态 | 引用 |
|---|-----|------|------|
| B1 | Playwright `content-ai-semantic-typeset.spec.ts` 缺失，AI 语义 E2E 全链路未归档 | 🔴 **阻塞** | [GATE-S21a](../delivery/gates/GATE-S21a-报告-20260917.md) §2.2 P0-32 |
| B2 | FOOTBALL_AI P0-40~50 写入 TESTCASES 但未全量执行 | 🟡 待验 | 同上 |
| B3 | `GET /content/ai-prompt-options` Spec 有、Controller **无** | 🟡 Spec 历史 | [API-M2-内容生产](./API-M2-内容生产.md) §3.2.5 |
| B4 | `content-ai-semantic-typeset` Gate Sign-off / Checklist §1~10 未 100% | 🔴 阻塞 | GATE-S21a |

---

## 1. 术语与能力边界

### 1.1 四条排版路径（职责分离）

| 产品入口 | 技术路径 | LLM | 写库方式 | Spec |
|----------|----------|-----|----------|------|
| **选择版式模板** | `POST .../apply-layout-template` | ❌ | 服务端写 `layout_*`、`body_format=LAYOUT` | ADR-020 · API-M2 §3.2.6 |
| **版式工作台 · 规则排版（Legacy）** | `POST .../typeset` · `mode=TEMPLATE` / 规则链 `AUTO` | ❌ | 前端写回编辑器 / merge 预览 | ADR-027 |
| **一键排版** | `POST .../typeset` · `mode=FOOTBALL_AI` | ❌ | 前端 `layoutSync` 写回 | ADR-027 §4.3 · API-M2-AI排版 §9 |
| **AI 排版** | `POST .../typeset/ai-semantic/preview|apply` | ✅ M8 `AI_TYPESET_SEMANTIC` | **apply** 写 content 行 | ADR-028 · API-M2-AI排版 §2 |

**铁律（ADR-028 / ADR-020）**

- 排版 **不得** 增删改正文语义字符；失败 **2037**（Fidelity Gate）。
- **jingcai.article** 仅文案生成/润色；**不**承担语义分段；**不**与排版互相 fallback。
- AI 排版与一键排版 **不** 互相 fallback（UX Q2）。

### 1.2 与 AI 内容抽屉的关系

```
AiContentDrawer 采纳正文 → body 有字
  → 用户可选「一键排版」或「AI 排版」
  → 再保存 / 提交审核
```

详见 [UX-M2-AI排版增量](../product/UX-M2-AI排版增量.md) §4.3。

---

## 2. 产品逻辑摘要

| FR | 说明 | SSOT |
|----|------|------|
| FR-M2-005 | 公推模板库 CRUD、导入、选择器 | [PRD-M2-内容生产](../product/PRD-M2-内容生产.md) · [API-M2 §6](./API-M2-内容生产.md) |
| FR-M2-012-1~6 | AI 语义排版 TEMPLATE_GUIDED / AUTO、保真、预览应用 | [PRD-M2-AI排版增量](../product/PRD-M2-AI排版增量.md) |
| FR-M2-012-7 | 一键排版四套 football-layout 预设 | 同上 · ADR-027 §4.3 |

**内容实体（排版相关列）**

| 字段 | 说明 |
|------|------|
| `body` | 语义正文 SSOT（纯文本）；AI apply **不改原串**（ADR-028） |
| `free_body` / 付费区 | 双栏时免费/付费分段 merge 结果分别写回 |
| `body_format` | `PLAIN` \| `LAYOUT`（`dict_content_body_format`） |
| `layout_json` / `layout_html` | 套用/排版 **输出** |
| `layout_template_id` | 关联 `oa_wechat_layout_template.id` |

**模板实体** `oa_wechat_layout_template`：`layout_schema`（v2 SSOT）、`preview_html`、`document_type`、`status`（ADR-019 / ADR-020）。

**规则实体** `oa_typesetting_rule`：Legacy 规则链；`rule_code` 含 `TEMPLATE_LINK_*` seed（V91~V93）。

---

## 3. UX 流程（内容编辑页）

**页面 SSOT**：[UX-M2-内容生产](../product/UX-M2-内容生产.md) §5.2 · [UX-M2-AI排版增量](../product/UX-M2-AI排版增量.md)  
**路由**：列表 `/ops/production/content`；编辑为弹窗 `ContentEditDialog` → `ContentEditPanel`（非独立菜单路由）。

**显示条件**：`content_type=ARTICLE`、非只读、具备 `oa:content:typeset`；正文（或 `layout_html` 提取纯文本）与 `free_body` 皆空时禁用排版按钮。

### 3.1 用户流 — AI 排版（LLM）

```mermaid
flowchart TD
  A[ContentEditPanel 工具栏] --> B{正文非空?}
  B -->|否| Z[按钮 disabled]
  B -->|是| C[打开 AiTypesettingDialog]
  C --> D[默认 Segmented: AI 排版]
  D --> E[POST ai-semantic/preview mode=AUTO]
  E --> F{code=0?}
  F -->|2037/2039/2042| G[Alert 见 UX U7~U9]
  F -->|0| H[对比 Tab: 排版前/后]
  H --> I{已有 LAYOUT?}
  I -->|是| J[confirm 覆盖版式]
  I -->|否| K[应用排版]
  J --> K
  K --> L[POST ai-semantic/apply]
  L --> M[刷新 layout_html / free_body body_format]
```

### 3.2 用户流 — 一键排版（FOOTBALL_AI）

```mermaid
flowchart TD
  A[WechatQuickTypesetDialog] --> B[选四套预设卡片]
  B --> C[POST /content/typeset mode=FOOTBALL_AI]
  C --> D[iframe 预览]
  D --> E[使用此排版]
  E --> F[layoutSync 写回编辑器]
  F --> G[body 纯文本不变]
```

| UI 预设 | `footballTemplate` | 备注 |
|---------|-------------------|------|
| 竞彩营销版 | `marketing` | V204 PRESET |
| 简洁通读版 | `clean-read` | V204 |
| 赛事分析版 | *(不传)* | 后端 AUTO：decision-scan / analysis-report |
| 付费引流版 | `marketing` + `paramOverrides.paidBoundary=true` | 仅免费区 |

### 3.3 用户流 — 公推模板（非 AI）

```mermaid
flowchart TD
  A[LayoutTemplateSelectDialog] --> B[按 documentType 过滤]
  B --> C[预览 layout_html]
  C --> D[应用]
  D --> E[POST apply-layout-template]
  E --> F[2012 若已有 LAYOUT 且 overwrite=false]
```

### 3.4 版式工作台（侧栏）

| 组件 | 职责 |
|------|------|
| `LayoutResourceSidebar` | 样式 Tab + 模板 Tab（**v1.2 起无「一键排版」Tab**） |
| `LayoutEditor` / `LayoutViewer` | 结构编辑 / 只读渲染 |
| `layoutSync.ts` | 富文本 ↔ `layout_json` / `layout_html` 双向同步（ADR-021） |

---

## 4. HTTP API（Gateway 前缀 `/admin-api/ops`）

详规：[API-M2-AI排版增量](./API-M2-AI排版增量.md) · 摘要 [API-M2 §3.8~3.9](./API-M2-内容生产.md)

| 方法 | 路径 | 用途 |
|------|------|------|
| POST | `/content/{id}/typeset/ai-semantic/preview` | AI 语义预览（不写库） |
| POST | `/content/{id}/typeset/ai-semantic/apply` | AI 语义写库 |
| POST | `/content/typeset` | 编辑态一键排版（可无 id） |
| POST | `/content/{id}/typeset` | 带 id 的一键排版 |
| POST | `/content/{id}/apply-layout-template` | 模板 merge（无语义） |
| POST | `/content/{id}/apply-layout-template/preview` | 模板预览（保留） |
| GET/POST | `/layout-template/*` | 模板库 CRUD / select-list |
| GET | `/typesetting-rule/*` | Legacy 规则列表（规则排版 Tab） |

**过渡**：部分环境仍代理 `/admin-api/oa/**`；新实现以 **`/ops/**`** 为准（ADR-058）。

### 4.1 AI 语义 — 请求/响应要点

- Preview/Apply 共享管线：`AiSemanticSegmentService` → `TypesetFidelityGate` → `SegmentSlotMapper` → `LayoutMergeService`。
- `mode`：`TEMPLATE_GUIDED`（需 `templateId`）| `AUTO`（football-layout 二选一 decider）。
- Apply 额外字段：`overwrite`（默认 false；已有 LAYOUT → **2031**）。
- 正文解析顺序：请求 `body` → 合并 `free_body`+付费正文 → 库字段；全空 **2036**。

### 4.2 FOOTBALL_AI — 请求/响应要点

- 请求：`mode=FOOTBALL_AI`，`html` 与 `body` **至少一方非空**；客户端已提取纯文本时 **body-first**。
- 响应：`html`、`layoutJson`、`selectedFootballTemplate`、`templateDecision`（AUTO 时）、保真字段。
- 管线：**无 LLM** — `SemanticSegmentHeuristicUpgrader` → `FootballLayoutPipeline` → merge。

### 4.3 错误码（排版域）

| 码 | 含义 |
|----|------|
| 2036 | 正文为空 |
| 2031 | 需确认覆盖已有版式 |
| 2037 | 保真失败 |
| 2039 | AI 分段失败（LLM/JSON/枚举） |
| 2041 | 槽位映射失败（strict 模式；MVP 默认降级） |
| 2042 | AUTO 内置 seed 不可用 |
| 1501 | 模板无效 |
| 1503 | 非法 segmentType |
| 1504 | 跨租户 |
| 2012 / 2013 | 模板套用覆盖/正文空（ADR-020） |

---

## 5. 后端组件索引

> 包根：`football.module.ops`。Controller 挂载在 `ProductionContentController`（content 路径下 typeset）+ `LayoutTemplateController` + `TypesettingRuleController`。

| 组件 | 职责 |
|------|------|
| `ProductionContentServiceImpl` | `previewAiSemanticTypeset` / `applyAiSemanticTypeset` 编排写库 |
| `AiSemanticSegmentService` | M8 模型 + `AI_TYPESET_SEMANTIC` 提示词 → `SemanticSegment[]` |
| `TypesetFidelityGate` / `LayoutMergeFidelityGate` | 排版前后纯文本一致 |
| `TypesettingService` | `POST /content/typeset`；`mode=FOOTBALL_AI` 委托 `RuleFootballLayoutService` |
| `RuleFootballLayoutService` | FOOTBALL_AI 规则链入口 |
| `FootballLayoutPipeline` | AUTO / FOOTBALL_AI：parser → decider → seed schema |
| `FootballLayoutSemanticRenderer` | football-layout schema → HTML |
| `FootballTemplateDecider` | decision-scan vs analysis-report 确定性评分 |
| `SemanticSegmentHeuristicUpgrader` | 一键排版前启发式分段升级 |
| `SegmentSlotMapper` | 段 → slotRef；默认降级（`mappingDegraded`） |
| `LayoutMergeService` | schema + segments → `layout_json` / `layout_html` |
| `AiTypesetBodySupport` | 正文三源解析（IT 覆盖） |
| `WechatLayoutTemplateServiceImpl` | 模板读取 / apply-layout-template / PRESET seed（V198/V204） |
| `AiLlmInvokeSupport` | OpenAI-compatible Chat（排版与 M8 直连共用栈，**非** jingcai） |

**M8 提示词场景**

| scene / code | 消费者 |
|--------------|--------|
| `AI_TYPESET_SEMANTIC` | AI 排版 LLM 分段 |

**M8 模型**：租户 `oa_ai_model_config` 须 `ENABLED` + `CONNECTED`；API Key 仅存 `api_key_encrypted`。

---

## 6. 前端组件与 API 封装

| 类型 | 路径（相对 `football-front/apps/web-ele/`） |
|------|---------------------------------------------|
| 列表页 | `src/views/ops/production/content/index.vue` |
| 编辑主面板 | `src/views/ops/production/content/ContentEditPanel.vue` |
| 编辑弹窗 | `src/views/ops/production/content/ContentEditDialog.vue` |
| AI 排版弹窗 | `src/components/ops/layout/AiTypesettingDialog.vue` |
| 一键排版 | `src/components/ops/layout/WechatQuickTypesetDialog.vue` |
| 格式优化（Legacy） | `src/components/ops/layout/FormatOptimizeDialog.vue` |
| 模板选择 | `src/components/ops/layout/LayoutTemplateSelectDialog.vue` |
| 侧栏工作台 | `src/components/ops/layout/LayoutResourceSidebar.vue` |
| 版式编辑/预览 | `src/components/ops/layout/LayoutEditor.vue` · `LayoutViewer.vue` |
| Legacy 规则 UI | `src/components/ops/layout/TypesettingPanel.vue` |
| 模板库 CRUD 页 | `src/views/ops/production/layout-template/{index,edit,import,preview}.vue` |
| API | `src/api/ops/typesetting.ts` · `aiSemanticTypesetting.ts` · `layoutTemplate.ts` |
| 同步 / 一键排版工具 | `src/utils/ops/layoutSync.ts` · `wechatQuickTypeset.ts` |
| 路由 SSOT | `tests/ux-routes.ts` · [OPS-MENU-ROUTE-INDEX](../delivery/OPS-MENU-ROUTE-INDEX.md) |
| 菜单权限 seed | `ops:content:typeset`（按钮级）· 模板库 `ops:layout-template:list` |

**Vitest**：`src/api/ops/aiSemanticTypesetting.test.ts`（工具栏可见性等，Gate 证据 7/7）。

---

## 7. 「状态」与预览/保存语义

本特性 **无** 独立业务状态机文件；与 [STATE-M2](../engineering/) 内容状态（`DRAFT` / 审核链）正交。

| 维度 | 行为 |
|------|------|
| 内容生命周期 | 排版仅改 `body_format` / `layout_*`；**不**自动改 `status` |
| AI apply | 写 `layout_json/html`、`layout_template_id`、`body_format=LAYOUT`；**不**改 `body` 原串 |
| 一键排版 apply | 前端写回编辑器；用户 **保存** 才持久化 PUT `/content/update` |
| 预览 | preview / typeset **均不写库**（AI apply 除外） |
| ADR-021 保存 | 用户手工编辑保存时仍可能 `body = extractPlainText(layout_html)`；AI apply 为受控例外 |

---

## 8. 权限与数据范围

| 项 | 值 |
|----|-----|
| 权限码 | `oa:content:typeset`（`@PreAuthorize`） |
| 内容类型 | 仅 `ARTICLE`；否则 **1500** |
| 数据范围 | `ContentDataScopeSupport`（创建者 / IP 组） |
| 租户 | 内容 + 模板同 `tenant_id` |

菜单 SQL 参考：`docs/deploy/ops-greenfield-production/sql/02-shenyu-system-menus.sql`（内容排版按钮权限 6290）。

---

## 9. ADR 交叉引用

| ADR | 主题 |
|-----|------|
| [ADR-020](../adr/ADR-020-M2-公推模板版式套用语义.md) | 模板 merge 保真 |
| [ADR-021](../adr/ADR-021-M2-富文本与版式双向同步.md) | layoutSync · 全屏 |
| [ADR-027](../adr/ADR-027-M2-版式资源工作台.md) | 工作台 · FOOTBALL_AI 预设 |
| [ADR-028](../adr/ADR-028-M2-AI排版语义分段.md) | AI 排版决策 |
| [ADR-053](../adr/ADR-053-M2-AI内容对话生成.md) | 与 jingcai 边界 §2.0 |
| [ADR-058](../adr/ADR-058-OPS后端单仓与football-module-ops命名.md) | `/ops` 前缀 |

---

## 10. 配置（键名 only）

| 配置 | 说明 |
|------|------|
| M8 `oa_ai_model_config` | AI 排版 LLM endpoint / model / 加密 key |
| M8 `oa_ai_prompt_config` · scene=`AI_TYPESET_SEMANTIC` | 分段 system prompt |
| Flyway V198 / V204 | 内置 PRESET 模板 seed |
| `sys_param` | **无**排版专用开关；Legacy 规则走 `oa_typesetting_rule` |

生产 env 与 jingcai **无关**；排版 LLM 401 → Admin 补 M8 模型连通。

---

## 11. 迁移 / 实现 Checklist

### 11.1 环境

- [ ] Gateway 路由 `/admin-api/ops/**` → `ops-server:48094`
- [ ] M8 至少一条 LLM `CONNECTED`（AI 排版）；无 LLM 时可仅用 FOOTBALL_AI 验收
- [ ] Flyway V91+（规则表）、V198/V204（PRESET）已应用

### 11.2 后端

- [ ] `ProductionContentController` 暴露 §4 端点；权限 `oa:content:typeset`
- [ ] AUTO decider 单测 + `AiSemanticTypesetIT` 绿
- [ ] 非 tenant=1 租户缺少 PRESET 时 2042 行为符合 API §3.3

### 11.3 前端

- [ ] `ContentEditPanel` 双按钮：一键排版 / AI 排版
- [ ] AI 弹窗 AUTO-only UI（TEMPLATE_GUIDED 仅 API/回归）
- [ ] `layoutSync` 写回后保存链路；双栏 free/paid 分别 typeset

### 11.4 测试 / Gate

- [ ] [TESTCASES-M2-AI排版增量](../delivery/TESTCASES-M2-AI排版增量.md) P0 100%
- [ ] [CHECKLIST-M2-AI排版增量](../delivery/CHECKLIST-M2-AI排版增量.md) 100%
- [ ] 补齐 Playwright `content-ai-semantic-typeset.spec.ts`（**当前阻塞 B1**）

### 11.5 冒烟脚本（参考路径，非 SSOT）

| 脚本 | 用途 |
|------|------|
| `scripts/_tmp_football_ai_smoke.py` | Gateway `POST /ops/content/typeset` · FOOTBALL_AI |
| `scripts/_tmp_football_ai_typeset_smoke.py` | 保真 / 样式探测 |
| `scripts/_tmp_compare_jingcai_typeset.py` | jingcai 与 typeset 对比（勿提交密钥） |

---

## 12. 交叉 Spec 索引

| 类型 | 文档 |
|------|------|
| PRD | [PRD-M2-内容生产](../product/PRD-M2-内容生产.md) · [PRD-M2-AI排版增量](../product/PRD-M2-AI排版增量.md) |
| UX | [UX-M2-内容生产](../product/UX-M2-内容生产.md) · [UX-M2-AI排版增量](../product/UX-M2-AI排版增量.md) · [UX-OPS-设计规范](../product/UX-OPS-设计规范.md) |
| API | [API-M2-内容生产](./API-M2-内容生产.md) · [API-M2-AI排版增量](./API-M2-AI排版增量.md) |
| 切片 | [SLICES-M2-S21a-AI排版](../delivery/SLICES-M2-S21a-AI排版.md) |
| 关联 DEV-GUIDE | [DEV-GUIDE-OPS-账号采集与AI分析-迁移说明](./DEV-GUIDE-OPS-账号采集与AI分析-迁移说明.md)（M8/jingcai 边界 §7） |

---

## 附录 A：代码入口索引（仓库路径 · 2026-10-09）

根路径：`football-backend-saas/football-module-ops/football-module-ops-server/src/main/java/football/module/ops/` · `football-front/apps/web-ele/src/`。

### A.1 后端（`football.module.ops`）

| 层 | 仓库相对路径 |
|----|----------------|
| Content + typeset HTTP | `.../controller/content/ProductionContentController.java`（`/typeset`、`/typeset/ai-semantic/*`、`/apply-layout-template*`、`/football-scheme`） |
| 模板库 HTTP | `.../controller/content/LayoutTemplateController.java` |
| 规则链 HTTP | `.../controller/content/TypesettingRuleController.java` |
| AI 语义写库编排 | `.../service/content/ProductionContentServiceImpl.java` |
| AI 语义 LLM 分段 | `.../service/content/AiSemanticSegmentService.java` |
| 一键排版 / TEMPLATE | `.../service/content/TypesettingService.java` |
| FOOTBALL_AI 管线 | `.../service/content/RuleFootballLayoutService.java` · `FootballLayoutPipeline.java` · `FootballTemplateDecider.java` · `FootballLayoutSemanticRenderer.java` · `SemanticSegmentHeuristicUpgrader.java` |
| Merge / 保真 | `.../service/content/LayoutMergeService.java` · `TypesetFidelityGate.java` · `LayoutMergeFidelityGate.java` · `SegmentSlotMapper.java` · `AiTypesetBodySupport.java` |
| 公推模板 | `.../service/content/WechatLayoutTemplateService.java` · `WechatLayoutTemplateServiceImpl.java` |
| M8 LLM 栈 | `.../service/content/AiLlmInvokeSupport.java` |
| DTO（AI 语义） | `.../api/dto/content/ContentAiSemanticTypesetPreviewReq.java` · `ContentAiSemanticTypesetApplyReq.java` · `ContentAiSemanticTypesetPreviewResp.java` · `ContentTypesetReq.java` · `ContentApplyLayoutTemplateReq.java` |
| IT / 单测 | `src/test/java/football/module/ops/controller/content/AiSemanticTypesetIT.java` · `service/content/AiSemanticTypesetServiceTest.java` · `FootballLayoutPipelineTest.java` · `FootballAiTypesetQualityTest.java` |

> **配置**：FOOTBALL_AI / AI 语义排版 **不**使用 `football.ai.*`（该前缀仅 jingcai 文案，见 [竞彩接入 DEV-GUIDE](./DEV-GUIDE-OPS-内容编辑-AI内容生成与竞彩接入.md) §8.1）。

### A.2 前端（`apps/web-ele/src`）

| 层 | 仓库相对路径 |
|----|----------------|
| 列表 + 弹窗壳 | `views/ops/production/content/index.vue` · `ContentEditDialog.vue` · `ContentEditPanel.vue` |
| 排版弹窗 | `components/ops/layout/AiTypesettingDialog.vue` · `WechatQuickTypesetDialog.vue` · `FormatOptimizeDialog.vue` · `LayoutTemplateSelectDialog.vue` |
| 版式工作台 | `components/ops/layout/LayoutResourceSidebar.vue` · `LayoutEditor.vue` · `LayoutViewer.vue` · `TypesettingPanel.vue` |
| 富文本 | `components/ops/editor/RichTextEditor.vue` |
| 模板库页 | `views/ops/production/layout-template/index.vue` · `edit.vue` · `import.vue` · `preview.vue` |
| API | `api/ops/typesetting.ts` · `aiSemanticTypesetting.ts` · `layoutTemplate.ts` |
| 工具 | `utils/ops/layoutSync.ts` · `wechatQuickTypeset.ts` · `types/ops/layoutTemplate.ts` |
| Vitest | `api/ops/aiSemanticTypesetting.test.ts` · `utils/ops/layoutSync.test.ts` · `utils/ops/wechatQuickTypeset.test.ts` |

---

*文档维护：PRD/API/UX/ADR-027~028 或 Gate 结论变更时同步 §0.1、§4、§11。*
