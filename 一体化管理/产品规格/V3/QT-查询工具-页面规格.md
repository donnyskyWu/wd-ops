# QT - 查询工具 页面规格（V3 增量 · 走查 #18）

> **模块范围**：QT-001 三模式统一查询壳（P0：**DRILL + TRACE** 可见；**FLAT 默认隐藏** 避免与 M6 自定义查询重叠）。  
> **权威依据**：《IMS完整产品需求文档》v2.6.14 §17c；《IMS-查询工具-三模式统一引擎-产品方案-20260930》（选项 A · 走查 #18 已采纳）；《QT-查询工具-API契约.md》。  
> **不替代**：《BI0-指标查询报表-页面规格》P4 自定义查询 · 《BI-数据分析-页面规格》P2 预览与下钻 · 《DC-数据中心-页面规格》P1 穿透查询（三 L3 **保留**）。

## 0. SSOT 与元数据

### 0.1 导航（走查 #18 · SSOT = 完整 PRD v2.6.14）

**侧栏路径**  
- **数据决策 → 数据分析 → 查询工具**（本规格 QT-001）  
- 同组并列：**自定义查询**（BI0 P4）· **预览与下钻**（BI P2）· **穿透查询**（DC P1）· **组织人效**（EFF）

| 项 | 值 |
|----|-----|
| 路由 | `/ims/analysis/query-tool` |
| 权限码（建议 · **待 ADR 落库**） | `ims:analysis:query-tool:query` |
| 页内 Tab（L1） | **查询配置 \| 查询记录**（FR-QT-008）；配置 Tab 内 **模式** DRILL \| TRACE；P0 **不出** FLAT |

**边界**  
- **COLLECT 元数据 SSOT**：实体/字段/条件类型仅在 **数据采集 → 元数据维护**（COLLECT P4m）维护；本页 **只读** 消费 `entity/{code}/fields`（1261 未映射 → 链 P4m，与 BI0 P4 一致）。  
- **TRACE 运行时**：P0 **编排** 现网 DC 契约 `POST /dc/trace/query` 等（TracePlan），**禁止** 页内发明 graph/lineage REST。  
- **DRILL 运行时**：P0 原型 + 规格；可执行多层 JOIN **P2** 前可 stub；与 BI P2 **ReportPlan** 不合并 L3。  
- **FLAT**：与 M6 QueryBuilder **同形** `builderConfig`（P1+）；P0 **隐藏**（产品方案 Q5 默认）。

**兼容**：无 `go()` 废止键；深链 `queryTool` 可选（原型键）。

### 0.2 与 COLLECT / BI0 / DC 交叉引用

| 维度 | COLLECT P4m | 查询工具 QT | BI0 P4 自定义查询 |
|------|-------------|-------------|-------------------|
| 写映射 | ✅ | ❌ | ❌ |
| 读实体字段 | 源 | ✅ DRILL/FLAT | ✅ |
| 导航 | 数据采集 | 数据分析 | 数据分析 |
| 文档 | 《COLLECT-数据采集-页面规格》§ P4m | 本文 | BI0 § P4 |

---

# P1 查询工具工作台（QT-001）

## 1. 页面概述

| 项 | 内容 |
|----|------|
| 路由 | `/ims/analysis/query-tool` |
| 页面级别 | 二级（配置 + 运行一体） |
| 前置依赖 | COLLECT 至少一个 **已映射** 实体（seed-analytics）；TRACE 依赖 DC 宽表 seed |
| 权限 | R1/R3/R4/R9 全量；R5/R6 本域；R7 本人链路（TRACE 对齐 DC 矩阵） |
| 用户 | 数据分析师 R9、运营总监 R4、财务 R3 |

## 2. 页面布局（ASCII）

