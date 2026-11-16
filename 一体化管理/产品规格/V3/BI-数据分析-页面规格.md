# BI - 数据分析 页面规格（V3 增量，17 模块，第 29~36 周）

> **模块范围**：BI-001 自助报表设计 / BI-002 多维查询下钻 / BI-003 看板订阅分享。
> **模块定性**：**补齐类**——指标管理/自定义查询已完成（✅ 不重复建设），本次仅补齐自助报表/下钻/订阅分享能力。
> **权威依据**：《IMS第三期PRD-V3.md》5.7~5.9；《BI-数据分析-API契约.md》（20 接口，1191~1197 错误码段）；《全局开发规范.md》第 4 章权威枚举、第 6 章通用组件。
> **页面清单**（4 页）：P1 自助报表设计器（Web）｜P2 报表预览与下钻（Web，含单元格穿透）｜P3 订阅与分享管理（Web + 分享落地页）｜P4 查询性能监控（Web，R1/R9）。

## 0.1 导航（走查 #17 · SSOT = 完整 PRD v2.6.13）

**侧栏路径（本模块）**  
- **数据报表** L2：报表管理 · 报表设计（+ M6 标准报表/大屏配置 见 BI0 规格）  
- **数据分析** L2：**查询工具**（QT-001 · `/ims/analysis/query-tool` · 走查 #18）· 自定义查询（BI0 P4）· **预览与下钻**（本规格 P2）· 穿透查询（DC）· 组织人效（EFF 页内 Tab）  

**边界**：M6 八张标准报表在 **数据报表**；场次链路 → **穿透查询**；作品/账号监测 → **18 / 内部分析 / 竞品分析**。  
**兼容**：`go('bi')` → 报表管理；`go('biShare')` → 报表管理；`go('biSession')` → `dc`；`go('biWorks')` → `mon`。P3 订阅 **无侧栏**；P4 性能监控 **无菜单**。
> **模块核心口径**：**长查询异步规范（V3-B6）——超时异步双态**：报表查询超 10 秒自动转异步任务（queryMode: SYNC/ASYNC 双响应结构，结果 OSS 落盘 + 钉钉/工作台通知领取）；单报表查询并发上限 10/用户（1193）；**查询性能 BR-204**：10 万行级 < 30 秒，超 30 秒强制终止提示缩小范围（1194）；**权限继承 BR-212**：行级双重过滤（创建者 ∩ 查看者），分享不突破原权限；**敏感分享审批**：含成本/利润数据的分享链接须 R4 审批（1196），有效期 7~30 天（1197）。

---

## 全局约定（本模块适用）

- 响应包裹 `{code, msg, data}`；分页 `{pageNo, pageSize}` / `{list, total, pageNo, pageSize}`；字段 camelCase（`report_no → reportNo`、`layout_config → layoutConfig`）。
- 枚举：报表状态 `BiReportStatus`（DRAFT/PUBLISHED）、查询任务 `BiAsyncTaskStatus`（RUNNING/COMPLETED/FAILED）、订阅状态（ACTIVE/PAUSED，EnableStatus 语义复用契约内联 ACTIVE/PAUSED）、分享审批 `BiShareApproval`（NOT_REQUIRED/PENDING_APPROVAL/APPROVED/REJECTED/EXPIRED；EXPIRED=分享链接过期，已回写全局规范）、订阅周期（DAILY/WEEKLY/MONTHLY）。
- 报表编号 reportNo = `BR+日期+流水`（code 样式）。
- 权限矩阵引用 PRD 5.7~5.9.5：R1/R3/R4/R9（全量，R9 成本脱敏）、R5/R6（本域数据集）、创建者本人；订阅 R1~R9（R10 不开放）；分享审批 R4。
- 金额：指标含成本/利润字段时 ¥ 前缀千分位两位小数；R9 视角成本类指标服务端脱敏。
- **异步双态 UI 总则**：所有查询入口（P1 预览、P2 报表/下钻）统一处理 queryMode 两分支——SYNC 直接渲染（展示 costMs + cacheHit 标记）；ASYNC 转"任务卡"态（§7 异步任务卡）。

---

# P1 自助报表设计器（BI-001）

## 1. 页面概述

| 项 | 内容 |
|----|------|
| 路由 | `/ims/bi/report/designer`（菜单：**数据报表 → 报表设计**；列表页 [+ 新建报表] 进入） |
| 页面级别 | 二级（设计器工作台） |
| 前置依赖 | 数据集已接入（指标库/自定义查询/V3 聚合层宽表，V3-B1 元数据驱动） |
| 权限 | 创建/编辑：R1/R3/R4/R9/R5/R6（本域数据集）；列表查看：同上 + 分享范围内用户 |
| 用户 | 财务 R3 / 运营总监 R4 / 运营 R5 / 内容 R6（本域自助分析） |

## 2. 页面布局（ASCII）

