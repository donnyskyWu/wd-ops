# OPS 内容编辑 — AI 内容生成与竞彩（jingcai）接入开发指南

> **版本**：v1.0 | 2026-10-09  
> **读者**：接手 M2 内容编辑、`AiContentDrawer`、Football 方案双写、工作任务自动草稿 AI 的 FE/BE/运维  
> **性质**：工程 SSOT 汇总；配置 **仅键名**；密钥通过 **环境变量 / Nacos 注入**  
> **关联排版指南**：[DEV-GUIDE-OPS-内容编辑-AI排版与模板排版](./DEV-GUIDE-OPS-内容编辑-AI排版与模板排版.md)

---

## 0. 本仓库可见性与阻塞项

| 资源 | 本仓库 `wd` | 说明 |
|------|-------------|------|
| Spec | ✅ `docs/**` | 主路径 `/admin-api/ops/ai-content/*`（ADR-058） |
| 配置键名 | ✅ `football-module-ops-server/src/main/resources/application.yaml`（及 `wd/BOOT-INF/classes/application.yaml` 解压片段） | **仅文档化属性键名**；值用 env/Nacos 注入 |
| 源码 | ✅ `wd/football-backend-saas/` · `wd/football-front/` | 入口见 **附录 A** |

### 0.1 Spec 缺口（阻塞 / 待补）

| # | 项 | 状态 | 说明 |
|---|-----|------|------|
| B1 | `GET /content/ai-prompt-options` | 🔴 **Spec 有、未实现** | 前端以 `GET /ai-content/models` + M8 提示词配置为准 |
| B2 | `docs/内容生成/API_Contract.md` 与 OPS DTO 字段名不完全一致 | 🟡 对齐中 | OPS 以 [API-M2 §3.7](./API-M2-内容生产.md) + amphipoda 增量为准 |
| B3 | API Contract 限流 3/min、轮次上限 10 | 🟡 P1 | ADR-053 Out of Scope P0 |
| B4 | amphipoda CHECKLIST jingcai 项未全勾选 | 🟡 待 Gate | [CHECKLIST-M2-内容生产-amphipoda对齐增量](../delivery/CHECKLIST-M2-内容生产-amphipoda对齐增量.md) |

---

## 1. 术语与双路径架构

### 1.1 AI 双路径（产品铁律）

| 路径 | 用途 | 下游 | 开关 |
|------|------|------|------|
| **jingcai.article** | 文案首生成、多轮润色、工作任务 confirm 后自动草稿 | `http://ai.author.shenyu.com/api/v1/tasks`（异步创建+轮询） | 默认开：`sys_param ai.content.chat-via-jingcai=true` |
| **M8 LLM 直连** | 降级多轮 Chat | `oa_ai_model_config` + `AI_CONTENT_CHAT` 提示词 | `ai.content.chat-via-jingcai=false` |
| **（独立）AI 排版** | 语义分段 | M8 `AI_TYPESET_SEMANTIC` | 见排版 DEV-GUIDE |

**不**互相 fallback：jingcai 失败 **不**自动改走排版 LLM；排版 **不**调用 jingcai。

### 1.2 与 Football 发布方案的关系

| 概念 | OPS 存储 | Football 侧 |
|------|----------|-------------|
| N 场 + 玩法 | `match_scheme_json` · `match_type` | `author_article.match_scheme`（ADR-076） |
| 方案上下架 | 内容 ext + shelf 状态 | `GET/POST .../football-scheme` · `shelf-on/off` |
| 参照 UI | — | `#/release/amphipoda`（只读参照） |

---

## 2. 产品逻辑 — 内容编辑如何触发 AI

### 2.1 手工创作（ContentEditPanel）

| 步骤 | 行为 | Spec |
|------|------|------|
| 1 | 选 IP 组、作者、文档类型、`matchScheme`（≥1 场） | [UX amphipoda 增量](../product/UX-M2-内容生产-amphipoda对齐增量.md) |
| 2 | 点击「AI 内容」/「生成」→ 打开 **`AiContentDrawer`**（720px） | ADR-053 |
| 3 | 选模型（`GET /ai-content/models`）+ 输入 message | ADR-063 按 `documentType` 选 M8 提示词 |
| 4 | `POST /ai-content/generate` → 展示 Markdown | jingcai 或 M8 直连 |
| 5 | 用户「采纳」→ 富文本写入 `body` / `free_body` / `paid_body`（`isPaywall` 上下文） | ADR-077 D9/D11 |
| 6 | 可选 `POST /ai-content/adopt` 记统计 | ADR-053 |

