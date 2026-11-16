# OPS 账号采集与监测分析 — 迁移与联调开发指南

> **版本**：v1.1 | 2026-10-08  
> **读者**：接手 Football OPS、M4/M7/M8/M10 迁移的后端/前端/运维  
> **性质**：工程 SSOT 汇总（Spec + 脚本 + 配置键名）；**不含**真实密钥  
> **代码 SSOT（本 monorepo `wd`）**：`football-backend-saas/football-module-ops/` · `football-front/apps/web-ele/src/views/ops/` · `unify-collector-api/`（Python 采集服务，与 `wd` 同级目录）

---

## 0. 本仓库可见性与阻塞项

| 资源 | 本仓库 `wd` | 说明 |
|------|-------------|------|
| Spec（PRD / UX / API / ADR） | ✅ `docs/**` | 实现以 Spec 为准，禁止推断未写明字段 |
| 运行配置片段 | ✅ `BOOT-INF/classes/application*.yaml` | JAR 解压/镜像内公共项；**勿**将 yaml 内 literal 密钥写入工单 |
| `football-module-ops` Java 源码 | ✅ 已检出 | 入口见 **附录 A**；历史 GAP 见 [GAP-INVENTORY](../delivery/e2e-artifacts/P5-MIGRATE-8-cutover/GAP-INVENTORY.md) |
| `football-front` Vue 视图 | ✅ 已检出 | 菜单路由 SSOT：`football-front/apps/web-ele/tests/ux-routes.ts` · [OPS-MENU-ROUTE-INDEX](../delivery/OPS-MENU-ROUTE-INDEX.md) |
| `unify-collector-api` | ✅ 已检出 | 本地：`scripts/start-collector.ps1` · Beta 默认远程 `http://ai.shenyu.com/` |
| CodeGraph 索引 | 可选 | 在 `wd` 根目录执行 `codegraph init`（`.codegraph/` 不入库） |

---

## 1. 术语与模块边界

### 1.1 「内部账号」vs「外部账号」（产品用语）

| 产品称呼 | 含义 | 配置入口 | 数据主体 | 采集通道 |
|----------|------|----------|----------|----------|
| **内部账号 / 平台账号** | 自有运营账号（M4） | `#/ops/internal-account`（部分用例仍写 `/ops/internal/internal-account`） | `oa_account` | **Channel-A**（INTERNAL） |
| **内部账号分析** | 读采集结果做运营分析 | `#/ops/account-analysis` | M1 API + M10 表桥接 | 不采集，只读 |
| **外部账号 / 竞品账号** | 监测对象标识（无 M4 凭证） | M8 外部采集配置 Tab | `oa_collect_config`（EXTERNAL）→ 快照 `oa_external_account` | **Channel-D**（EXTERNAL） |
| **外部关键字** | 关键词监测配置 | M8 关键词 Tab | `oa_config_keyword` | Channel-D 成员（统一外部任务） |
| **外部账号分析** | 竞品监测 UI | `#/ops/external-account` | `oa_external_*` | 不采集，只读 M7 |

**铁律（ADR-047 / ADR-052）**

- 抖音/快手/视频号等 **Cookie、Collector bind** 仅在 **M4 平台账号 · 详情 · 采集 Tab** 维护。
- **外部账号配置行禁止嵌 Cookie**；外部采集使用 **租户级** `oa_tenant_collector_credential`（运营凭账号）。
- Channel-D **禁止**复用 `oa_collector_account_bind`（竞品 `account_id` 指向 `oa_external_account.id`，非 `oa_account.id`）。

### 1.2 模块职责矩阵

| 模块 | 职责 | 关键 ADR |
|------|------|----------|
| **M4 账号管理** | 平台账号档案 + **凭证 SSOT** + `collect_enabled` + collector bind | ADR-047 · ADR-056 |
| **M8 配置管理** | 外部账号/关键词、阈值、AI 模型/提示词、租户采集凭账号 | ADR-014 · ADR-052 |
| **M10 数据采集** | 任务调度、执行、日志；调用 unify-collector | ADR-049 · ADR-061 · ADR-068 · ADR-070 |
| **M7 作品监测** | 外部/爆款/低分/高粉等 **规则分析展示** | ADR-069（采集后阈值触发） |
| **M1 运营管理** | 内部账号/粉丝/作品分析（**CollectedDataQueryService** 桥接 M10） | ADR-049 |

### 1.3 Football 租户与用户（ADR-056）