```
┌──────────────────────────────────────────────────────────────────────────┐
│ 报表设计器   [报表名称 Input][保存草稿][保存并发布]                        │
├──────────────┬───────────────────────────────────────────────────────────┤
│ ◆ 左栏       │ ◆ 中部：拖拽配置区 + 预览区                                │
│ 数据集选择    │ ┌─────────────────────────────────────────────────┐      │
│ (GET datasets)│ │ 维度/指标字段列表          │ 拖拽配置区           │      │
│ ┌──────────┐ │ │ 🔍字段搜索                 │ ┌─────┬─────────┐ │      │
│ │数据集     │ │ │ [按字段类型分组:          │ │ 行   │ 拖入维度  │ │      │
│ │Select▾   │ │ │  DIMENSION/METRIC]        │ ├─────┼─────────┤ │      │
│ │┌────────┐│ │ │ platform 抖音(维度)       │ │ 列   │ 拖入维度  │ │      │
│ ││平台▼    ││ │ │ account 账号(维度)        │ ├─────┼─────────┤ │      │
│ ││账号     ││ │ │ gmv GMV(指标·SUM)        │ │ 值   │ 拖入指标+ │ │      │
│ ││团队     ││ │ │ cost 成本(指标)           │ │      │ 聚合方式▾ │ │      │
│ ││场次     ││ │ │ ...                      │ ├─────┼─────────┤ │      │
│ │└────────┘│ │ │ [计算字段 + 自定义]        │ │ 筛选 │ 字段+条件 │ │      │
│ │行数预估:  │ │ └───────────────────────    │ └─────┴─────────┘ │      │
│ │128万行 ⚠ │ │ 图表类型: [TABLE|BAR|LINE|PIE] Radio               │      │
│ │(>10万预警)│ └─────────────────────────────────────────────────┘      │
│ └──────────┘ │ ┌─────────────────────────────────────────────────┐      │
│              │ │ 预览区（实时查询 POST /bi/report/query）          │      │
│              │ │ [查询] 耗时 856ms · 缓存命中✓(V3-B3)              │      │
│              │ │  → 超时转异步: "任务已转后台，完成后通知领取"      │      │
│              │ │ [表格/柱线饼图渲染]                              │      │
│              │ └─────────────────────────────────────────────────┘      │
├──────────────┴───────────────────────────────────────────────────────────┤
│ ◆ 报表管理列表（独立路由 /bi/report，QueryBar+表格）                       │
│ [编号|名称|数据集|版本|共享范围|状态|所有者|操作: 编辑/预览/分享/订阅/删除] │
└──────────────────────────────────────────────────────────────────────────┘
```

## 3. TypeScript 类型定义

```typescript
// ===== 枚举（契约内联） =====
type BiDatasetSource = 'METRIC_LIB' | 'CUSTOM_QUERY' | 'DWS_AGGREGATION';
type BiFieldType = 'DIMENSION' | 'METRIC';
type BiAggType = 'SUM' | 'AVG' | 'COUNT' | 'MAX' | 'MIN';
type BiChartType = 'TABLE' | 'BAR' | 'LINE' | 'PIE';
type BiShareScope = 'PRIVATE' | 'SPECIFIED' | 'ALL';

// ===== 请求 =====
interface BiReportCreateReq {
  reportName: string;
  datasetId: number;
  /** 行/列/值/筛选拖拽配置与图表定义（V3-B1 元数据驱动，新增报表零代码） */
  layoutConfig: {
    rows: Array<{ fieldKey: string }>;
    columns: Array<{ fieldKey: string }>;
    values: Array<{ fieldKey: string; aggType: BiAggType }>;
    filters: Array<{ fieldKey: string; operator: 'EQ' | 'IN' | 'RANGE'; value: unknown }>;
    chartType: BiChartType;
  };
  /** 计算字段：聚合与简单表达式（加减乘除/占比） */
  calcFields?: Array<{ fieldKey: string; fieldLabel: string; expression: string }>;
  shareScope: BiShareScope;
  specifiedUserIds?: number[];           // SPECIFIED 时必填
}

interface BiReportQueryReq {
  reportId: number;
  version?: number;
  filterOverrides?: BiReportCreateReq['layoutConfig']['filters'];   // 预览态临时筛选
  pageNo?: number;
  pageSize?: number;
}

// ===== 响应 =====
interface BiDatasetVO {
  id: number;
  datasetName: string;
  datasetSource: BiDatasetSource;
  fields: Array<{
    fieldKey: string;
    fieldLabel: string;
    fieldType: BiFieldType;
    dataType: 'STRING' | 'NUMBER' | 'DATE';
    /** 指标口径引用（BIR-R3：不允许自造口径，统一引用指标管理） */
    metricCode?: string;
  }>;
  /** 数据新鲜度（Redis 缓存 TTL 依据，V3-B3 默认 15 分钟） */
  freshnessMinutes: number;
  rowCountEstimate: number;              // 行数估计（前端性能预警）
}

interface BiReportVO {
  id: number;
  reportNo: string;                      // BR+日期+流水
  reportName: string;
  datasetId: number;
  datasetName: string;
  layoutConfig: BiReportCreateReq['layoutConfig'];
  calcFields: BiReportCreateReq['calcFields'];
  version: number;                       // 修改生成新版本，分享链接不变（BIR-R4）
  ownerUserId: number;
  ownerName: string;
  shareScope: BiShareScope;
  status: 'DRAFT' | 'PUBLISHED';
  /** 竞品资产引用联动（BR-214，引用 COMP 档案时报表侧留痕） */
  compAssetRefs?: string[];
  createdAt: string;
}

// ===== 查询双态响应（V3-B6 核心） =====
/** 同步路径（< 10 秒） */
interface BiReportQueryResp {
  queryMode: 'SYNC';
  costMs: number;                        // BR-204 监控埋点
  columns: Array<{ fieldKey: string; fieldLabel: string; dataType: string }>;
  rows: Array<Record<string, string | number | null>>;
  total: number;
  /** Redis 缓存命中（V3-B3：TTL = 数据集新鲜度） */
  cacheHit: boolean;
  dataAsOf: string;
}

/** 异步路径（超 10 秒自动转异步任务，V3-B6） */
interface BiReportQueryAsyncResp {
  queryMode: 'ASYNC';
  asyncTaskId: string;
  message: string;                       // '查询超时转异步，完成后通知领取'
  resultUrl: string;                     // GET /bi/report/async/{taskId}
}
```