**Deprecated 主路径**：`POST /content/ai-generate`（单次）— 后端保留，UI 已移除。

### 2.2 按内容 ID 生成 / 重试

| 端点 | 场景 |
|------|------|
| `POST /admin-api/ops/content/{id}/generate` | 绑定内容行的生成 Job（若环境已暴露） |
| `POST /admin-api/ops/content/{id}/retry-ai-generate` | `aiGenerateStatus=FAILED` 重试（ADR-077） |

异步 Job：`WorkTaskConfirmJingcaiJob.processContent`（confirm 后 afterCommit 入队）。

### 2.3 工作任务 confirm 自动草稿（ADR-077）

```
POST /work-task/.../confirm 成功（HTTP 立即 200）
  → afterCommit 创建 DRAFT 内容 + aiGenerateStatus=QUEUED
  → jingcai Job 异步写正文
  → 失败：内容仍 DRAFT，展示 aiGenerateError，可 retry-ai-generate
```

jingcai **失败不回滚** confirm。

---

## 3. UX 流程

```mermaid
flowchart TD
  subgraph Edit[ContentEditPanel]
    A[填写标题/作者/场次] --> B{≥1 场?}
    B -->|否| X[AI 按钮 disabled]
    B -->|是| C[打开 AiContentDrawer]
  end
  C --> D[GET models + preference-summary]
  D --> E[POST ai-content/generate]
  E --> F{chat-via-jingcai?}
  F -->|true| G[JingcaiArticleClient 提交+轮询]
  F -->|false| H[AiLlmInvokeSupport Chat]
  G --> I[返回 title/content Markdown]
  H --> I
  I --> J[多轮 conversation_history]
  J --> K[采纳 → plainTextToHtml → 编辑器]
  K --> L[POST adopt 可选]
  L --> M[用户保存 PUT content/update]
```

**超时 UX**：jingcai 轮询上限与配置一致，前端文案「AI 生成超时，请重试」（600s 量级，见 UX amphipoda §6）。

---

## 4. HTTP API — `/admin-api/ops/ai-content/*`

> 完整对话契约参考：`docs/内容生成/API_Contract.md`（路径前缀改为 `/admin-api/ops`）。

| 方法 | 路径 | 说明 | Spec 覆盖 |
|------|------|------|-----------|
| POST | `/ai-content/generate` | 多轮生成/润色 | [API-M2 §3.7](./API-M2-内容生产.md) · amphipoda §4 |
| GET | `/ai-content/models` | 可用模型列表 | ADR-053 · GAP 已 smoke |
| GET | `/ai-content/preference-summary` | 用户偏好摘要 | API Contract API-02 |
| PUT | `/ai-content/preference-summary` | 手动更新偏好 | API Contract API-03 |
| GET/POST | `/ai-content/conversation` | 会话历史 | SPEC-VS-IMPL code-only |
| POST | `/ai-content/adopt` | 采纳记录 | ADR-053 |
| POST | `/ai-content/preference-summary/generate` | AI 提炼偏好 | P1 / stub |

**Football 方案（同编辑页，非 ai-content 前缀）**

| 方法 | 路径 |
|------|------|
| GET | `/content/{id}/football-scheme` |
| POST | `/content/{id}/sync-football-scheme` |
| POST | `/content/{id}/shelf-on` · `shelf-off` |

见 [API-M2 §3.8](./API-M2-内容生产.md) · ADR-054。

---

## 5. 请求 / 响应形状（OPS 现网）

### 5.1 `POST /ai-content/generate`

**核心请求字段**（与 [API-M2 §3.7](./API-M2-内容生产.md) · [amphipoda API §4](./API-M2-内容生产-amphipoda对齐增量.md) 合并）：