- 租户隔离：全表 `tenant_id`；联调默认租户 **1**。
- 写入/回显用户 ID：`system_users.id`（shenyu-system），JSON 建议字符串（snowflake）。
- 外部无 IP 组预警收件人：`oa_collect_config.creator` → Football 用户 id（ADR-069 Q6）。

---

## 2. 内部账号配置（M4 + Channel-A）

### 2.1 UI 与权限

| 项 | 值 |
|----|-----|
| 路由 | `/ops/internal-account`（详情 `#/ops/platform-account/:id` · 采集 Tab 子组件见附录 A） |
| 组件 | `views/ops/internal/InternalAccountManage.vue`（UX-M4 P-M4-008） |
| 权限 | `oa:account:list` 等（见 UX-M4） |
| **采集 Tab** | 凭证编辑、扫码登录、测试连接、bind 状态、批量绑定（ADR-047 · ADR-050） |

### 2.2 凭证字段（MVP 采集）

| 字段（`oa_account`） | 平台 | 说明 |
|---------------------|------|------|
| `cookie_encrypted` | 全平台 | AES-256 |
| `mp_token_encrypted` | WECHAT_OFFICIAL | 公众号后台 Token |
| `auth_token_encrypted` | KUAISHOU 等 | 如 cp 域 api_st |
| `field_mapping` | KUAISHOU | 账号级 JSON，bind 时携带 |
| `app_id` / `app_secret_encrypted` | 可选 | **不参与 MVP 采集**（ADR-047 Q1） |

### 2.3 Collector 双 ID 映射

```
运营保存凭证 (oa_account)
    → POST /admin-api/ops/account/{id}/collector-bind
    → unify-collector POST /api/v1/accounts/import
    → 返回 acc_{platform}_{hash}
    → 写入 oa_collector_account_bind
M10 执行时: oa_account_id → bind → collector account_id
```

API 详见 [API-M10 §3](../engineering/API-M10-数据采集.md) · [ADR-047](../adr/ADR-047-M4-平台账号凭证SSOT与Collector映射.md)。

### 2.4 「是否采集」与统一内部任务（ADR-061）

| 字段 | 表 | 行为 |
|------|-----|------|
| `collect_enabled` | `oa_account` / `oa_account_ext`（公众号路径） | 1 → 加入租户 **Channel-A 统一任务** 成员 |
| 统一任务 | `oa_collect_task.is_unified=1` | `account_id=NULL`；成员 `oa_collect_task_account` |
| 确保任务 | `POST /admin-api/ops/collect/task/ensure-unified` | 缺则创建；cron 默认 23:00（`sys_param.collect.schedule.cron`） |

### 2.5 内部账号分析（M1，非配置页）

| 路由 | `/ops/account-analysis` |
| API | `GET /admin-api/ops/operations/account-analysis/list` |
| 数据 | M10 Channel-A 落库表经 **CollectedDataQueryService** 合并；响应可含 `dataSource=COLLECT`（ADR-049） |

---

## 3. 外部账号与关键字（M8 + Channel-D）

### 3.1 UI

| 页面 | 路由 | 组件 |
|------|------|------|
| 外部采集配置 | `/ops/config-external-collect` | `views/ops/config/ExternalCollectConfig.vue` |
| Tab | 外部账号 / 关键词 /（P1+）租户凭账号 | UX-M8 §8.2 |

### 3.2 外部账号（配置行）

- **表**：`oa_collect_config`，`scope=EXTERNAL`，`sub_type=account`
- **Body 要点**：`configName`，`accountIdentifier`（平台侧 user_id / 标识），`platformType` → `dict_third_platform`，`status`
- **API 前缀**：`/admin-api/ops/config/external-collect/*`（[API-M8 §2](../engineering/API-M8-配置管理.md)）
- **禁止**：在行内保存 Cookie（ADR-052）

### 3.3 外部关键字

- **表**：`oa_config_keyword`（独立表，非 collect_config）
- **API**：`/admin-api/ops/config/external-collect/keyword/*`
- **字段**：`platform`，`keyword`，`matchType`（`dict_match_type`），`status`，`collect_enabled`（ADR-068）

### 3.4 采集启用与统一外部任务（ADR-068）

| 开关 | 表 | 统一任务 |
|------|-----|----------|
| `collect_enabled=1` | `oa_collect_config` | 成员 → `oa_collect_task_config` |
| `collect_enabled=1` | `oa_config_keyword` | 成员 → `oa_collect_task_keyword` |
| 任务行 | `oa_collect_task.is_unified=2` | `method=EXTERNAL`，`source=UNIFY_COLLECTOR_EXTERNAL`，cron 默认 22:00 |
| 确保任务 | `POST .../collect/task/ensure-external-unified` | |

