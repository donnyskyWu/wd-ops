# SPEC：工作任务 — 赛事登记与任务管理（外系统实现包）

> **版本**：v1.0 | 2026-10-21  
> **范围**：仅 **赛事（competition）驱动的任务登记 + 任务管理（查询/矩阵/统计）**；供 **其他系统** 按同一业务语义复刻，**不**绑定 OPS 全量 M2 内容生产链路。  
> **SSOT 对照**（完整 OPS 行为）：[`PRD-M2-工作任务管理.md`](../product/PRD-M2-工作任务管理.md) · [`API-M2-工作任务管理.md`](./API-M2-工作任务管理.md) · [`UX-M2-内容生产.md`](../product/UX-M2-内容生产.md) §1.1 P-M2-016  
> **运行时参照**：`football-module-ops` · `WorkTaskController` · `MatchController` / `MatchProxyService` · 前端 `football-front/apps/web-ele/src/views/ops/production/work-task/*` · `#/api/ops/workTask.ts`  
> **用户身份**：[`ADR-056`](../adr/ADR-056-Football用户身份SSOT.md)

---

## 0. 两种实现档位

| 档位 | 目标 | 登记确认 | 任务管理视图 |
|------|------|----------|--------------|
| **A · 外系统 MVP（推荐）** | 独立系统只复刻「按赛登记 + 矩阵统计」 | `sheet.status` → `CONFIRMED`，**不**生成 `oa_task`、**不**写内容 | 矩阵 / summary 仅读 **登记行**（`oa_work_task_assignment`） |
| **B · OPS API 对齐** | 直连现网 `/admin-api/ops/work-task/**` | 调用 `POST …/confirm`（会触发 SOP 全节点 task + 内容草稿等，见 §8） | 可用 `matrix` / `execution`；外系统 UI 应 **隐藏** 与 SOP/内容相关的入口 |

下文 **产品与技术默认按档位 A** 描述；档位 B 在 §4、§7 标注「OPS 现网」差异。

---

## 1. 产品需求

### 1.1 一句话

IP 组长按 **工作日期 + IP 组**，在表格中为 **多场赛事 × 作者 × 营销计划** 登记工作任务；保存草稿或确认后，管理者按 **日期区间** 在矩阵中查看各作者在各场赛上的登记分布与汇总统计。

### 1.2 范围（In Scope）

- 赛事数据来自 **外部/内部赛事服务**（`competitionId` = 外部 `scheduleId` 快照落库）。
- Tab **任务登记**：10 行默认可编辑表、赛事多选、作者/营销计划/直播/销售平台/发布账号（可选）。
- Tab **任务管理**：固定列（赛事项）+ 动态作者列；顶栏 **summary** 统计。
- Tab **任务执行情况**（档位 A **简化**）：按 **登记行** 列表筛选（档位 B 可对接 OPS `GET /execution` 的 **SOP 节点** 粒度）。
- 租户隔离、IP 组数据范围、字典枚举、登记行唯一性（同作者同日复赛不可跨行重复）。

### 1.3 范围外（Out of Scope · 本包 **不要求** 外系统实现）

| 排除项 | 说明 |
|--------|------|
| **SOP 模板 / 全节点 `oa_task` 生成** | ADR-074 confirm 路径；见 §8 |
| **内容生产** | `oa_production_content` 自动 DRAFT、审核、发布（ADR-077） |
| **竞彩 / football-scheme / jingcai 异步生成** | confirm afterCommit；与 [`DEV-GUIDE-OPS-内容编辑-AI内容生成与竞彩接入.md`](./DEV-GUIDE-OPS-内容编辑-AI内容生成与竞彩接入.md) 同源，**本包不接入** |
| **我的任务 / 任务执行页 / 工作说明 / 内容审核门禁** | ADR-079/080 |
| **确认后钉钉/站内 `TASK_PENDING`** | ADR-078 |
| **赛后红黑 AI Job**（依赖内容正文） | ADR-072；档位 A 可省略或改为 **手工红黑** |
| **赛事池 `oa_work_task_match_pool*`** | ADR-073 曾在 V185 引入；现网 greenfield **V189 已 DROP**；外系统 **默认自由选赛**（与当前 OPS 登记页文案一致：「无竞彩数据时可手动选择赛事」） |
| **计划管理 `oa_content_plan`** | FR-M2-009 |

