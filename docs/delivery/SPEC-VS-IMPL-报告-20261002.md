# Spec-vs-Impl 一致性扫描报告 · 2026-10-02

> **触发**：OPS-DOC-SYNC §4.6 **ENG-SPEC-DIFF-01**  
> **代码 SSOT**：`wd/football-backend-saas/football-module-ops/`（**67** 个 `*Controller.java`；独立 Git 仓，**非** `202606/` 兄弟目录 · **无** `.gitmodules`）  
> **前端 SSOT**：`wd/football-front/apps/web-ele/src/views/ops/`（104+ Vue）  
> **文档 SSOT**：`docs/engineering/API-M*.md` 中 `/admin-api/ops/**` 路径  
> **方法**：扫描 `@RequestMapping` / `@*Mapping` 与 API md 正则抽取路径；归一化去掉 `admin-api/ops` 前缀、`{id}` 占位；**未** diff HTTP 方法 / Req&Resp 字段  
> **未** rerun `mvn verify` / Playwright

---

## 1. 结论（摘要）

| 维度 | 2026-10-02 判定 |
|------|-----------------|
| API 路径前缀文档 | M0–M11 正文已统一 **`/admin-api/ops/**`**（§0 过渡说明保留 `/oa/` Gateway） |
| Controller **路径级** diff | **已完成（机械）** — 见 §3 三表；**226** 交集 / **61** 仅文档 / **191** 仅代码（去重路径数） |
| 对齐率（粗） | 文档路径 **78.7%** 在代码中有对应前缀段（226/287）；代码路径 **54.2%** 出现在 API md（226/417） |
| 已知 P0（2026-06） | **未声明已修复** — 知识库 CRUD、漏斗 export body、OpsUserVO 等仍见 [`SPEC-VS-IMPL-报告-20260609.md`](./SPEC-VS-IMPL-报告-20260609.md) |
| Stub 域 | `/internal/**` · 部分 collect/quality · DeferredCutover — doc-only 表含 Spec 历史端点 |

**解读**：doc-only 多为 **Spec 未实现 / ADR-060 stub / export 子路径**；code-only 多为 **类根路径、export/trend 子端点、fan-group、ai-content 扩展** 等文档未逐条写入 API-M*。

---

## 2. Controller 前缀 ↔ API 文档（GAP 对照 · 模块级）

| Controller（GAP / 扫描） | 文档模块 | 对齐度 | 备注 |
|---------------------------|----------|--------|------|
| `IpGroupController` `/ip-group` | API-M1 | ✅ | |
| `AccountAnalysisController` 等 | API-M1 | ✅ | code-only：`/account-analysis/{id}/content-trend` 等 |
| `ProductionContentController` `/content` | API-M2 | ⚠️ | doc-only：`confirm` / `publish-*` / `ai-prompt-options` |
| `WorkTaskController` `/work-task` | API-M2-工作任务 | ✅ | 11 条 code 路径与工作任务 Spec 一致 |
| `PlatformAccountController` `/account` | API-M4 §1–5 | ✅ | code-only：`/account/fan-group/**` |
| `/internal/**` | API-M4 §6–7 | ⚠️ | doc-only 为主；实现仍 stub（ADR-060） |
| `MonitorController` `/monitor` | API-M7 | ✅ 前缀 | |
| `FunnelController` `/funnel` | API-M6 | ⚠️ | doc-only `/funnel/export` vs P0-5 传参 |
| `KnowledgeController` `/knowledge` | API-M2-知识库 | ⚠️ | 2026-06 P0-1/2 |
| `DeferredCutoverStubController` | 多模块 | ❌ vs Spec | collect/quality 等 doc-only |

---

## 3. ENG-SPEC-DIFF-01 路径差集（Top 30）

> 表内路径均为 Gateway 后的 **OPS 域相对路径**（即 `/admin-api/ops` 之后）。复现：`python scripts/_tmp_eng_spec_diff.py`（2026-10-02）。

### 3.1 matched（文档 ∩ 代码）

| # | 路径 |
|---|------|
| 1 | `/account-analysis/list` |
| 2 | `/account-analysis/{id}/contents` |
| 3 | `/account-analysis/{id}/followers` |
| 4 | `/account/create` |
| 5 | `/account/get` |
| 6 | `/account/list` |
| 7 | `/account/update` |
| 8 | `/account/wechat-cert-renewal/create` |
| 9 | `/account/wechat-cert-renewal/list` |
| 10 | `/account/{id}/collector-bind` |
| 11 | `/account/{id}/collector-bind/qr-login/cancel` |
| 12 | `/account/{id}/collector-bind/qr-login/poll` |
| 13 | `/account/{id}/collector-bind/qr-login/start` |
| 14 | `/account/{id}/collector-bind/sync` |
| 15 | `/account/{id}/collector-bind/test-connection` |
| 16 | `/account/{id}/mp-followers` |
| 17 | `/account/{id}/replace` |
| 18 | `/ai-content/generate` |
| 19 | `/ai-content/models` |
| 20 | `/author/list` |
| 21 | `/author/{id}/dashboard` |
| 22 | `/author/{id}/ops-list` |
| 23 | `/collect/log` |
| 24 | `/collect/log/{id}` |
| 25 | `/collect/task/ensure-unified` |
| 26 | `/collect/task/{id}` |
| 27 | `/collect/task/{id}/run` |
| 28 | `/collector-bind/batch-import` |
| 29 | `/company/create` |
| 30 | `/company/list` |