| 字段 | 必填 | 说明 |
|------|------|------|
| `sessionId` | ✅ | 前端 UUID，多轮复用 |
| `model` / `modelId` | ✅ | 抽屉所选模型（字符串或 M8 id，以实现为准） |
| `message` | ✅ | 本轮用户输入 |
| `conversationHistory` | ✅ | 完整历史；首生成 `[]` |
| `roundCount` | ❌ | 润色轮次；≥2 时 jingcai 注入 requirements |
| `context` / 扁平字段 | ✅ | `documentType`、`contentType`、`matchScheme[]`、`matchType`、`authorId`、`authorName`、`anchorStyle`、`historyRecord`、`productDescription`、`contentLength` |
| `isPaywall` | ❌ | **仅请求上下文**；`OFFICIAL_PLAN` → 写 `paid_body`（ADR-077） |
| `preferenceSummary` | 推荐 | 无则 `""` |

**amphipoda 增量 context 示例**（节选）：

```json
{
  "sessionId": "sess-uuid",
  "model": "deepseek",
  "message": "生成正式方案",
  "conversationHistory": [],
  "context": {
    "documentType": "OFFICIAL_PLAN",
    "matchType": 1,
    "matchScheme": [{ "matchId": 123, "homeName": "曼联", "awayName": "切尔西", "matchPlays": [] }],
    "authorId": "68028",
    "authorName": "李四",
    "anchorStyle": "data",
    "contentLength": "MEDIUM",
    "isPaywall": true
  }
}
```

**响应**（同步 JSON，非 SSE）：

| 字段 | 说明 |
|------|------|
| `content` | Markdown 正文 |
| `title` | 可选标题 |
| `sessionId` | 回显 |
| `roundCount` | 递增 |
| `mock` | 模型未连通时占位（API-M2 §3.7） |

### 5.2 jingcai 外部协议（OPS 组包 SSOT）

OPS **不修改** jingcai 服务；组包参照 member `ArticleAiSchemeServiceImpl`（ADR-076）。

| 阶段 | HTTP | 说明 |
|------|------|------|
| 创建任务 | POST `{football.ai.scheme-generate-url}` | Header：`Authorization: Bearer <API_KEY>` |
| 轮询结果 | GET `{football.ai.scheme-get-url}/{taskId}` | 直至完成或超时 |
| Body | `JingcaiArticleRequestBuilder` | `events[]` ← `matchScheme` 映射；`writing.requirements` ← M8 提示词 + 润色上下文 |

**events / plays 映射**：见 [API amphipoda §5](./API-M2-内容生产-amphipoda对齐增量.md)（`resultType` 1~6 → 玩法中文名）。

**润色（roundCount≥2）**：OPS 追加 requirements 块 — 最近 3 轮对话 + 当前正文截断 4000 字 + 本次 `message`（不改 jingcai 服务）。

---

## 6. 超时、重试与降级

| 项 | 配置键 / 参数 | 默认 / 行为 |
|----|----------------|-------------|
| jingcai 轮询总超时 | `football.ai.poll-timeout-ms` | **600000** ms（10 min） |
| jingcai 模型 slug | `football.ai.model` | 例 `deepseek-v4-flash` → 请求 `options.model` |
| M8 直连 LLM | `oa.ai-generate.llm-timeout-seconds` | Spec 默认 **300** s（Nacos/实现） |
| 工作任务重试 | `POST .../retry-ai-generate` | 仅 `FAILED`；`QUEUED/GENERATING` → **2010** |
| jingcai HTTP 失败 | — | 业务错误写入 `ai_generate_error`；UI Badge + 重试 |
| 降级 M8 | `sys_param ai.content.chat-via-jingcai=false` | 不走 jingcai；仍用 `AI_CONTENT_CHAT` 多轮 |

**重试策略**：无自动指数退避；用户手动重试或 Job 再入队。**禁止**在文档/日志打印 API Key。

---

## 7. M8 提示词与模型

| scene | 用途 | ADR |
|-------|------|-----|
| `AI_CONTENT_CHAT` | 通用多轮（降级路径） | ADR-053 |
| 按 `document_type` 精确匹配 | jingcai 仍用 M8 模板拼 `requirements` | [ADR-063](../adr/ADR-063-AI内容提示词按文档类型.md) |
| `AI_TYPESET_SEMANTIC` | **仅排版** | ADR-028 |