### 1.4 角色（Personas）

| 角色 | 登记 Tab | 管理/统计 Tab | 数据范围 |
|------|----------|---------------|----------|
| 系统管理员 / 运营管理者 | ✅ | ✅ | 租户内全部 IP 组 |
| **IP 组长**（`leader_user_id` / `ip_group_leader`） | ✅ | ✅ | **仅任组长的 IP 组** |
| 运营执行人 | ❌ | 👁 只读（可选） | 所属 IP 组 |
| 其他 | ❌ | ❌ | — |

**权限（与 OPS 菜单 seed 对齐，可映射为本系统 RBAC）**

| 权限码 | 用途 |
|--------|------|
| `ops:work-task:list` | 进入页面 |
| `ops:work-task:register` | Tab 登记写操作 + `get-or-create` / `save` / 档位 A 确认 |
| `ops:work-task:manage` | Tab 矩阵 / summary / 执行情况读 |

### 1.5 功能需求（FR）与验收（AC）

| ID | 需求 | 验收要点 |
|----|------|----------|
| **FR-WT-EXT-01** | 按 IP 组 + 工作日期打开/创建登记批次 | 每组每日最多 1 张 sheet（唯一键）；默认 **10 行** `row_no` 1~10 |
| **FR-WT-EXT-02** | 行内 **多赛事** 登记 | `competition_ids_json` ≥1 项；冗余首场写入 `competition_id` / `competition_name` / `league_name` / `match_time` |
| **FR-WT-EXT-03** | 保存草稿 | `sheet.status=DRAFT`；全量 rows 覆盖保存；**不**产生下游任务 |
| **FR-WT-EXT-04** | 确认登记（档位 A） | 选中行校验通过后 `CONFIRMED` + `confirmed_at`；行只读；**不**调用 SOP |
| **FR-WT-EXT-05** | 撤回（档位 A） | 已确认且无「外系统定义的下游锁定」时回到可编辑；OPS 对齐时见 **AC-OPS-withdraw** |
| **FR-WT-EXT-06** | 任务管理矩阵 | 仅 **已确认** 登记；列头 `{authorName}【{ipGroupName}-{leaderDisplayName}】` |
| **FR-WT-EXT-07** | 区间统计 | `totalMatchRows`、按作者计数、营销计划分布、红黑计数（若启用） |
| **FR-WT-EXT-08** | 赛事选择器 | 按日期分页查赛；`competitionId` 存 scheduleId 字符串 |

**AC（档位 A · P0）**

- **AC-01**：非组长且无 register 权限 → 403 或登记 Tab 空态「您不是 IP 组长，无法登记任务」。
- **AC-02**：同一 `[work_date, author_id]` 下，同一 `competition_id` **不可**出现在两个登记行 → 业务码 **1502**。
- **AC-03**：`author_id` 须属于 sheet 对应 IP 组 anchors → **1501**。
- **AC-04**：`session_no` 为 sheet 内 **3 位序号** `001`…，**不是**竞彩编号。
- **AC-05**：矩阵 `headerLabel` 与登记页作者列一致（Q5 规则）。
- **AC-06**：跨租户访问 IP 组/登记 → **1504**。
- **AC-07**：枚举字段 `@InDict` 非法值 → **1503**（营销计划、销售平台、sheet 状态、红黑）。

**AC-OPS-withdraw（仅档位 B）**：关联 `oa_task` 存在 `IN_PROGRESS` / `COMPLETED` → **1502** 禁止 withdraw。

### 1.6 术语（Glossary）