### 3.5 落库快照（执行后）

| 表 | 说明 |
|----|------|
| `oa_external_account` | 竞品账号快照；FK `collect_config_id` |
| `oa_external_work` | 作品；`account_id` → `oa_external_account.id` |
| `oa_external_follower_daily` | 粉丝日聚合 |
| `oa_external_work.keyword_config_id` | 关键词来源（可选） |

展示：**M7** `MonitorService` 读 `oa_external_*`（**不**走 M1 CollectedDataQueryService）。

---

## 4. 采集架构与调度

### 4.1 三通道总览

```mermaid
flowchart TB
  subgraph config [配置层]
    M4[M4 oa_account + bind]
    M8A[M8 外部账号 oa_collect_config]
    M8K[M8 关键词 oa_config_keyword]
    M8C[M8 租户凭账号 oa_tenant_collector_credential]
  end

  subgraph m10 [M10 ops-server]
    T[oa_collect_task]
    SCH[CollectCronScheduler / XXL-JOB ADR-070]
    UAR[UnifiedCollectRunService Channel-A]
    EAR[ExternalCollectRunService Channel-D]
    LOG[oa_collect_log]
  end

  subgraph coll [unify-collector-api]
    API["/api/v1/accounts/* · /api/v1/external/* · /api/v1/auth/*"]
  end

  subgraph db [shenyu-ops]
    INT[(oa_douyin_video 等内部表)]
    EXT[(oa_external_account / work)]
  end

  M4 --> T
  M8A --> T
  M8K --> T
  M8C --> EAR
  T --> SCH
  SCH --> UAR
  SCH --> EAR
  UAR --> API
  EAR --> API
  UAR --> INT
  EAR --> EXT
  UAR --> LOG
  EAR --> LOG
```

### 4.2 Channel-A 执行（内部）

1. 成员：`oa_collect_task_account`（统一任务）或单任务 `account_id`
2. Adapter：`UnifiedCollectorAdapter`（`method=INTERNAL`，source 按平台默认，见 API-M10 §4）
3. `data_type` 为空 → **全量** 按 `CollectPlatformDefaults` 顺序执行（ADR-049）
4. 落库：V116/V121/V122 等平台表 + `oa_account_status_log`（粉丝哨兵）

### 4.3 Channel-D 执行（外部）

1. 遍历统一外部任务成员（配置行 + 关键词）
2. 执行器 + HTTP 客户端：`ExternalAccountCollectExecutor` · `ExternalCollectorApiClient`（代码库中**无** `ExternalCollectorAdapter` / `CollectorClient` 类名）
3. 凭账号：`TenantCollectorCredentialResolver`（租户表 > sys_param > env，见 §6）
4. 示例 Collector 调用（P0 快手）：`GET /api/v1/external/kuaishou/user-videos?user_id={account_identifier}`

分平台 Gate 见 [M10-EXTERNAL-四平台竞品采集-SLICE](../delivery/M10-EXTERNAL-四平台竞品采集-SLICE.md) · [ADR-068](../adr/ADR-068-M10-统一外部数据采集任务.md)。

### 4.4 调度

| 机制 | 配置键 | 默认 |
|------|--------|------|
| Spring `@Scheduled` 扫描 | `oa.collect.schedule.enabled` · `oa.collect.schedule.scan-cron` | 每分钟扫描 `next_run_at`（JAR 内 literal） |
| XXL-JOB（ADR-070） | `xxl.job.*` | 默认关闭；生产可启用 `@XxlJob` + `@TenantJob` |
| 内部统一 cron SSOT | `sys_param` → `collect.schedule.cron` | `0 0 23 * * ?` |
| 外部统一 cron SSOT | `sys_param` → `collect.external.unified.cron` | `0 0 22 * * ?` |

### 4.5 采集完成 → 监测/预警（非 LLM）

```mermaid
sequenceDiagram
  participant UI as M10 采集任务 UI
  participant OPS as ops-server
  participant COL as unify-collector
  participant DB as shenyu-ops
  participant TR as CollectThresholdTriggerService
  participant N as NotificationService

  UI->>OPS: POST /collect/task/{id}/run
  OPS->>COL: HTTP 拉取数据
  COL-->>OPS: JSON
  OPS->>DB: upsert 内部或 oa_external_* 表
  OPS->>DB: insert oa_collect_log
  OPS->>TR: triggerAfterCollect (SUCCESS/PARTIAL)
  TR->>DB: 读 oa_threshold_config + 增量实体
  TR->>N: WORK_HIT / LOW_FANS 等 (ADR-069)
```