配置页：`/ops/config-ai-model` · `/ops/config-ai-prompt`  
API：`/admin-api/ops/config/ai-model/*` · `/config/ai-prompt/*`

---

## 8. 配置与环境变量（键名 only）

### 8.1 Spring `football.ai.*`（键名 SSOT）

**定义位置**：`football-backend-saas/football-module-ops/football-module-ops-server/src/main/resources/application.yaml`（`football.ai` 块）。  
**`application-local.yaml`**：本地 profile **无** `football.ai.*` 覆盖，沿用上述公共块。  
**Java 绑定**：`JingcaiArticleProperties`（`football.ai` → `schemeGenerateUrl` 等 camelCase 字段）。

| 属性键（yaml） | 环境变量（推荐） | 说明 |
|----------------|------------------|------|
| `football.ai.scheme-generate-url` | `FOOTBALL_AI_SCHEME_GENERATE_URL` | jingcai 创建任务 POST URL |
| `football.ai.scheme-get-url` | `FOOTBALL_AI_SCHEME_GET_URL` | 轮询 GET 前缀；空则自 generate URL 推导 |
| `football.ai.scheme-generate-api-key` | `FOOTBALL_AI_SCHEME_GENERATE_API_KEY` | 请求鉴权 Key（文档/工单 **不写值**） |
| `football.ai.model` | `FOOTBALL_AI_MODEL` | 下发 `options.model` |
| `football.ai.poll-timeout-ms` | — | 轮询总超时（ms；默认 600000） |

> **安全**：生产必须使用 env/Nacos 注入 URL/Key；**勿**从 `application.yaml` / JAR 解压片段复制 literal 到文档、Git 或工单。

### 8.2 系统参数 `sys_param`

| param_key | 默认 | 说明 |
|-----------|------|------|
| `ai.content.chat-via-jingcai` | `true` | 抽屉走 jingcai |
| `ai.content.review.enabled` | `true` | AI 内容是否额外审核（运营手册） |

Seed：`docs/deploy/ops-greenfield-production/sql/03-shenyu-ops-seeds.sql`

### 8.3 其他

| 属性 | 说明 |
|------|------|
| `oa.match.internal-base-url` | 赛事选择代理（组 matchScheme 前置） |
| `oa.crypto.aes-key` / `OA_AES_KEY` | M8 模型 API Key 落库加密 |

部署总表：[env-variables.md](../deploy/ops-greenfield-production/config/env-variables.md) · [OPS产品交付-部署运维手册 §9.2](../delivery/product-handover/OPS产品交付-部署运维手册.md)

---

## 9. 后端组件索引

| 层 | 类 / 文件（`football.module.ops`） |
|----|--------------------------------------|
| Controller | `controller/aicontent/AiContentController.java` |
| 内容 Football | `ProductionContentController` — `football-scheme` / `sync-football-scheme` / shelf |
| 核心服务 | `service/aicontent/AiContentServiceImpl.java` |
| jingcai 组包 | `service/aicontent/jingcai/JingcaiArticleRequestBuilder.java` · `JingcaiArticleGenerateReqDTO.java` · `JingcaiArticleGenerateResult.java` |
| HTTP 客户端 | `service/aicontent/jingcai/JingcaiArticleGenerateClient.java` |
| 配置绑定 | `config/JingcaiArticleProperties.java`（`@ConfigurationProperties(prefix = "football.ai")`） |
| LLM 共用 | `AiLlmInvokeSupport.java` |
| 提示词解析 | `resolveChatPrompt`（ADR-063） |
| 任务 Job | `WorkTaskConfirmJingcaiJob.java` |
| Football 桥 | `FootballArticleBridgeServiceImpl.java` — `matchSchemeJson` 双写 |
| 单测 | `JingcaiArticleRequestBuilderTest` · `WorkTaskConfirmJingcaiJobTest` |

---

## 10. 前端组件与触发点