| 术语 | 含义 |
|------|------|
| **competitionId / scheduleId** | 外部赛事主键；登记与矩阵 **统一用字符串** 存储 |
| **sheet** | `oa_work_task_sheet`，IP 组 × 工作日的登记批次 |
| **assignment / 登记行** | `oa_work_task_assignment` |
| **author_id** | 内容作者 `author_user.id`（≠ 执行人） |
| **assignee_id（登记行）** | Football `system_users.id`；**可选审计**；ADR-074 后 **不**驱动 OPS task 执行人 |
| **registrar_user_id** | 登记人 Football user id |
| **marketing_plan** | 字典 `dict_marketing_plan_type` |
| **execution_group_id** | 合并执行组（OPS ADR-075；档位 A **可省略**） |

### 1.7 状态机

**Sheet（`dict_work_task_sheet_status`）**

```mermaid
stateDiagram-v2
    [*] --> DRAFT: get-or-create
    DRAFT --> DRAFT: save
    DRAFT --> CONFIRMED: confirm（档位 A：仅状态）
    CONFIRMED --> DRAFT: withdraw（档位 A/B 规则不同）
    CONFIRMED --> CONFIRMED: 矩阵只读展示
```

**登记行红黑（`dict_win_prediction` · 可选）**

- 登记期：`UNKNOWN`（UI 展示「—」）。
- 档位 A：可仅支持 `POST …/refresh-win-prediction` **人工**改判（`MANUAL`）。
- OPS 完整版：赛后 Job + AI 读 **内容正文**（本包排除）。

---

## 2. 技术设计

### 2.1 表结构（Flyway SSOT：V181+）

**库**：业务库 `shenyu-ops`（或外系统等价库）。**全表含 `tenant_id`**。

| 版本 | 内容 |
|------|------|
| **V181** | `oa_work_task_sheet`、`oa_work_task_assignment`；`oa_task.work_task_assignment_id` |
| **V192** | `competition_ids_json`；`oa_work_task_assignment_task`；`oa_task.competition_ids_json`；Drop 旧唯一键 `uk_work_task_assignment_unique` |
| **V194** | `execution_group_id` + 索引 |
| **V205** | `publish_account_id` → `oa_account.id` |
| **V185–V189** | 赛事池曾存在后 **DROP** — 外系统 **勿依赖** pool 表 |

#### `oa_work_task_sheet`

| 字段 | 类型 | 说明 |
|------|------|------|
| id | BIGINT PK | |
| tenant_id | BIGINT | 租户 |
| ip_group_id | BIGINT | 登记 IP 组 |
| work_date | DATE | 工作日期 |
| status | VARCHAR(32) | `DRAFT` / `CONFIRMED` |
| registrar_user_id | BIGINT | Football user；写入前 `resolveStorableUserId` |
| confirmed_at | TIMESTAMP | 确认时间 |
| remark | VARCHAR(500) | 可选 |
| creator / create_time / updater / update_time / deleted | | 标准审计 |

**唯一**：`(tenant_id, ip_group_id, work_date, deleted)`

#### `oa_work_task_assignment`

| 字段 | 类型 | 说明 |
|------|------|------|
| id | BIGINT PK | |
| tenant_id | BIGINT | |
| sheet_id | BIGINT FK | |
| row_no | INT | 1~N |
| competition_ids_json | JSON | `[{competitionId, competitionName, leagueName, matchTime}, …]` |
| competition_id | VARCHAR(64) | 首场冗余 |
| competition_name | VARCHAR(200) | |
| session_no | VARCHAR(16) | `001`… |
| league_name | VARCHAR(100) | |
| match_time | TIMESTAMP | |
| author_id | BIGINT | `author_user.id` |
| assignee_id | BIGINT | 可选；ADR-056 |
| publish_account_id | BIGINT | V205；可选 |
| execution_group_id | BIGINT | V194；合并组；**档位 A 可空** |
| work_date | DATE | 行级日期（唯一性校验参与） |
| marketing_plan | VARCHAR(32) | |
| is_live | TINYINT | 0/1 |
| live_time | TIME | is_live=1 时建议必填 |
| sales_platform | VARCHAR(32) | 多选时 OPS 前端以约定分隔存储，外系统需与字典一致 |
| win_prediction | VARCHAR(32) | 默认 `UNKNOWN` |
| win_prediction_source | VARCHAR(16) | `JOB` / `MANUAL` |
| win_prediction_at | TIMESTAMP | |
| generated_task_id | BIGINT | **废弃**；改用 junction 表 |