---

## 5. 服务清单（URL / 端口 / 环境变量）

### 5.1 集成联调（Gate 路径 · 推荐）

| 组件 | 地址 | 说明 |
|------|------|------|
| Football 前端 | `http://127.0.0.1:5777` | `pnpm dev:ele` |
| Gateway | `http://127.0.0.1:48080` | `/admin-api/**` |
| ops-server | `http://127.0.0.1:48094` | Nacos 名 `ops-server`；Flyway on `shenyu-ops` |
| system-server | `:48081` | 用户/菜单/字典（ADR-056） |
| mp-server | `:48086` | 公众号账号 SSOT |
| Nacos | `127.0.0.1:8848` | namespace `local`（Beta 模式仍本地 Nacos，DB 可远程） |
| Redis | `127.0.0.1:6379` | 集成本地默认密码见 [OPS-DEV-DEPLOY-GUIDE](../delivery/OPS-DEV-DEPLOY-GUIDE.md) |
| MySQL | `127.0.0.1:3306` | 五库：`shenyu-ops` / `system` / `member` / `mp` / `pay` |

一键启动：`.\scripts\start-ops-dev.ps1`（Beta：`.\scripts\start-ops-dev.ps1 -Beta`）

### 5.2 unify-collector-api

| 环境 | Base URL | 本地探活 |
|------|----------|----------|
| **Beta / 默认 SSOT** | `http://ai.shenyu.com/` | 远程，无 :8000 |
| **本地 Python** | `http://127.0.0.1:8000/` | `.\scripts\start-collector.ps1` · `GET /livez` · `/docs` |

Ops 侧配置属性（JAR `application.yaml`，生产可用 env 覆盖）：

| Spring 属性 | 环境变量（推荐注入） | 说明 |
|-------------|---------------------|------|
| `oa.unified-collector.base-url` | `COLLECTOR_BASE_URL` | 须 trailing `/` 与 Collector 一致 |
| `oa.unified-collector.api-token` | `COLLECTOR_API_TOKEN` | Bearer；与 Collector `API_TOKEN` **成对轮换** |
| `oa.unified-collector.timeout-ms` | — | 默认 30000 |
| `oa.unified-collector.stub` | — | `true` 时不打真实 Collector |

Collector 侧（外部 repo `.env`，**勿提交**）：

| 变量 | 说明 |
|------|------|
| `API_TOKEN` | 与 `COLLECTOR_API_TOKEN` 一致 |
| `CREDENTIAL_FERNET_KEY` | 本地 `accounts.db` 凭证加密 |
| `WECHAT_MP_COOKIE` 等 | 运维 fallback；OPS 优先租户表 / sys_param |

远程 env 模板：`scripts/integration-config/ops-test-remote.env.example` → 复制为 `ops-test-remote.env`（gitignore）。

### 5.3 其他相关服务

| 服务 | 配置 | 用途 |
|------|------|------|
| jingcai Author AI | `football.ai.scheme-generate-url` 等 | **M2 内容生成**，非账号采集 |
| match-server | `oa.match.internal-base-url`（默认 `:48088`） | 赛事代理，与采集无直接耦合 |

---

## 6. 鉴权与密钥管理

### 6.1 链路鉴权

| 段 | 方式 |
|----|------|
| 浏览器 → Gateway | Football OAuth2 Bearer（Redis token）；**不用** dev-token（Gate 路径） |
| Gateway → ops-server | 登录用户上下文 + `@PreAuthorize` |
| ops-server → Collector | `Authorization: Bearer ${oa.unified-collector.api-token}` |
| ops-server → 外部 AI（M2） | 各模型 `oa_ai_model_config.api_key_encrypted` |

### 6.2 敏感配置键名（仅名称 · 值用占位）

| 键 / 变量 | 存储位置 | 轮换注意 |
|-----------|----------|----------|
| `oa.crypto.aes-key` / `OA_AES_KEY` | Nacos 或 `application-local.yaml` | 轮换需重加密所有 `*_encrypted` 列 |
| `COLLECTOR_API_TOKEN` / `API_TOKEN` | env + JAR literal | **成对**改 Collector 与 OPS 后重启 ops-server |
| `COLLECTOR_BASE_URL` | env | Beta 与本地勿混用 token |
| `OPS_TEST_*_PASSWORD` | `ops-test-remote.env` | Beta DB/Redis |
| `AUTHOR_AI_SCHEME_API_KEY` / `FOOTBALL_AI_SCHEME_*` | env | 内容 AI，与采集无关 |
| `sys_param.collect.external.wechat_official.cookie` | shenyu-ops | 公众号外部采集运维回退（ADR-068）；UI 脱敏 |
| `KUAI_SHOU_COOKIE` / `WECHAT_OFFICIAL_COOKIE` | 进程 env | P0 fallback，次于租户凭账号表 |