## 4. 交互流程

**页面加载**：
1. `GET /admin-api/ims/bi/report/datasets` → 左栏数据集 Select；选中后展示字段列表（DIMENSION/METRIC 分组 + 搜索），并显示 **行数预估**：rowCountEstimate > 100,000 → 黄色预警 "数据量约 {n} 行，查询可能较慢（BR-204 目标 10 万行 < 30s）"。
2. 编辑态：`GET /bi/report/list` 定位 → 回填 layoutConfig/calcFields/shareScope。

**核心操作**：
- **拖拽设计**：字段拖入行/列/值/筛选四区；值区每个指标选择聚合方式（SUM/AVG/COUNT/MAX/MIN）；筛选区配置条件（EQ/IN/RANGE）；图表类型四选一（TABLE/BAR/LINE/PIE）。
- **计算字段**：[+ 计算字段] → 表达式编辑器（白名单提示：仅支持 SUM/AVG/COUNT/MAX/MIN 聚合函数与 + - * / ( ) 四则运算，示例 `(SUM(gmv) - SUM(cost)) / SUM(gmv)`）；**BIR-R3：字段引用已建指标口径，不允许自造口径**——字段列表只展示已登记指标（metricCode），表达式编辑器仅可引用这些字段 key；表达式非法返回 1192 → 编辑器红字定位。
- **实时预览**：[查询] → `POST /bi/report/query`（未保存时可用临时 layoutConfig + filterOverrides 预览态）：
  - **SYNC（<10s）**：渲染表格/图表 + 底部状态条 `耗时 {costMs}ms · 缓存命中 ✓（V3-B3，TTL {freshnessMinutes} 分钟）`。
  - **ASYNC（超 10s）**：预览区切换为**异步任务卡**（§7.1）：`任务 {asyncTaskId} 已转后台执行，完成后通过钉钉/工作台通知您领取`——可离开页面，通知点击回设计器/报表页领取。
  - 1193 并发超限 → toast "查询并发已达上限（10/用户），请稍候重试"；1194 超 30s 强制终止 → 提示 "查询超 30 秒已终止（BR-204），建议缩小筛选范围"。
- **保存**：[保存草稿]（DRAFT）/ [保存并发布]（PUBLISHED）；编辑保存 version 自增 → toast "已生成新版本 v{n}，分享链接保持不变（BIR-R4）"。
- **字段引用非法**：1191 → 拖拽配置区红字（字段不存在或 DIMENSION/METRIC 用法错误，如维度字段拖入值区）。
- **报表管理列表**（`/bi/report`）：QueryBar（reportName/datasetId/ownerUserId/shareScope）+ 表格；行操作：编辑（创建者/R1）/ 预览（跳 P2）/ 分享范围设置 / 订阅（跳 P3）/ 删除（R1/创建者；有活跃订阅 → ConfirmDialog "该报表存在 {n} 个活跃订阅，删除前须先取消订阅"）。

## 5. 查询条件表（报表管理列表）

| 字段 | 组件 | 类型 | 说明 |
|------|------|------|------|
| reportName | Input | string | 名称模糊 |
| datasetId | Select | number | 数据集 |
| ownerUserId | 人员选择 | number | 所有者 |
| shareScope | Select | BiShareScope | 私有/指定人/全员 |

## 6. 表格列定义（报表管理列表）

| 列 | 字段 | 渲染 |
|----|------|------|
| 报表编号 | reportNo | code 样式（BR+日期+流水） |
| 报表名称 | reportName | 文本 |
| 数据集 | datasetName | 文本 + datasetSource Tag（指标库/自定义查询/聚合层） |
| 版本 | version | `v{n}` |
| 共享范围 | shareScope | PRIVATE 灰"私有" / SPECIFIED 蓝"指定人 {n}" / ALL 绿"全员" |
| 状态 | status | DRAFT 灰 / PUBLISHED 绿 |
| 所有者 | ownerName | 文本 |
| 创建时间 | createdAt | yyyy-MM-dd |
| 操作 | — | 编辑 / 预览 / 分享 / 订阅 / 删除（按权限） |

## 7. 抽屉/弹窗规格

### 7.1 异步任务卡（预览区内联组件，非抽屉）

- **形态**：预览区切换渲染——图标 ⏳ + `任务 {asyncTaskId}` + 文案"查询超时已转后台（V3-B6），完成后通过钉钉工作通知与工作台消息通知领取"。
- **操作**：[稍后领取]（关闭任务卡保留报表态）/ [等待并轮询]（10 秒间隔轮询 `GET /bi/report/async/{taskId}`，COMPLETED 直接渲染结果）。
- COMPLETED：小结果集 inlineResult 直接渲染；大结果集 [下载结果文件]（downloadUrl OSS 60 秒签名 URL）。FAILED：红字 failReason + [调整筛选重试]。

### 7.2 分享范围设置弹窗（Modal，480px，创建者/R1）

- shareScope Radio（PRIVATE/SPECIFIED/ALL）+ SPECIFIED 时人员多选；提示条 "分享不突破数据权限：查看者打开后仍按其角色行级过滤（BR-212/BIR-R1）"。
- 保存 → `PUT /bi/report/{id}/share`。

### 7.3 计算字段编辑器（Modal，640px）