#### `oa_work_task_assignment_task`（**档位 B / OPS 专用**）

登记行 ↔ 生成的 `oa_task.id` 多对多。档位 A **可不建表**。

### 2.2 ER 图（档位 A 核心）

```mermaid
erDiagram
    oa_ip_group ||--o{ oa_work_task_sheet : "ip_group_id"
    oa_work_task_sheet ||--|{ oa_work_task_assignment : "sheet_id"
    oa_ip_group ||--o{ oa_ip_group_anchor_rel : anchors
    author_user ||--o{ oa_work_task_assignment : "author_id"
    oa_account |o--o| oa_work_task_assignment : "publish_account_id"

    oa_work_task_sheet {
        bigint id PK
        bigint tenant_id
        bigint ip_group_id
        date work_date
        varchar status
        bigint registrar_user_id
    }

    oa_work_task_assignment {
        bigint id PK
        bigint tenant_id
        bigint sheet_id FK
        json competition_ids_json
        varchar competition_id
        bigint author_id
        bigint assignee_id
        bigint publish_account_id
        bigint execution_group_id
        varchar marketing_plan
        varchar win_prediction
    }
```

### 2.3 ADR-056 用户字段

| 字段 | 存储 ID | 写入 | 回显 |
|------|---------|------|------|
| `registrar_user_id` | `system_users.id` | `FootballSystemUserValidator.resolveStorableUserId` | `resolvePresentableUserId` |
| `assignee_id` | 同上 | 可选；校验 IP 组成员/组长 **1501** | UserSelect JSON **字符串**（snowflake 精度） |
| `configured_by_user_id`（若恢复赛事池） | 同上 | — | — |

**禁止**：新写入将 UserSelect id 归一化为 wd master id。

### 2.4 业务规则（赛事登记切片）

| 规则 | 说明 | 档位 A | 档位 B（OPS） |
|------|------|--------|---------------|
| 行内多赛 | `competitions` / `competition_ids_json` 优先 | ✅ | ✅ |
| 跨行复赛 | 同 `work_date` + `author_id` 下 competitionId 唯一 | ✅ | ✅ |
| 作者 ∈ IP 组 | anchors 校验 | ✅ | ✅ |
| 确认粒度 | — | 全 sheet 或行级锁定（自定）；**推荐**行级选中确认 UX 对齐 OPS | `assignmentIds[]` **必填** |
| **合并执行** | 同作者 + 同营销计划 | **省略** | `merge-execution` / `unmerge-execution` |
| **矩阵行来源** | — | 已确认 assignment 展开每场一行 | 同左；历史 ADR-073 pool SSOT **已废弃** |
| confirm 副作用 | — | **无** task/内容 | SOP 全节点 + DRAFT 内容 + jingcai + 通知 |

### 2.5 错误码

| 码 | 场景 |
|----|------|
| 1500 | 通用业务失败 |
| 1501 | IP 组/作者/账号不存在或不在组内 |
| 1502 | 复赛、withdraw 门禁、OPS 无启用 SOP 等 |
| 1503 | 字典枚举非法 |
| 1504 | 租户隔离 |

### 2.6 依赖 API（非 work-task）

| 方法 | 路径 | 用途 |
|------|------|------|
| GET | `/admin-api/ops/ip-group/led` | 组长 IP 组列表 |
| GET | `/admin-api/ops/ip-group/{id}/anchors` | 作者下拉 |
| GET | `/admin-api/ops/account/simple-list`（或项目内 AccountSelect 等价） | 发布账号 |
| GET | `/admin-api/ops/user/simple-list` | UserSelect |