| 组件 | 路径（相对 `football-front/apps/web-ele/`） |
|------|---------------------------------------------|
| 编辑面板 | `src/views/ops/production/content/ContentEditPanel.vue` |
| AI 抽屉 | `src/views/ops/production/content/AiContentDrawer.vue` |
| 会话 hook | `src/composables/ops/useAiContentSession.ts` |
| API | `src/api/ops/aiContent.ts` |
| 生成状态条 | `src/components/ops/AiGenerateStatusBar.vue` |
| 玩法区 | `src/components/ops/match-scheme/OpsMatchSchemePanel.vue` · `useOpsMatchSchemePanel.ts` · `src/utils/ops/matchScheme.ts` |
| Markdown→HTML | `src/utils/ops/aiContentHtml.ts` |
| Football 操作 | 编辑页「同步 Football 方案」「上架/下架」按钮 |

**触发清单**

- BTN-GENERATE / 「AI 内容」→ Drawer → `/ai-content/generate`
- 列表/编辑顶栏 `aiGenerateStatus` Badge → `retry-ai-generate`
- 保存内容 → `matchScheme` / `matchType` 随 `POST/PUT /content/*` 持久化

---

## 11. 数据表（AI 会话域）

| 表 | 用途 |
|----|------|
| `oa_production_content` | `scheme_type`（legacy）、`match_scheme_json`、`match_type`、`ai_generate_status`、`ai_generate_error` |
| `oa_ai_content_session` | 会话 upsert |
| `oa_ai_content_adopt` | 采纳记录 |
| `oa_ai_content_preference` | 偏好摘要 |
| `oa_author` | jingcai persona 只读 |

迁移：Flyway V139+（ADR-053）· V192+（ADR-077 ai 字段）

---

## 12. 权限

| 能力 | 权限码（过渡期可能 `ops:*` / `oa:*` 并存） |
|------|---------------------------------------------|
| AI 抽屉生成 | 内容写权限 + 列表读 |
| retry-ai-generate | `ops:content:list` 或 `ops:task:list` + 任务执行人 |
| football-scheme | 内容 update |

Dev Token 不绕过 `@PreAuthorize`（ADR-003）。

---

## 13. 联调 / 冒烟脚本（仅路径参考）

| 脚本 | 说明 |
|------|------|
| `scripts/_tmp_football_ai_smoke.py` | Gateway 登录 + FOOTBALL_AI typeset（非 jingcai，可验证 Gateway 通） |
| `scripts/_tmp_football_ai_smoke_direct.py` | ops-server 直连探测 |
| `scripts/_tmp_football_ai_typeset_smoke.py` | typeset 样式断言 |
| `scripts/_tmp_compare_jingcai_typeset.py` | jingcai 与排版对比实验 |
| `docs/delivery/e2e-artifacts/AI-CONTENT-UNSTUB-20260731/` | `generate` / `models` smoke 结果 JSON |
| `docs/delivery/e2e-artifacts/AI-PROMPT-BY-DOCTYPE-20260802/smoke_generate.py` | 按文档类型 generate |

**禁止**在 `_tmp` 脚本中硬编码生产 Key；使用本地 dev-token 或 env。

---

## 14. 实现 / 迁移 Checklist

### 14.1 配置

- [ ] 注入 `FOOTBALL_AI_SCHEME_GENERATE_API_KEY` + URL（或 Nacos 覆盖 `football.ai.*`）
- [ ] 确认 `ai.content.chat-via-jingcai` 与产品预期一致
- [ ] M8 至少一条模型可用于降级路径

### 14.2 功能

- [ ] Drawer 多轮 + 采纳写回 + adopt API
- [ ] `matchScheme` N 场 + jingcai events 映射单测绿
- [ ] `football-scheme` 读/sync 与 amphipoda JSON 一致
- [ ] confirm 自动草稿 + retry 链路（ADR-077）

### 14.3 回归

- [ ] `ai.content.chat-via-jingcai=false` M8 路径
- [ ] jingcai 401 → 运维手册 §9.2 排查项

---

## 15. ADR 与 Spec 索引