- fieldKey/fieldLabel Input + expression TextArea（等宽字体）；白名单函数按钮快速插入（SUM() AVG() COUNT() MAX() MIN()）；语法高亮；实时校验（未保存前端预检：括号配对/未知字段/非法函数）。
- 1192 服务端兜底 → 红字定位。

## 8. 错误处理

| 错误码 | 场景 | 处理 |
|--------|------|------|
| 1001 | 参数校验 | 表单红字 |
| 1191 | 数据集字段引用非法 | 拖拽区红字定位 |
| 1192 | 计算字段表达式非法 | 编辑器红字 |
| 1193 | 查询并发超限（10/用户） | toast + 3 秒后允许重试 |
| 1194 | 查询超 30s 强制终止 | 提示缩小范围 |
| 1008 | 无报表查看权限 | toast（BR-212） |
| 异步任务 FAILED | — | 任务卡红字 + 重试入口 |

## 9. BR 业务规则覆盖

| 规则 | 落点 |
|------|------|
| BR-204（10 万行 < 30s） | 行数预估预警 + costMs + 1194 |
| BR-212（行级双重过滤） | 分享弹窗提示 + 服务端过滤 + 1008 |
| BIR-R1（权限交集过滤） | 查询结果服务端约定（页面提示条） |
| BIR-R2（超 30s 提示缩小范围） | 1194 处理 |
| BIR-R3（不自造口径） | 字段列表仅登记指标 + 表达式编辑器约束 |
| BIR-R4（版本化分享链接不变） | version toast |
| V3-B1（元数据驱动零代码） | 设计器字段拖拽模式本身 |
| V3-B2/B3（预计算 + Redis 缓存） | 预览状态条 cacheHit + TTL 展示 |
| V3-B6（超时异步双态） | 异步任务卡（SYNC/ASYNC 分支） |
| BR-214（竞品引用留痕） | compAssetRefs（引用 COMP 档案字段时自动记录，页面展示于报表详情） |

---

# P2 报表预览与下钻（BI-002 + 报表查看）

## 1. 页面概述

| 项 | 内容 |
|----|------|
| 路由 | `/bi/report/view/{id}`（列表"预览"进入；分享链接 SSO 落地复用本页） |
| 页面级别 | 二级（报表查看 + 下钻交互） |
| 前置依赖 | 报表 PUBLISHED 或 DRAFT 预览权限 |
| 权限 | 报表可见者（BR-212 过滤；分享链接打开后按查看者权限）；下钻同权限 |
| 用户 | 报表查看者（各角色按数据权限） |

## 2. 页面布局（ASCII）

```
┌──────────────────────────────────────────────────────────────────────────┐
│ ◆ 报表查看页（POST /bi/report/query 数据区）                              │
│ [报表名] v3 · 数据集: 直播聚合层 · [筛选条件折叠区(临时覆盖)] [刷新]       │
│ 耗时 856ms · 缓存命中✓ · 数据截至 14:00                                   │
│ ┌────────────────────────────────────────────────────┐                  │
│ │ 图表渲染（TABLE/BAR/LINE/PIE）                       │                  │
│ │ TABLE 模式: 维度列│指标列(¥千分位) ── 单元格可点击穿透│                  │
│ │ BAR/LINE: 维度轴点击下钻                             │                  │
│ │ 面包屑下钻条: 平台 ▸ 抖音 ▸ 账号 DY123 ▸ (返回上卷)  │                  │
│ └────────────────────────────────────────────────────┘                  │
│ 底部: [导出 XLSX/CSV]（GET /bi/query/export）                            │
├──────────────────────────────────────────────────────────────────────────┤
│ ◆ 下钻交互（POST /bi/query/drill）                                        │
│ 维度点击 → 层级下钻（平台→账号→场次；部门→团队→人；年→月→日）             │
│ 数值单元格点击 → 单元格穿透（POST /bi/query/cell-drill）                  │
│   → jumpType: MODULE_DETAIL(跳V1台账) / DC_TRACE(跳DC-001穿透)           │
├──────────────────────────────────────────────────────────────────────────┤
│ 工作台通知区: [异步任务消息卡片] → 点击跳回本页自动领取结果（V3-B6）       │
└──────────────────────────────────────────────────────────────────────────┘
```

## 3. TypeScript 类型定义

```typescript
// ===== 请求 =====
interface BiDrillReq {
  reportId?: number;
  dashboardId?: number;                  // 二选一
  drillPath: Array<string>;              // 维度层级序列 ['PLATFORM','ACCOUNT']
  direction: 'DOWN' | 'UP';
  /** 下钻时维度组合过滤（上下文自动携带） */
  filterContext: Record<string, string | number>;
  pageNo?: number;
  pageSize?: number;
}

interface BiCellDrillReq {
  reportId: number;
  /** 数值单元格的当前维度组合 */
  cellDimensions: Record<string, string | number>;
  /** 穿透目标：明细单据（BIQ-R3 跳来源模块详情） */
  drillToDetail: boolean;
}

// ===== 响应 =====
interface BiDimensionTreeVO {
  trees: Array<{
    treeName: string;
    levels: Array<{ level: number; dimensionKey: string; dimensionLabel: string }>;
  }>;
  // 预定义层级链：平台→账号→场次；部门→团队→人；年→月→日
}

interface BiCellDrillResp {
  jumpType: 'MODULE_DETAIL' | 'DC_TRACE';
  jumpUrl: string;
  jumpParams: Record<string, string>;
}

// 异步领取（复用 P1 §3）
interface BiReportAsyncResultResp {
  asyncTaskId: string;
  taskStatus: 'RUNNING' | 'COMPLETED' | 'FAILED';
  downloadUrl?: string;                  // OSS 60 秒签名
  inlineResult?: BiReportQueryResp;
  failReason?: string;
  notifiedAt?: string;
}
```