---

## 3. 外部赛事数据 API（集成方）

OPS **不**让浏览器直连外部域名；统一经 **`MatchController`** 暴露平台契约，后端 **`MatchProxyService`** 转发 **match-server**（配置 `oa.match.internal-base-url`，默认 `http://127.0.0.1:48088`）。

> 历史文档中的 `https://h5.shenyu.com/app-api/match` 为 ADR-059 之前外部基址；现网实现以 **内部 match-server** 为准（见 `MatchProxyService.java` 注释）。

### 3.1 平台契约（前端 / 网关）

**基路径**：`/admin-api/ops/match`  
**网关**：与 OPS 一致，`/admin-api/ops/**` 路由至 `football-module-ops-server`（见 [`gateway-ops-routes.md`](../deploy/ops-greenfield-production/config/gateway-ops-routes.md)）。

#### GET `/admin-api/ops/match/list`

| 参数 | 类型 | 说明 |
|------|------|------|
| date | String | `yyyy-MM-dd`，默认当天 |
| pageNo | Integer | 默认 1 |
| pageSize | Integer | 默认 20，最大 **200** |
| leagueId / sclassId | String | 联赛过滤 |
| teamKeyword | String | 主客队模糊 |
| lotteryType | String | **兼容保留**；现网 list 实现固定 **竞彩 jc 未开赛** |

**响应**：`CommonResult<PageResult<MatchVO>>`

| MatchVO 字段 | 说明 |
|--------------|------|
| scheduleId | **写入 `competitionId`** |
| displayName | `{联赛}-{主队} VS {客队}-{时间}` |
| sClassId / sClassName | 联赛 |
| homeTeamName / guestTeamName | |
| matchTime | `yyyy-MM-dd HH:mm` |
| matchTimeRaw | epoch ms |
| lotteryType | 现网 `jc` |

**上游（match-server · OPS 转发）**

```
GET {internal-base-url}/admin-api/match/jc-match/list-by-date
  ?date={yyyy-MM-dd}&dataType=1&sportType=1&teamName={optional}
```

OPS 侧 **内存分页** + 联赛过滤后返回。

#### GET `/admin-api/ops/match/leagues`

**上游**：

```
GET {internal-base-url}/app-api/match/filter/competitions/flat?tab=schedule
```

响应联赛项：`id`←`sclassId`，`name`←`nameZh` 等。

#### GET 赛果（OPS 红黑 Job 用 · 本包可选）

**不经过** `/ops/match` 公开 list；`MatchProxyService.getFinishedMatchResult` 内部调用：

```
GET {internal-base-url}/app-api/match/detail?scheduleId={id}
```

`matchState=8` 且比分齐全时返回 `HOME_WIN` / `DRAW` / `AWAY_WIN`。

### 3.2 与竞彩 / football-scheme / data-match 的关系

| 能力 | 路径/模块 | 本包 |
|------|-----------|------|
| 登记选赛 | `/admin-api/ops/match/list` | **必需** |
| 内容竞彩玩法区 | `football-scheme` / `OpsMatchSchemePanel` / 内容 API | **排除** |
| confirm 后 jingcai AI | `AiContentService` afterCommit | **排除** |
| data-match 落库 | match-server 自身 | 集成方只需 **scheduleId** 快照进 JSON |

集成方若无 match-server：需自建 **等价 list/detail** 接口，保证 `scheduleId`、队名、联赛、开赛时间与 OPS `MatchVO` 语义一致。

---

## 4. 内部 REST API（最小切片 + OPS 对照）

**基路径**：`/admin-api/ops/work-task`  
**Controller**：`football.module.ops.controller.worktask.WorkTaskController`  
**前端封装**：`#/api/ops/workTask.ts`（相对路径 `/ops/work-task/**`）

### 4.1 登记