*全量 matched **226** 条。*

### 3.2 doc-only（仅 API-M*.md）

| # | 路径 | 典型原因 |
|---|------|----------|
| 1 | `/account-analysis/export` | export 子路径未扫入 code 或 Spec 超前 |
| 2 | `/account/wechat-cert-renewal/{id}` | 文档 CRUD 粒度和 Controller 不一致 |
| 3 | `/account/{id}` | REST 风格文档；实现用 `/account/get` |
| 4 | `/author/create` | 作者写操作 Spec；代码 `AUTHOR_CRUD_DEPRECATED` |
| 5 | `/author/delete` | 同上 |
| 6 | `/author/update` | 同上 |
| 7 | `/collect/quality/create` | ADR-060 stub / Phase 2 |
| 8 | `/collect/quality/list` | 同上 |
| 9 | `/collect/quality/log` | 同上 |
| 10 | `/collect/quality/{id}/run` | 同上 |
| 11 | `/collect/task/create` | 文档列表页契约；对照 `collect/task` 族 |
| 12 | `/collect/task/list` | 同上 |
| 13 | `/collect/task/update` | 同上 |
| 14 | `/common/export-task/{id}` | 通用导出任务 Spec |
| 15 | `/content-analysis/export` | export 未在 method 扫描命中 |
| 16 | `/content/ai-prompt-options` | Spec 历史 / 未实现 |
| 17 | `/content/{id}/confirm` | Spec 历史 / 未实现 |
| 18 | `/content/{id}/publish` | Spec 历史 / 未实现 |
| 19 | `/content/{id}/publish-options` | Spec 历史 / 未实现 |
| 20 | `/dev/dingtalk-status` | 运维诊断 |
| 21 | `/dict/data` | Football 字典分流 Spec |
| 22 | `/dict/types` | 同上 |
| 23 | `/internal-content/export` | 文档 export |
| 24 | `/internal-content/import/{id}` | 文档 import |
| 25 | `/internal/personal-account` | ADR-060 stub |
| 26 | `/internal/personal-account/api-config` | stub |
| 27 | `/internal/personal-account/sync` | stub |
| 28 | `/internal/triple-rel` | stub |
| 29 | `/internal/wework-account` | stub |
| 30 | `/knowledge/delete` | 2026-06 P0 知识库未完工 |

*全量 doc-only **61** 条（含少量目录占位 `/collect`、`/config` 等）。*

### 3.3 code-only（仅 Controller）

| # | 路径 | 典型原因 |
|---|------|----------|
| 1 | `/account` | 类级 `@RequestMapping` 根 |
| 2 | `/account-analysis` | 类级根 |
| 3 | `/account-analysis/{id}/content-trend` | 分析趋势；API-M1 未写 |
| 4 | `/account-analysis/{id}/follower-trend` | 同上 |
| 5 | `/account/delete` | 实现有；API-M4 未列 |
| 6 | `/account/fan-group` | fan-group 子域 |
| 7 | `/account/fan-group/create` | 同上 |
| 8 | `/account/fan-group/delete` | 同上 |
| 9 | `/account/fan-group/list` | 同上 |
| 10 | `/account/fan-group/update` | 同上 |
| 11 | `/account/wechat-cert-renewal` | 类级根 |
| 12 | `/account/wechat-cert-renewal/delete` | 细粒度 DELETE |
| 13 | `/ai-content` | 类级根 |
| 14 | `/ai-content/adopt` | AI 会话采纳 |
| 15 | `/ai-content/conversation` | 会话历史 |
| 16 | `/ai-content/preference-summary` | 偏好摘要 |
| 17 | `/ai-content/preference-summary/generate` | 生成偏好 |
| 18 | `/author` | 类级根 |
| 19 | `/author-ext` | author-ext 域 |
| 20 | `/author-ext/{id}` | PUT 扩展 |
| 21 | `/author/page` | 分页别名 |
| 22 | `/collect/task` | 类级根 |
| 23 | `/collect/task/delete` | CRUD 细项 |
| 24 | `/collect/task/ensure-external-unified` | 外部统一任务 |
| 25 | `/collect/task/{id}/external-members` | 成员子资源 |
| 26 | `/collect/task/{id}/members` | 成员子资源 |
| 27 | `/collect/task/{id}/start` | 任务控制 |
| 28 | `/collect/task/{id}/stop` | 任务控制 |
| 29 | `/collector-bind` | 绑定域根 |
| 30 | `/company` | 类级根 |

*全量 code-only **191** 条。*

---

## 4. 建议下一轮

1. **字段级 diff**：`*Req`/`*RespVO` ↔ API-M 表格（延续 2026-06 四子任务）  
2. 对 doc-only **P0**（knowledge、funnel export）跑 IT + 前端 Network 闭环  
3. 将 code-only **高流量** 端点（fan-group、ai-content、collect/task 控制）补入 API-M2/M4/M10  
4. `codegraph sync`（`football-backend-saas`）+ 变更 Controller impact  
5. 复跑菜单 66 页 P0 冒烟（Gateway 栈）

---

## CHANGELOG

| 日期 | 说明 |
|------|------|
| 2026-10-02 | **ENG-SPEC-DIFF-01**：67 Controller 机械路径 diff + 三表 Top30 |
| 2026-10-02 | 初版：无 submodule 条件下的 GAP+文档前缀 diff |