## 4. 交互流程

**页面加载**：
1. `POST /bi/report/query`（reportId，最新发布版本）→ SYNC/ASYNC 双态（同 P1：SYNC 渲染；ASYNC 显示任务卡，可轮询或等待通知）。
2. 筛选条件折叠区可临时覆盖 filters（filterOverrides，不改报表定义）。

**核心操作**：
- **维度下钻**：表格维度值/图表轴元素点击 → `POST /bi/query/drill`（drillPath 沿预定义层级链 +1 层，direction=DOWN，filterContext 自动携带当前维度组合）→ 下方表格刷新 + 面包屑追加一级；1195 路径非法 → toast "已到达预定义层级末端或路径非法"。
- **上卷**：面包屑点击上级 → direction=UP → 返回该层结果。
- **单元格穿透**：数值单元格点击 → `POST /bi/query/cell-drill`（cellDimensions = 该行维度组合）：
  - jumpType=MODULE_DETAIL → 新窗口打开来源模块详情（如场次 → V1 LIVE 台账详情，jumpParams 携带 sessionCode）；
  - jumpType=DC_TRACE → 跳 DC-001 穿透查询（携带维度入口，BIQ-R1 最深到场次/明细单据复用 DC 穿透）。
- **导出**：[导出 XLSX/CSV] → `GET /bi/query/export`（携带当前 drillPath+filterContext）→ 签名 URL 下载。
- **异步通知领取**：工作台收到"查询完成"通知卡片 → 点击跳回本页 URL 携带 asyncTaskId → 自动调 `GET /bi/report/async/{taskId}` 渲染结果（V3-B6 闭环）。

## 5. 查询条件表

| 字段 | 组件 | 说明 |
|------|------|------|
| filterOverrides | 折叠筛选区 | 临时筛选（字段+EQ/IN/RANGE），不改报表定义 |
| 分页 | Pagination | TABLE 模式数据分页 |

## 6. 表格列定义

动态列（columns 来自查询响应：fieldKey/fieldLabel/dataType）；DIMENSION 列可点击下钻（显示下钻箭头）；METRIC 列 ¥ 千分位（金额类）右对齐；**数值单元格 Hover 显示穿透提示**（"点击穿透到明细"）；行数 total + `耗时 {costMs}ms` 状态条。

## 7. 抽屉/弹窗规格

复用 P1 §7.1 异步任务卡（本页同组件）。无独立抽屉。

## 8. 错误处理

| 错误码 | 场景 | 处理 |
|--------|------|------|
| 1195 | 下钻路径非法 | toast + 面包屑回退 |
| 1194 | 下钻查询超 30s | 提示缩小范围 |
| 1008 | 无权限（BR-212） | 空态 "您无权查看该报表" |
| 分享链接 EXPIRED | — | 落地页空态 "链接已过期（有效期 7~30 天）" |

## 9. BR 业务规则覆盖

| 规则 | 落点 |
|------|------|
| BR-204（下钻性能） | drill 耗时 + 1194 |
| BR-212（下钻行级权限） | 服务端过滤 + 1008 |
| BIQ-R1（下钻最深到场次/明细，复用 DC） | cell-drill → DC_TRACE 分支 |
| BIQ-R2（下钻受性能+权限双约束） | 1194/1008 处理 |
| BIQ-R3（明细跳来源模块详情页） | jumpType=MODULE_DETAIL |
| V3-B4（动态 SQL + 白名单） | 1195 路径校验 |
| V3-B6（异步领取闭环） | 通知卡片跳转自动领取 |

---

# P3 订阅与分享管理（BI-003）

## 1. 页面概述

| 项 | 内容 |
|----|------|
| 路由 | `/bi/subscribe`（菜单：数据分析 → 我的订阅；报表/看板页 [订阅]/[分享] 按钮发起） |
| 页面级别 | 二级（订阅管理 + 分享链接管理 + 快照回溯） |
| 前置依赖 | 已发布报表/看板 |
| 权限 | 订阅：R1~R9 按数据权限（R10 不开放）；订阅管理本人；分享链接：创建者/R4；分享审批：R4 |
| 用户 | 全角色订阅人 / R4 审批人 |

## 2. 页面布局（ASCII）

```
┌──────────────────────────────────────────────────────────────────────────┐
│ 我的订阅（GET /bi/subscribe/list）                                        │
│ ┌────────┬────────┬──────┬──────┬────────┬──────────┬────────────────┐   │
│ │目标     │类型     │周期  │时刻  │状态    │下次推送   │操作            │   │
│ ├────────┼────────┼──────┼──────┼────────┼──────────┼────────────────┤   │
│ │直播月报 │报表     │每周  │09:00 │订阅中  │05-27 09:00│编辑 暂停 取消  │   │
│ │        │        │      │      │        │           │查看快照        │   │
│ └────────┴────────┴──────┴──────┴────────┴──────────┴────────────────┘   │
│ lastPushResult: FAILED_RESENT → 橙标"上次推送失败已补发"(BIS-R4)          │
├──────────────────────────────────────────────────────────────────────────┤
│ ◆ 订阅创建弹窗（报表/看板页 [订阅] 触发）                                 │
│ [周期: 日/周/月 Radio][推送时刻 TimePicker] → POST /bi/subscribe          │
│ 返回 {id, nextPushAt} → toast "订阅成功，下次推送 {nextPushAt}"           │
├──────────────────────────────────────────────────────────────────────────┤
│ ◆ 分享管理区（创建者/R4 审批队列 Tab）                                     │
│ Tab1 我的分享链接: [链接|目标|审批状态|有效期|操作: 复制/失效]            │
│ Tab2 待审批（R4）: [链接|目标|创建人|敏感标记|操作: 通过/驳回]            │
├──────────────────────────────────────────────────────────────────────────┤
│ ◆ 快照回溯弹窗（GET /bi/subscribe/snapshot/{id}）                        │
│ [推送时点 {pushAt} 快照表格 + summaryText]（BIS-R1 回溯当时数据）        │
└──────────────────────────────────────────────────────────────────────────┘
```