**禁止**：从 `scripts/_tmp/`、日志 JSON、或提交 `application.yaml` 内 literal 到工单/文档。

### 6.3 公众号外部凭账号解析顺序（ADR-068）

```
1. oa_tenant_collector_credential (tenant + WECHAT_OFFICIAL + profile, ENABLED)
2. sys_param.collect.external.wechat_official.cookie
3. env WECHAT_OFFICIAL_COOKIE
4. collector .env WECHAT_MP_COOKIE
```

快手 P0：`oa_tenant_collector_credential` → env `KUAI_SHOU_COOKIE`（+ 可选 `KUAI_SHOU_AUTH_TOKEN`）。

---

## 7. 「AI 分析」链路说明

本域 **默认不含 LLM 账号画像**；「分析」分三层，迁移时不要与 M2 内容 AI 混淆。

### 7.1 规则分析（P0 · 与采集强相关）

| 能力 | 配置 | 消费 |
|------|------|------|
| 爆款 / 低分作品 | M8 阈值 Tab WORK 类 · `oa_threshold_config` | M7 `/ops/hot-works` · `/ops/low-score` |
| 高粉 / 低粉账号 | M8 FANS 类阈值 | M7 `/ops/high-fans-account` · `/ops/low-fans-account` |
| 采集后触发 | ADR-069 `CollectThresholdTriggerService` | 通知中心（钉钉等 ADR-026） |
| 内部作品爆款列 | BR-003 等 | M1 内部作品分析 |

判定逻辑：`ThresholdJudgeService`（非 OpenAI）；默认值与 Monitor 列表对齐。

### 7.2 M8 AI 模型 / 提示词（LLM 基础设施）

| 配置页 | API | 主要消费者（Spec） |
|--------|-----|-------------------|
| `/ops/config-ai-model` | `/admin-api/ops/config/ai-model/*` | M2 内容生成、AI 排版（`AI_TYPESET_SEMANTIC` 等） |
| `/ops/config-ai-prompt` | `/admin-api/ops/config/ai-prompt/*` | 场景 `dict_prompt_type` / 数据分析类模板 **预留** |

账号/竞品监测 **未**定义独立「LLM 分析任务」API；若产品新增，须先 PRD/API ADR。

### 7.3 M6 数据分析

外部竞品大屏/报表读 `oa_external_*`（M10 Channel-D）；与 M7 监测页数据源一致，**不**调用 Collector。

### 7.4 Author / jingcai（内容域）

`football.ai.scheme-generate-url` + `scheme-generate-api-key` → `http://ai.author.shenyu.com/api/v1/tasks`（M2 方案生成）。**不参与** M10 采集回调。

---

## 8. 数据模型（Flyway / shenyu-ops）

| 表 | 模块 | 备注 |
|----|------|------|
| `oa_account` | M4 | 内部账号 SSOT + 凭证 |
| `oa_collector_account_bind` | M4/M10 | V110 · Channel-A 双 ID |
| `oa_collect_config` | M8 | scope=EXTERNAL/GENERAL/…；外部账号配置 |
| `oa_config_keyword` | M8 | 关键词 |
| `oa_tenant_collector_credential` | M8/M10 | V133+ · 租户运营凭账号 |
| `oa_collect_task` | M10 | `is_unified` 1=内部统一 2=外部统一 |
| `oa_collect_task_account` | M10 | 内部统一成员 |
| `oa_collect_task_config` / `oa_collect_task_keyword` | M10 | 外部统一成员 |
| `oa_collect_log` | M10 | `result_json` / `typeResults` |
| `oa_external_account` / `oa_external_work` / `oa_external_follower_daily` | M10→M7 | V136+ |
| `oa_douyin_video` 等 | M10 | Channel-A 分平台 |
| `oa_threshold_config` | M8 | FANS/WORK/ALERT/OVERRIDE |
| `oa_ai_model_config` / `oa_ai_prompt_config` | M8 | LLM 配置 |

Greenfield 参考：`docs/deploy/ops-greenfield-production/sql/01-shenyu-ops-schema.sql`（含种子示例）。

---

## 9. API 索引（`/admin-api/ops`）