#### GET `/sheet/get-or-create`

| Query | 必填 |
|-------|------|
| ipGroupId | ✅ |
| workDate | ✅ ISO date |

**响应 `WorkTaskSheetVO`**：`id`, `ipGroupId`, `workDate`, `status`, `rows[]`（默认 10 行）、`confirmedAt`, `remark`, `generatedTaskCount`（档位 B）

#### PUT `/sheet/save`

**Body `WorkTaskSheetSaveReq`**：`sheetId`, `remark?`, `rows[]`

**行 `WorkTaskAssignmentSaveReq`**：

| 字段 | 必填 | 说明 |
|------|------|------|
| rowNo | ✅ | |
| competitions / competitionIdsJson | ✅ | ≥1 场 |
| authorId | ✅ | |
| assigneeId | — | 字符串 user id |
| publishAccountId | — | |
| workDate | ✅ | |
| marketingPlan | ✅ | |
| isLive | ✅ | |
| liveTime | △ | isLive=1 |
| salesPlatform | ✅ | |

#### POST `/sheet/confirm` · POST `/sheet/withdraw`

**Body**：`{ "sheetId": number, "assignmentIds": number[] }` — `assignmentIds` **非空**。

| 接口 | 档位 A 建议 | OPS 现网 |
|------|-------------|----------|
| confirm | **勿调用**；自实现状态锁定 | 生成 SOP tasks + 内容 + 异步 jingcai |
| withdraw | 自实现行解锁 | 取消 task + 删 DRAFT 内容 |

#### POST `/sheet/merge-execution` · `/sheet/unmerge-execution`

**档位 A：省略**。OPS：合并组 confirm 共享一套 task（ADR-075）。

### 4.2 任务管理与统计

#### GET `/matrix`

| Query | 说明 |
|-------|------|
| workDate | 单日（与区间二选一） |
| dateFrom / dateTo | 区间 |
| ipGroupIds | 多选 |

**响应 `WorkTaskMatrixVO`**：`authorColumns[]`（`columnKey`, `headerLabel`, …）、`rows[]`（`cells`  keyed by `columnKey`）。

#### GET `/matrix/summary`

同 query；**响应** `totalTasks`, `totalMatchRows`, `livePublicCount`, `paidSalesCount`, `redCount`, `blackCount`, `unknownCount`, `authorStats[]`。

> 档位 A：`totalTasks` 可定义为 **已确认登记单元格数**，不必等于 `oa_task` 数。

#### GET `/execution`

筛选：`competitionId`, `marketingPlan`, `dateFrom`, `dateTo`, `ipGroupIds`。

**响应** `WorkTaskExecutionRowVO[]`：`nodeName`, `taskId`, `assigneeName`, `status` … — **SOP 节点粒度**。

**档位 A**：改用自研「登记行执行情况」API，或仅展示 matrix 不实现本接口。

#### POST `/assignment/{id}/refresh-win-prediction`

人工红黑；OPS 写 `win_prediction_source=MANUAL`。**可选**。

### 4.3 响应示例（save 行赛事 JSON）

```json
{
  "competitionIdsJson": [
    {
      "competitionId": "1234567890",
      "competitionName": "阿森纳 VS 切尔西",
      "leagueName": "英超",
      "matchTime": "2026-08-14 01:00:00"
    }
  ]
}
```

---

## 5. UI / UX 规格

**路由（OPS）**：`#/ops/production/work-task`（菜单 6194 · 组件 `ops/production/work-task/index.vue`）

### 5.1 Tab 结构

| Tab name | 标签 | 组件 |
|----------|------|------|
| register | 任务登记 | `index.vue` 内表格 |
| execution | 任务执行情况 | `WorkTaskExecutionPanel.vue` |
| matrix | 任务管理 | `WorkTaskMatrixTable.vue` + summary |

### 5.2 线框 A — 任务登记