| ADR | 主题 |
|-----|------|
| [ADR-053](../adr/ADR-053-M2-AI内容对话生成.md) | 抽屉 + ai-content API |
| [ADR-054](../adr/ADR-054-OPS内容生产Football方案主表合并.md) | football-scheme |
| [ADR-063](../adr/ADR-063-AI内容提示词按文档类型.md) | 提示词选择 |
| [ADR-076](../adr/ADR-076-OPS内容生产amphipoda玩法与matchScheme对齐.md) | matchScheme + jingcai |
| [ADR-077](../adr/ADR-077-SOP内容生成节点文档类型与登记自动草稿AI.md) | 自动草稿 Job |
| [ADR-056](../adr/ADR-056-Football用户身份SSOT.md) | `authorId` 用户 SSOT |

| 文档 | 路径 |
|------|------|
| PRD | [PRD-M2-内容生产](../product/PRD-M2-内容生产.md) · [amphipoda 增量](../product/PRD-M2-内容生产-amphipoda对齐增量.md) |
| UX | [UX-M2-内容生产](../product/UX-M2-内容生产.md) · [amphipoda 增量](../product/UX-M2-内容生产-amphipoda对齐增量.md) |
| API | [API-M2-内容生产](./API-M2-内容生产.md) · [amphipoda 增量](./API-M2-内容生产-amphipoda对齐增量.md) |
| 关联 DEV-GUIDE | [DEV-GUIDE-OPS-账号采集与AI分析-迁移说明](./DEV-GUIDE-OPS-账号采集与AI分析-迁移说明.md) §7.4 · [AI 排版 DEV-GUIDE](./DEV-GUIDE-OPS-内容编辑-AI排版与模板排版.md) |

---

## 附录 A：代码入口索引（仓库路径 · 2026-10-09）

根路径：`football-backend-saas/football-module-ops/football-module-ops-server/src/main/java/football/module/ops/` · `football-front/apps/web-ele/src/`。

### A.1 后端

| 层 | 仓库相对路径 |
|----|----------------|
| ai-content HTTP | `.../controller/aicontent/AiContentController.java`（`/admin-api/ops/ai-content/*`） |
| 内容 generate / retry | `.../controller/content/ProductionContentController.java`（`/{id}/generate`、`/{id}/retry-ai-generate`） |
| Football 方案 | `.../service/content/FootballArticleBridgeService.java` · `FootballArticleBridgeServiceImpl.java` |
| AI 对话核心 | `.../service/aicontent/AiContentServiceImpl.java`（`KEY_CHAT_VIA_JINGCAI` = `ai.content.chat-via-jingcai`） |
| jingcai 客户端 | `.../service/aicontent/jingcai/JingcaiArticleGenerateClient.java` |
| jingcai 组包 | `.../service/aicontent/jingcai/JingcaiArticleRequestBuilder.java` |
| 配置 | `.../config/JingcaiArticleProperties.java` |
| 工作任务 Job | `.../service/worktask/WorkTaskConfirmJingcaiJob.java` |
| LLM 降级 | `.../service/content/AiLlmInvokeSupport.java` |
| 场次 JSON | `.../service/content/MatchSchemeSupport.java` |
| DTO | `.../api/dto/aicontent/AiContentGenerateReq.java` · `AiContentGenerateRespVO.java` 等 |
| 单测 | `src/test/java/football/module/ops/service/aicontent/jingcai/JingcaiArticleRequestBuilderTest.java` · `service/worktask/WorkTaskConfirmJingcaiJobTest.java` |

### A.2 前端

| 层 | 仓库相对路径 |
|----|----------------|
| 编辑壳 | `views/ops/production/content/index.vue` · `ContentEditDialog.vue` · `ContentEditPanel.vue` |
| AI 抽屉 | `views/ops/production/content/AiContentDrawer.vue` |
| 场次面板 | `components/ops/match-scheme/OpsMatchSchemePanel.vue` |
| 状态 / 工具 | `components/ops/AiGenerateStatusBar.vue` · `composables/ops/useAiContentSession.ts` · `utils/ops/aiContentHtml.ts` · `utils/ops/matchScheme.ts` |
| API | `api/ops/aiContent.ts` · `api/ops/content.ts` |
| E2E | `tests/content-match-scheme.spec.ts` · `tests/helpers/content-match-scheme-api.ts` |
| Vitest | `utils/ops/aiContentHtml.test.ts` |

---

*文档维护：jingcai 环境变量、ADR-076/077 或 ai-content DTO 变更时同步 §5~§8、附录 A。*