## 3. TypeScript 类型定义

```typescript
// ===== 枚举（契约内联） =====
type BiSubscribePeriod = 'DAILY' | 'WEEKLY' | 'MONTHLY';
type BiSubscribeStatus = 'ACTIVE' | 'PAUSED';
/** 分享审批状态（值集对齐全局规范；EXPIRED=分享链接过期，已回写全局规范） */
type BiShareApproval = 'NOT_REQUIRED' | 'PENDING_APPROVAL' | 'APPROVED' | 'REJECTED' | 'EXPIRED';

// ===== 请求 =====
interface BiSubscribeCreateReq {
  targetType: 'REPORT' | 'DASHBOARD';
  targetId: number;
  period: BiSubscribePeriod;              // BR-211 订阅周期
  pushTime: string;                       // '09:00'
}

interface BiShareLinkReq {
  targetType: 'REPORT' | 'DASHBOARD';
  targetId: number;
  /** 含成本/利润数据须 R4 审批（BIS-R3） */
  expireDays: number;                     // 默认 7，最长 30（1197）
}

interface BiShareApprovalReq {
  approve: boolean;
  remark?: string;
}

// ===== 响应 =====
interface BiSubscribeVO {
  id: number;
  targetType: 'REPORT' | 'DASHBOARD';
  targetName: string;
  period: BiSubscribePeriod;
  pushTime: string;
  status: BiSubscribeStatus;
  nextPushAt: string;
  lastPushAt?: string;
  lastPushResult?: 'SUCCESS' | 'FAILED_RESENT';   // BIS-R4 补发记录
}

interface BiShareLinkVO {
  linkId: number;
  linkToken: string;
  shareUrl: string;                       // 免登录 SSO 钉钉授权
  creatorUserId: number;
  expireAt: string;
  approvalStatus: BiShareApproval;
  approvalEndpoint?: string;              // PUT /bi/subscribe/share-approval/{linkId}
  createdAt: string;
}

interface BiSnapshotVO {
  pushAt: string;
  snapshotData: Array<Record<string, string | number | null>>;
  summaryText: string;
  targetName: string;
}
```

## 4. 交互流程

**页面加载**：`GET /bi/subscribe/list`（本人订阅）；R4 附加载待审批队列（Tab2，服务端下发 PENDING_APPROVAL 列表）。

**核心操作**：
- **创建订阅**：报表/看板页 [订阅] → 弹窗（周期日/周/月 + 推送时刻）→ `POST /bi/subscribe` → toast "订阅成功，下次推送 {nextPushAt}"。推送 = 钉钉工作通知 + 工作台消息（附数据快照摘要与链接，BIS-R1/BR-211）；推送任务集群化调度、失败重试 3 次后补发 1 次并记录（V3-B5/BIS-R4，lastPushResult=FAILED_RESENT 橙标展示）。
- **修改/暂停**：行操作 → `PUT /bi/subscribe/{id}`（period/pushTime/status）。
- **取消订阅**：ConfirmDialog → `DELETE /bi/subscribe/{id}`。
- **生成分享链接**：报表/看板页 [分享] → 弹窗（有效期天数，默认 7，max 30——越界返回 1197 红字）→ `POST /bi/subscribe/share-link`：
  - approvalStatus=NOT_REQUIRED → 直接显示 shareUrl + [复制链接]（免登录 SSO 钉钉授权打开）；
  - approvalStatus=PENDING_APPROVAL（目标含成本/利润）→ 弹窗显示"**该报表含敏感数据（成本/利润），链接须运营总监审批后生效（BIS-R3）**"+ 已提交审批状态；此时直接打开链接返回 1196 → 落地页空态 "分享链接待审批，暂不可用"。
- **R4 审批**（Tab2）：行 [通过]/[驳回]（remark）→ `PUT /bi/subscribe/share-approval/{linkId}` → APPROVED 生效（expireAt 起算）/REJECTED。
- **快照回溯**：订阅行 [查看快照] → 快照弹窗（§7.2）展示推送时点数据（BIS-R1 可回溯当时数据）。
- **分享打开**：接收人点击 shareUrl → SSO 钉钉授权 → P2 报表查看页（**按查看者权限行级过滤**，BIS-R2/BR-212——页面提示条 "按您的数据权限过滤展示"）。

## 5. 查询条件表

无复杂查询（本人订阅列表固定）；Tab2 R4 审批队列可按创建人筛选。

## 6. 表格列定义

**我的订阅**：目标名称、类型（报表/看板 Tag）、周期（DAILY 每日/WEEKLY 每周/MONTHLY 每月）、推送时刻、状态（ACTIVE 绿"订阅中"/PAUSED 灰"暂停"）、下次推送时间、上次推送结果（SUCCESS "—"/FAILED_RESENT 橙"失败已补发"）、操作（编辑/暂停/取消/查看快照）。