```
+------------------------------------------------------------------+
| [任务登记] [任务执行情况] [任务管理]                              |
+------------------------------------------------------------------+
| IP组 [IpGroupTreeSelect led▼]  工作日期 [____]  [查询]            |
+------------------------------------------------------------------+
| □ | 场次/状态 | 日期 | 赛事(链接) | 作者▼ | 执行人(UserSelect)   |
|   |           |      |            |       | 营销计划 | 直播 | …  |
| □ | 001 草稿  |      | [选赛]     |       | ...                  |
+------------------------------------------------------------------+
| [合并执行] [取消合并] [保存草稿] [确认登记] [撤回]  状态: DRAFT    |
+------------------------------------------------------------------+
| MatchSelectDialog ← GET /ops/match/list?date=                     |
+------------------------------------------------------------------+
```

**字段**：与 PRD §5.2 一致；**发布账号** `AccountSelect`；销售平台 **多选** `dict_sales_platform`；红黑只读「—」直到有判定。

**行选规则（OPS UI）**：保存/确认/撤回/合并均针对 **勾选行**；合并要求 ≥2 行、同作者、同营销计划、已选赛、未确认。

### 5.3 线框 B — 任务执行情况

**OPS**：筛选区（赛事 / 营销计划 / 日期 / IP 组）→ 表格列：日期、场次、赛事、营销计划、作者、**发布账号**、**节点**、执行人、**状态**、操作「执行」→ 跳转 `/ops/production/task/execute`。

**档位 A 简化**：去掉节点/执行/状态/taskId；列为登记快照 + 确认时间；操作仅为「查看登记详情」。

### 5.4 线框 C — 任务管理（矩阵）

```
+------------------------------------------------------------------+
| 日期范围 [________]  IP组 [多选▼]  [查询]                          |
+------------------------------------------------------------------+
| 总任务 | 赛事行 | 直播公推 | 付费销售 | 红 | 黑 | 待判定          |
+------------------------------------------------------------------+
| 固定列: 日期 | 场次 | 赛事 | 比赛名称 | 时间 || 作者A【组-组长】×4子列 |
|         营销计划 | 直播时间 | 销售平台 | 红黑 | ...                |
+------------------------------------------------------------------+
| 分页 Pagination                                                   |
+------------------------------------------------------------------+
```

**样式 SSOT**：表头蓝底 `#1e4fa1`；场次红色 `#F56C6C`；营销计划 Badge 色见 PRD §5.4。

**选择器**

| 控件 | 数据源 |
|------|--------|
| IpGroupTreeSelect `scope=led` | `/ops/ip-group/led` |
| 作者 el-select | `/ops/ip-group/{id}/anchors` |
| UserSelect | Football 用户 API + `ipGroupId` |
| MatchSelectDialog | `/ops/match/list` + `/leagues` |
| AccountSelect | 账号 simple-list + ipGroupId |
| DictSelect | `dict_marketing_plan_type`, `dict_sales_platform`, `dict_work_task_sheet_status`, `dict_win_prediction` |

---

## 6. 外系统迁移清单

### 6.1 数据库

- [ ] 执行 **V181** sheet + assignment（或等价 DDL）
- [ ] 执行 **V192** `competition_ids_json`（外系统 MVP **可不建** `oa_work_task_assignment_task`）
- [ ] 按需 **V194** `execution_group_id`（合并执行）
- [ ] 按需 **V205** `publish_account_id`
- [ ] shenyu-system：**V183 字典** + 菜单 6194–6196（或映射为本系统权限）
- [ ] **不要**依赖 V185 赛事池（V189 已删）

### 6.2 后端

- [ ] 租户拦截 + `tenant_id` 全表
- [ ] ADR-056 用户写入/回显
- [ ] sheet get-or-create / save 校验（1501/1502/1503/1504）
- [ ] matrix + summary 只读查询（CONFIRMED）
- [ ] Match 代理或等价赛事服务
- [ ] 档位 B 额外：对接 confirm/withdraw/execution **并接受 SOP 副作用**

### 6.3 前端