| 域 | 前缀 / 代表路径 | 文档 |
|----|-----------------|------|
| 平台账号 | `/account/*` · `/account/{id}/collector-bind/**` | [API-M4](../engineering/API-M4-账号管理.md) · [API-M10 §3](../engineering/API-M10-数据采集.md) |
| 内部账号分析 | `/operations/account-analysis/**` | [API-M1](../engineering/API-M1-运营管理.md) |
| 外部采集配置 | `/config/external-collect/**` · `.../keyword/**` | [API-M8 §2](../engineering/API-M8-配置管理.md) |
| 阈值 / AI | `/config/threshold/**` · `/config/ai-model/**` · `/config/ai-prompt/**` | [API-M8 §5–7](../engineering/API-M8-配置管理.md) |
| 采集任务 | `/collect/task/**` · `/collect/log/**` | [API-M10](../engineering/API-M10-数据采集.md) |
| 外部监测 | `/monitor/external/list` · `/monitor/external/works` · `/monitor/hit/list` 等 | [API-M7](../engineering/API-M7-作品监测.md) · UX-M7 §2.3 |

历史别名 `/admin-api/oa/**` 仅过渡；新实现以 `/ops/**` 为准（API-M8 §0）。

---

## 10. 本地 / Beta 联调步骤

### 10.1 内部账号 Channel-A（最小路径）

1. `.\scripts\start-ops-dev.ps1`（或 `-Beta` + `ops-test-remote.env`）
2. 登录 `http://127.0.0.1:5777` · admin / admin123 · 租户 1
3. **平台账号** → 选账号 → **采集 Tab**：录入 Cookie / 扫码 → **绑定 Collector** → 测试连接
4. 开启 **是否采集**（`collect_enabled`）→ 自动同步统一任务成员
5. **数据采集** → **确保统一任务** → **立即执行** → **采集日志** 查看 `typeResults`
6. **运营管理 → 账号分析** 验证列表/粉丝/作品有 `COLLECT` 数据

### 10.2 外部账号 + 关键字 Channel-D（P0 快手示例）

1. **配置管理 → 外部采集配置**：新增外部账号（平台快手，`account_identifier`= user_id）→ 启用 → **collect_enabled**
2. （P1）配置 **租户凭账号** 或 env `KUAI_SHOU_COOKIE`；公众号见 §6.3
3. **数据采集** → **确保外部统一任务** → 立即执行
4. DB 检查 `oa_external_work`；**作品监测 → 外部账号分析** 列表/抽屉作品
5. 关键词：M8 关键词 Tab 启用 `collect_enabled` → 加入外部统一任务（平台能力见 ADR-068 §2.1）

### 10.3 Collector 连通性

```powershell
# 远程（Beta 常见）
curl -H "Authorization: Bearer $env:COLLECTOR_API_TOKEN" "$env:COLLECTOR_BASE_URL/livez"

# 经 OPS 探活（需 Gateway + 登录态或直连 :48094 视环境）
# POST /admin-api/ops/account/{oaAccountId}/collector-bind/test-connection
```

### 10.4 采集后阈值/通知（可选）

1. M8 配置 FANS/WORK 阈值  
2. 执行统一任务 SUCCESS/PARTIAL  
3. 查 `sys_notification_event` / 通知中心是否出现 ADR-069 事件类型  

---

## 11. 迁移 Checklist

### 11.1 配置与密钥

- [ ] `COLLECTOR_BASE_URL` / `COLLECTOR_API_TOKEN` 与 Collector `API_TOKEN` 成对配置并记录轮换流程
- [ ] `OA_AES_KEY` 生产独立，与测试环境分离
- [ ] Beta `ops-test-remote.env` 不入库；CI 使用 Secret 注入
- [ ] 确认 `oa.unified-collector.stub=false`（真实采集环境）

### 11.2 数据与 Flyway

- [ ] `shenyu-ops` Flyway 与 `football-module-ops-server` JAR 版本一致
- [ ] V110 bind · V136 external · V167/V175 unified task 等已应用
- [ ] `shenyu-system` OPS 菜单 seed（6100+）与权限码与前端路由一致

### 11.3 功能冒烟

- [ ] M4 采集 Tab：bind + test-connection + QR（支持平台见 API-M10 §3.6）
- [ ] `ensure-unified` / `ensure-external-unified` + run + log PARTIAL/SUCCESS 语义
- [ ] M7 外部账号 list + works 抽屉账号名来自 `oa_external_account.display_name`
- [ ] M1 账号分析合并 M10 数据（ADR-049）
- [ ] ADR-056：UserSelect / 预警 creator 用户 id 为 system_users.id

### 11.4 代码仓

- [ ] 检出 `football-backend-saas`（ops 分支）+ `football-front` + `unify-collector-api`
- [ ] Gateway 路由 `ops-server` 与 Nacos 注册名一致（ADR-058）