**分享链接 Tab1**：链接 Token（脱敏显示前 8 位）、目标、审批状态（NOT_REQUIRED 灰"无需审批"/PENDING_APPROVAL 橙/APPROVED 绿/REJECTED 红/EXPIRED 灰删除线）、有效期至（expireAt）、操作（复制 [APPROVED]/失效）。

**待审批 Tab2（R4）**：目标、创建人、敏感标记（含成本/利润 ⚠红）、创建时间、操作（通过/驳回 + remark 必填驳回）。

## 7. 抽屉/弹窗规格

### 7.1 订阅创建/编辑弹窗（Modal，440px）

- targetType/targetId 只读回显 + 周期 Radio（日/周/月，BR-211）+ 推送时刻 TimePicker（默认 09:00）。
- 提示条：推送通道 = 钉钉工作通知 + 工作台消息，附快照摘要（BIS-R1）。

### 7.2 快照回溯弹窗（Modal，800px）

- 头部：目标名 + `推送时点 {pushAt}`；summaryText 摘要卡；快照表格（snapshotData 动态列，¥ 千分位）。
- 只读；提示 "快照为推送时点数据存档，非当前实时数据"。

### 7.3 分享链接生成弹窗（Modal，480px，创建者/R4）

- 有效期 InputNumber（7~30 天，默认 7；1197 预校验）；生成后展示 shareUrl（[复制]）+ approvalStatus 状态区（PENDING_APPROVAL 时显示审批说明）；expireAt 倒计时。

## 8. 错误处理

| 错误码 | 场景 | 处理 |
|--------|------|------|
| 1196 | 敏感分享未审批不可用 | 落地页空态 + 生成弹窗审批说明 |
| 1197 | 有效期非法（7~30 天外） | InputNumber 预校验 + 红字 |
| 1193/1194 | 快照查询并发/超时 | 常规 toast |
| R10 订阅 | 不开放 | [订阅] 按钮隐藏 |

## 9. BR 业务规则覆盖

| 规则 | 落点 |
|------|------|
| BR-211（订阅周期日/周/月，钉钉+工作台推送） | 订阅弹窗 + 推送说明 |
| BR-212（分享不突破权限） | 落地页按查看者过滤 + 提示条 |
| BIS-R1（推送摘要+快照留档） | 快照回溯弹窗 |
| BIS-R2（按查看者权限过滤） | 分享打开流程 |
| BIS-R3（敏感分享 R4 审批 7~30 天） | 审批队列 + 1196/1197 |
| BIS-R4（推送失败补发 1 次） | FAILED_RESENT 橙标 |
| V3-B5（推送集群化调度 + 重试 3 次） | 推送说明文案（服务端） |

---

# P4 查询性能监控（BI 域，R1/R9）

## 1. 页面概述

| 项 | 内容 |
|----|------|
| 路由 | `/bi/query/perf`（菜单：数据分析 → 查询性能） |
| 页面级别 | 三级（运维监控页） |
| 前置依赖 | 报表查询使用产生埋点 |
| 权限 | R1/R9 |
| 用户 | 系统管理员 R1（BR-204 验证） |

## 2. 页面布局（ASCII）

```
┌──────────────────────────────────────────────────────────────────────────┐
│ 查询性能监控（BR-204 / V3-B6 验证）  [日期范围 RangePicker: 默认近7天]    │
├──────────────────────────────────────────────────────────────────────────┤
│ 指标卡（GET /bi/query/perf-stats）:                                       │
│ ┌────────┬────────┬────────┬────────────┬──────────────┐                │
│ │查询总量 │平均耗时 │P95耗时  │超30s次数    │异步转化次数   │                │
│ │ 12,840 │ 1,230ms│ 8,200ms│  3 ⚠       │ 18 (V3-B6)   │                │
│ └────────┴────────┴────────┴────────────┴──────────────┘                │
├──────────────────────────────────────────────────────────────────────────┤
│ ◆ 慢报表清单（topSlowReports）                                            │
│ [报表|平均耗时|查询次数]  avgCostMs 超标红色 → 点击跳报表设计器建议优化   │
└──────────────────────────────────────────────────────────────────────────┘
```

## 3. TypeScript 类型定义

```typescript
interface BiPerfStatsResp {
  totalQueries: number;
  avgCostMs: number;
  p95CostMs: number;
  over30sCount: number;                  // BR-204 超时统计
  asyncConvertedCount: number;           // V3-B6 异步转化统计
  topSlowReports: Array<{ reportId: number; reportName: string; avgCostMs: number; queryCount: number }>;
}
```

## 4. 交互流程

加载 `GET /bi/query/perf-stats`（默认近 7 天）；over30sCount > 0 → 卡片橙红警示；topSlowReports 行点击 → 跳 P1 设计器（编辑该报表，建议缩小筛选范围）。

## 5~7. 查询条件表 / 表格列定义 / 抽屉

查询条件：dateRange。慢报表表：报表编号/名称、平均耗时（>30000ms 红）、查询次数。无抽屉。

## 8. 错误处理

只读监控；接口失败常规 toast。

## 9. BR 业务规则覆盖

| 规则 | 落点 |
|------|------|
| BR-204（10 万行 < 30s 监控） | P95/超 30s 次数卡 + 慢报表清单 |
| V3-B6（异步转化统计） | asyncConvertedCount 卡 |
| 9.2 安全（查询审计） | 查询日志服务端留痕（本页消费统计） |

---

## 操作序列（OPS / DW 对标 · 2026-10-02）