> **原型交互 demo 范围（`IMS-完整系统-UI原型.html` · `.page-query-tool`）**  
> P0 规格页以 **可点击 mock** 演示 U1~U5，**不**代表已批准 REST。DRILL：`state.queryTool.drill.levels[]` — COLLECT 实体 / Join / 关联键均用与 bi0 一致的 `qsvQ`·`qi`·`.qt-qctl` 控件；展示列 chip、增删层级（≤5）、根层条件折叠；执行后 **QueryResultPanel** 对齐 bi0（desc-grid 摘要 · 内层 Tab · 全宽 tbl-wrap · 图表区高度）。TRACE：**配置态** `state.queryTool.trace.pathSteps[]` — 用户显式搭建 L1 实体 → 选 mock 目录关联边 → L2 … → 末层（可增删步，depth 由 pathSteps 推导，非固定 depth 下拉）；**运行态** 选根层源头 → 执行 → 从 L1 列表选行 →「下一层」按 `pathSteps[i].relationToNext` 逐层穿透至末层 → 末层列表|图表；面包屑 = 源头 + 已配置 pathSteps 至当前 `runDepth`；图/表明细复用 DC mock pack + `dc-trace-split`。切换 DRILL|TRACE **不清空**对侧草稿（U1）。

```
┌──────────────────────────────────────────────────────────────────────────┐
│ [查询配置 | 查询记录]  ← L1 Tab；记录 Tab 单列表 + 状态列 + qbar 筛选           │
├──────────────────────────────────────────────────────────────────────────┤
│ 查询配置 Tab：模式 [DRILL|TRACE] · [保存草稿][发布模板][发布为侧栏 L3] │
├──────────────────────────────────────────────────────────────────────────┤
│ ◆ 配置区（随模式切换）                                                    │
│  DRILL: 实体 Select（COLLECT）→ 层级步骤条 L1/L2/L3 → 每层展示列 + Join 边预览 │
│  TRACE: pathSteps[] 表（实体▾ + 关联边▾ + 下一层只读）→ 入口类型 + 关键词 + 源头表 │
├──────────────────────────────────────────────────────────────────────────┤
│ ◆ 统一结果壳 QueryResultPanel（对齐 BI0 P4 列表|图表 Tab 形态）              │
│  [结果列表 | 图表展示]  ·  DRILL: 面包屑 + 「下钻下一层」  ·  TRACE: 逐层选行 +「下一层」+ 末层 Tab │
│  耗时 queryCostMs · QT run **同步**（不走 1262 异步 job）                      │
├──────────────────────────────────────────────────────────────────────────┤
│ 页脚：未映射实体 → [去元数据维护]；TRACE 全量能力 → [穿透查询 L3] 深链        │
│ 查询记录：单列表 status 筛选 · 操作：执行/编辑/发布/取消发布/删除/发布为侧栏 L3   │
└──────────────────────────────────────────────────────────────────────────┘
```

## 3. 模式行为（产品）

| 模式 | P0 UI | P0 运行 | 配置载荷 |
|------|-------|---------|----------|
| **DRILL** | ✅ | **`POST …/query-tool/run`** 一次返回；UI 可逐步展示层，**不**轮询 job | `DrillTemplate.levels[]` |
| **TRACE** | ✅ | **同上 run**；服务端逐步 DC trace，前端 **不**分步 POST | `TraceTemplate.pathSteps[]` + 入口 |
| **FLAT** | **隐藏** | P1 复用 M6 builderConfig | `FlatTemplate` |

## 4. TypeScript（页面态 · 非已批准 REST）

```typescript
type QueryMode = 'FLAT' | 'DRILL' | 'TRACE';

interface QueryToolUiState {
  mode: 'DRILL' | 'TRACE';           // P0 无 FLAT
  templateCode?: string;
  drill: {
    rootEntityCode: string;
    levels: Array<{ levelIndex: number; label: string; displayFields: string[] }>;
    activeLevel: number;
  };
  trace: {
    entryType: 'PERSON' | 'ACCOUNT' | 'ASSET' | 'SESSION' | 'RESPONSIBLE' | 'IP_GROUP';
    keyword: string;
    depth: number;
    presentation: 'GRAPH' | 'DETAIL';
  };
  resultTab: 'list' | 'chart';
}
```