---

## 12. 已知限制

| 项 | 说明 |
|----|------|
| ADR-060 stub | 部分 collect 子域曾 OOS Accept；统一任务/collect_enabled 已 carve-out，以 ADR-061/068 为准 |
| Channel-D 平台 | 视频号 external 全链路 stub；抖音 user-videos 待 collector P2（ADR-068） |
| 关键词 | 快手 keyword search collector 未就绪；公众号关键词依赖 search-account |
| M8 INTERNAL 平台 Tab | 已退役；内部凭证仅 M4（ADR-047） |
| 路由别名 | Football shell 下部分历史路径（如 `/ops/internal/internal-account`）与 `ux-routes.ts` 主路径并存；以菜单 seed + `ux-routes.ts` 为准 |
| LLM 账号分析 | Spec 未定义；监测分析 = 阈值 + 聚合统计 + ADR-069 通知 |

---

## 13. 交叉引用

| 类型 | 文档 |
|------|------|
| PRD | [PRD-M4](../product/PRD-M4-账号管理.md) · [PRD-M7](../product/PRD-M7-作品监测.md) · [PRD-M8](../product/PRD-M8-配置管理.md) · [PRD-M10](../product/PRD-M10-数据采集.md) · [PRD-M1](../product/PRD-M1-运营管理.md) |
| UX | [UX-M4](../product/UX-M4-账号管理.md) · [UX-M7](../product/UX-M7-作品监测.md) · [UX-M8](../product/UX-M8-配置管理.md) · [UX-M10](../product/UX-M10-数据采集.md) · [UX-OPS 页面索引](../product/UX-OPS-页面原型索引.md) |
| 部署 | [OPS-DEV-DEPLOY-GUIDE](../delivery/OPS-DEV-DEPLOY-GUIDE.md) · [OPS-TEST-DB](../delivery/OPS-TEST-DB.md) |
| 切片 | [M10-EXTERNAL-四平台竞品采集-SLICE](../delivery/M10-EXTERNAL-四平台竞品采集-SLICE.md) |
| ADR | [047](../adr/ADR-047-M4-平台账号凭证SSOT与Collector映射.md) · [052](../adr/ADR-052-Ops外部竞品四平台采集通道.md) · [061](../adr/ADR-061-租户级统一采集任务.md) · [068](../adr/ADR-068-M10-统一外部数据采集任务.md) · [069](../adr/ADR-069-采集完成阈值预警触发.md) · [056](../adr/ADR-056-Football用户身份SSOT.md) |

---

## 附录 A：代码入口索引

> 路径均相对 monorepo 根目录 `wd/`。Java 包根：`football.module.ops`。前端根：`football-front/apps/web-ele/src/views/ops/`。

### A.1 模块与配置

| 项 | 路径 |
|----|------|
| OPS 后端模块 | `football-backend-saas/football-module-ops/`（可运行模块：`football-module-ops-server`） |
| 启动类 | `.../OpsServerApplication.java` |
| Collector Spring 属性 | `.../config/UnifiedCollectorProperties.java` |
| 前端 OPS 视图根 | `football-front/apps/web-ele/src/views/ops/` |
| 前端 API 封装 | `football-front/apps/web-ele/src/api/ops/`（`collect.ts` · `monitor.ts` · `collector-bind.ts` · `account-analysis.ts`） |
| 路由烟雾 SSOT | `football-front/apps/web-ele/tests/ux-routes.ts` |
| 隐藏/详情路由 | `football-front/apps/web-ele/src/router/routes/modules/ops.ts` |

### A.2 M4 平台账号（内部账号 · Channel-A 凭证）

| 层 | 类 / 文件 |
|----|-----------|
| Controller | `controller/account/PlatformAccountController.java` |
| Collector bind / 扫码 | `controller/account/CollectorAccountBindController.java` |
| 批量 bind | `controller/collect/CollectorBatchBindController.java` |
| Service | `service/account/PlatformAccountServiceImpl.java` · `PlatformAccountSyncServiceImpl.java` |
| Bind 适配 | `service/collect/unified/UnifiedCollectorAdapter.java` |
| Collector HTTP（Channel-A） | `service/collect/unified/UnifiedCollectorApiClient.java` · `UnifiedCollectorProbeClient.java` · `CollectorQrLoginService.java` |
| 分平台 sync | `service/collect/unified/*SyncService.java`（抖音/快手/小红书/公众号/视频号等） |
| DO / Mapper | `dal/dataobject/account/*` · `dal/mysql/account/*` |
| **Vue** | `internal/InternalAccountManage.vue` · `internal/PlatformAccountDetail.vue` · `internal/PlatformAccountCollectTab.vue` |