> **说明**：现网 OPS **无** V3 全量拖拽设计器；M6 为 **八张固定报表**（`DataReport.vue`）。IMS `biDesign` 对标参考原型 `bi-designer` + V3 P1 **表单 + 画布预览**（非 claim 完整 drag engine）。

| 页面键 | 步骤 | 用户操作 | 参照 | API / 状态 |
|--------|------|----------|------|------------|
| `biDesign` | 1 | 选数据集（指标库 / 已发布查询）+ 勾选维度字段 | DW 左栏 · V3 P1 左栏 | `GET /ims/bi/report/datasets`（V3）· P1 可用 **指标库 + CUSTOM_QUERY** |
| `biDesign` | 2 | 配置行/列/值/筛选 + 图表类型 → **运行预览** | 中部配置 + 预览区 | `POST /ims/bi/report/query`（预览） |
| `biDesign` | 3 | 保存草稿 → **发布** | 顶栏 | `POST/PUT …/report` · publish |
| `biDesign` | — | `DWS_AGGREGATION` 宽表 | 左栏第三项 | **V3 P2+** · 原型置灰，不 toast BLOCKED |

---

# 附录 A：模块级约定

1. **超时异步双态（V3-B6，模块 UI 核心）**：统一"异步任务卡"组件（P1/P2 复用）——SYNC（<10s 直接渲染 + costMs/cacheHit 状态条）与 ASYNC（任务卡：任务号 + 完成通知钉钉/工作台 + 轮询/稍后领取 + OSS 下载/inline 双回传）两分支；并发上限 10/用户（1193）；超 30s 强制终止（1194，BR-204）。
2. **权限继承（BR-212/BIR-R1）**：查询结果行级双重过滤（创建者 ∩ 查看者）全链路服务端执行；分享链接打开后同样按查看者过滤；前端不做任何权限判断（仅 1008/1196 空态处理）。
3. **口径纪律（BIR-R3）**：数据集字段必须引用指标管理已登记口径（metricCode）；计算字段表达式白名单（SUM/AVG/COUNT/MAX/MIN + 四则运算），1191/1192 双拦截。
4. **版本化（BIR-R4）**：报表修改 version 自增，分享链接永不变（指向最新发布版本）；DRAFT/PUBLISHED 两态。
5. **敏感分享审批链（BIS-R3）**：目标含成本/利润 → PENDING_APPROVAL → R4 审批（通过生效/驳回）→ EXPIRED（7~30 天到期）；1196/1197 双拦截。
6. **订阅推送（BR-211/BIS-R1/R4/V3-B5）**：日/周/月周期；钉钉 + 工作台双通道 + 快照摘要；失败重试 3 次后补发 1 次（FAILED_RESENT 标记）；快照可回溯（BIS-R1）。
7. **下钻层级（BIQ-R1~R3/V3-B4）**：预定义维度层级链（平台→账号→场次；部门→团队→人；年→月→日）；单元格穿透双跳转（MODULE_DETAIL 来源模块详情 / DC_TRACE 复用 DC-001 穿透）；SQL 白名单（1195）。
8. **缓存（V3-B2/B3）**：高频指标预计算 DWS/ADS 命中优先；Redis TTL = 数据集新鲜度（默认 15 分钟）；预览状态条展示 cacheHit。
9. **既有能力复用**：指标管理/自定义查询已完成，本模块数据集三种来源（METRIC_LIB/CUSTOM_QUERY/DWS_AGGREGATION）直接消费，不重复建设。

# 附录 B：BR / BIR / BIQ / BIS / V3-B 规则 ↔ 页面落点总表

| 规则 | 内容 | 页面落点 |
|------|------|----------|
| BR-204 | 10 万行级查询 < 30s | P1 行数预警、P1/P2 1194、P4 监控 |
| BR-211 | 订阅周期日/周/月 + 推送 | P3 订阅弹窗 |
| BR-212 | 行级双重过滤，分享不突破权限 | P1 分享弹窗提示、P2 1008、P3 落地过滤 |
| BR-214 | 竞品资产引用留痕 | P1 compAssetRefs |
| BIR-R1 | 权限交集过滤 | 服务端 + 页面提示条 |
| BIR-R2 | 超 30s 提示缩小范围 | 1194 处理 |
| BIR-R3 | 不自造口径 | P1 字段列表 + 表达式白名单（1191/1192） |
| BIR-R4 | 版本化链接不变 | version toast |
| BIQ-R1 | 下钻最深到场次/明细 | P2 DC_TRACE 分支 |
| BIQ-R2 | 下钻受性能+权限 | P2 1194/1008 |
| BIQ-R3 | 明细跳来源模块详情 | P2 MODULE_DETAIL 分支 |
| BIS-R1 | 推送摘要+快照留档 | P3 快照弹窗 |
| BIS-R2 | 分享按查看者过滤 | P3 落地页 |
| BIS-R3 | 敏感分享 R4 审批 7~30 天 | P3 审批队列 + 1196/1197 |
| BIS-R4 | 推送失败补发 1 次 | FAILED_RESENT 标 |
| V3-B1 | 元数据驱动零代码 | P1 设计器拖拽模式 |
| V3-B2/B3 | 预计算 + Redis 缓存 | 预览状态条 cacheHit |
| V3-B4 | 动态 SQL + 白名单 | P2 1195 |
| V3-B5 | 推送集群化调度重试 3 次 | P3 推送说明 |
| V3-B6 | 并发 10/用户 + 10s 转异步 | 异步任务卡（全模块核心组件）+ P4 统计 |

（全文完）