- [ ] 三 Tab 路由与 OPS 对齐或裁剪 execution
- [ ] `workTask.ts` 类型与 `parseJsonPreserveLongIds` 用户 id 处理
- [ ] 矩阵组件 `WorkTaskMatrixTable.vue` 列合并（日期 rowspan）

### 6.4 联调冒烟

- [ ] 组长登录 → led IP 组 → get-or-create 10 行
- [ ] 选赛保存 → 矩阵可见
- [ ] 复赛同一作者 → 1502
- [ ] 非组长 register → 403 / 空态

### 6.5 配置项（OPS 参考）

```yaml
oa:
  match:
    internal-base-url: http://127.0.0.1:48088   # match-server
```

勿在文档或仓库提交 **headers 鉴权密钥**；生产通过环境变量注入。

---

## 7. 与 SSOT 文档差异（外系统应省略什么）

| SSOT 章节 | 完整 OPS | 本包 |
|-----------|----------|------|
| PRD FR-M2-010-5/6 | 自动草稿 + jingcai + 钉钉 | **整节省略** |
| PRD AC-M2-010-3/12~17 | SOP task / 内容 / 通知 / 执行页 | **省略** |
| API confirm §2 流程 2–10 | SOP + 内容 + jingcai + notify | 档位 A **不实现**；档位 B 调用但 UI 不引导内容 |
| API `/execution` | SOP 节点列表 | 档位 A **简化或省略** |
| merge/unmerge | ADR-075 | **可选省略** |
| ADR-072 Job + AI 提示词 | 依赖 `oa_content` | **省略**（可留人工 refresh） |
| ADR-073 赛事池 | Tab 赛事配置 | **省略**（表已 DROP） |
| `oa_sop_template.marketing_plan` | confirm 必需 | 档位 A **不需要 SOP 表** |
| 内容 `match_scheme_json` / jingcai | ADR-076/077 | **省略** |

**保留对齐**：登记字段、复赛规则、矩阵列头、summary 指标语义、赛事 ID 规则、IP 组/作者/字典、sheet 状态、权限码命名（可映射）。

---

## 8. OPS 完整 confirm/withdraw 附录（仅供档位 B）

调用 `POST /admin-api/ops/work-task/sheet/confirm` 时，现网（ADR-074/077/078）还会：

1. 按行 `marketing_plan` 解析 **启用 SOP**（无 → 1502）
2. 每 SOP 节点创建 `oa_task`，写入 `oa_work_task_assignment_task`
3. `CONTENT_GENERATION` 节点创建 **DRAFT** 内容（1:1 `task_id`）
4. afterCommit：**jingcai** 队列、**TASK_PENDING** 钉钉/站内
5. withdraw：取消 Job、**删除 DRAFT 内容**、task → `CANCELLED`

外系统若 **排除 SOP 与内容**，不应调用该 confirm，而应实现 §1.7 档位 A 状态机。

---

## 9. 源码索引

| 层 | 路径 |
|----|------|
| API | `football-module-ops-server/.../controller/worktask/WorkTaskController.java` |
| 赛事代理 | `.../controller/match/MatchController.java` · `.../service/match/MatchProxyService.java` |
| DTO/前端类型 | `football-module-ops-api/.../dto/worktask/*` · `football-front/.../api/ops/workTask.ts` |
| 页面 | `football-front/.../views/ops/production/work-task/index.vue` · `WorkTaskMatrixTable.vue` · `WorkTaskExecutionPanel.vue` |
| Schema | `docs/deploy/ops-greenfield-production/sql/01-shenyu-ops-schema.sql`（V181 段）· `prod-incremental-shenyu-ops-V192-V196.sql` |

---

## 10. 变更记录

| 版本 | 日期 | 说明 |
|------|------|------|
| v1.0 | 2026-10-21 | 首版：外系统赛事登记 + 任务管理实现包；明确排除 SOP/内容/jingcai；赛事 API 对齐 MatchProxyService 内部转发 |