### A.3 M8 外部账号 · 关键词（Channel-D 配置）

| 层 | 类 / 文件 |
|----|-----------|
| Controller | `controller/config/ExternalCollectConfigController.java`（账号 CRUD 继承 `AbstractCollectConfigController`；关键词 `/keyword/*`） |
| 外部账号配置 Service | `service/config/CollectConfigServiceImpl.java` |
| 关键词 Service | `service/config/KeywordConfigServiceImpl.java` |
| DO / Mapper | `dal/dataobject/config/KeywordConfigDO.java` · `dal/mysql/config/KeywordConfigMapper.java` |
| 租户运营凭账号 | `service/collect/external/TenantCollectorCredentialResolver.java` · `dal/dataobject/collect/TenantCollectorCredentialDO.java` |
| **Vue** | `config/ExternalCollectConfig.vue` ·（阈值/AI 同目录 `ThresholdConfig.vue` · `AiModelConfig.vue` · `AiPromptConfig.vue`） |

> 产品域「ExternalKeyword」在代码中为 **KeywordConfig**（表 `oa_config_keyword`），无 `ExternalKeyword*` 类名。

### A.4 M10 采集任务与调度

| 层 | 类 / 文件 |
|----|-----------|
| 任务 API | `controller/collect/CollectTaskController.java` · `CollectLogController.java` |
| 任务 CRUD / ensure | `service/collect/CollectTaskServiceImpl.java` |
| 内部统一任务 | `service/collect/UnifiedCollectTaskServiceImpl.java` |
| 外部统一任务 | `service/collect/ExternalUnifiedCollectTaskServiceImpl.java` |
| Channel-A 执行 | `service/collect/UnifiedCollectRunService.java` · `ChannelAAccountCollectExecutor.java` |
| Channel-D 执行 | `service/collect/ExternalCollectRunService.java` · `service/collect/external/ExternalAccountCollectExecutor.java` · `ExternalCollectorApiClient.java` |
| 定时扫描 | `service/collect/CollectCronScheduler.java` |
| 采集后阈值 | `service/threshold/CollectThresholdTriggerService.java` · `ThresholdJudgeService.java` |
| M1 读 M10 桥接 | `service/collect/display/CollectedDataQueryServiceImpl.java` |
| **Vue** | `collect/task.vue` · `collect/task-edit.vue` · `collect/log.vue` · `collect/log-detail.vue` |

### A.5 M7 作品监测（读 `oa_external_*`）

| 层 | 类 / 文件 |
|----|-----------|
| Controller | `controller/monitor/MonitorController.java` |
| Service | `service/monitor/MonitorServiceImpl.java` |
| 外部账号快照 | `dal/dataobject/monitor/ExternalAccountDO.java` · `dal/mysql/monitor/ExternalAccountMapper.java` |
| **Vue**（路由见 `ux-routes.ts` M7） | `account/ExternalAccountAnalysis.vue` · `content/HotWorksAnalysis.vue` · `content/LowScoreAnalysis.vue` · `account/HighFansAccountAnalysis.vue` · `account/LowFansAccountAnalysis.vue` · `content/IPThemeData.vue` |

### A.6 M1 内部账号分析（只读采集结果）

| 层 | 类 / 文件 |
|----|-----------|
| Controller | `controller/operations/AccountAnalysisController.java` |
| Service | `service/operations/AccountAnalysisServiceImpl.java`（依赖 `CollectedDataQueryService`） |
| **Vue** | `operations/AccountAnalysis.vue` · 详情 `analysis/AccountAnalysisDetail.vue` |

### A.7 unify-collector-api 与脚本

| 项 | 路径 |
|----|------|
| Python 服务根 | `unify-collector-api/`（FastAPI；本地默认 `:8000`） |
| 启动 / 停止 | `scripts/start-collector.ps1` · `scripts/stop-collector.ps1` |
| 远程联调 env 模板 | `scripts/integration-config/ops-test-remote.env.example`（`COLLECTOR_BASE_URL` / `COLLECTOR_API_TOKEN` 与 Collector `API_TOKEN` 成对） |
| OPS 一键联调 | `scripts/start-ops-dev.ps1` |

临时探针脚本在 `scripts/_tmp/`（**勿**提交密钥；勿作为 SSOT）。

---

*文档维护：变更 PRD/API/ADR 或代码包结构时同步更新 §4–§9、附录 A 与 Checklist。*