## 5. 交互细则

| # | 规则 |
|---|------|
| U1 | 切换 DRILL/TRACE **不清空** 对侧已填草稿（分 `state.tab.queryTool` 子键） |
| U2 | 实体下拉仅 **MAPPED** 实体；空列表展示 1261 文案 + 链 `/ims/collect/metadata` |
| U3 | DRILL 「下钻下一层」更新面包屑与 `activeLevel`；末层禁用下钻 |
| U4 | TRACE 「执行」须先选 entryType + 有效 entryId（搜索来自 `GET /dc/trace/entry`）；提交 **`POST …/query-tool/run`**（同步，无 async 轮询 UI） |
| U4b | DRILL 「执行」同上；页脚 hint：**多层下钻为服务端一次 run 内逐级调用，非 1262 异步任务** |
| U5 | 结果区 **必须** 展示 `queryCostMs`；TRACE >3000ms 橙色（BR-205） |
| U6 | **禁止** 提供「替代自定义查询」为唯一入口的文案；页内可深链 `bi0Query` |
| U7 | **查询记录** Tab：**单列表** 展示 `state.queryTool.templates[]`；列含 **状态**（草稿/已发布）、模式、更新时间；已发布行展示 **菜单路径**（未挂菜单 / 已挂 L3 · P3 BLOCKED） |
| U8 | qbar **状态筛选**：全部 \| 草稿 \| 已发布（`listStatusFilter` · 对应 API `status` 参数 · **非** 分 Tab/分菜单） |
| U9 | 同行操作：**编辑**；草稿 **发布** / 已发布 **取消发布**；**删除**；**执行**（顺序可换行内排版，须齐全） |
| U10 | 编辑：720px 抽屉内嵌 Drill/Trace 配置（对标 bi0Query）；或回填「查询配置」Tab；删除须 ConfirmDialog |

## 6. 分期与 BLOCKED

| 阶段 | 页面交付 |
|------|----------|
| P0 | IA + 本规格 + 原型 + DRILL 线框 + TRACE 编排 DC |
| P1 | FLAT 可选 Tab + SqlPlan 与 M6 编排 |
| P2 | DRILL 模板 CRUD + run（B2 已拍板 · 同步 run） |
| P3 | MenuSeed 发布 L3 · TraceTemplate 用户可配链（ADR） |

| BLOCKED | 说明 |
|---------|------|
| run 超时策略 | 仅同步等待 + 1181/超时提示；**禁止** QT run 1262 |
| 发布挂菜单 | FR-QT-007 · P3 |
| FLAT 默认展示 | Q5 已决：**P0 隐藏** |

## 7. 变更记录

| 日期 | 说明 |
|------|------|
| 2026-09-30 | 走查 #18：选项 A 新 L3；P0 DRILL+TRACE；FLAT 隐藏；COLLECT 只读引用 |
| 2026-09-30 | 原型 `.page-query-tool` 交互 demo：Drill levels[] / TRACE 内嵌 DC 分栏；§2 注明 mock 范围 |
| 2026-09-30 | 原型 TRACE 改为 pathSteps[] 配置链 + 运行态 runDepth 逐层穿透；结果壳对齐 bi0 QueryResultPanel |
| 2026-09-30 | FR-QT-008~011：L1 Tab 查询配置/已保存/已发布；模板闭环 mock（edit/publish/unpublish/delete） |
| 2026-10-01 | FR-QT-008 修正：**查询配置 \| 查询记录** 两 Tab；草稿/已发布为 **同一 records 列表 status 列 + 筛选**，非两个 L1 |
| 2026-10-01 | B2：统一 run 同步编排；DRILL/TRACE 执行 hint；禁止 async 轮询 UI |
