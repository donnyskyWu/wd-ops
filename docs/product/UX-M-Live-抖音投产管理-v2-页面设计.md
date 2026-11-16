# UX-M-Live-抖音投产管理 v2 · 页面设计

> **版本**：v2.0 | 2026-10-31  
> **状态**：Draft（线框与导航；**不**引入 handoff 未定义控件/接口）  
> **关联 PRD**：[`PRD-M-Live-抖音投产管理-v2-信息架构.md`](./PRD-M-Live-抖音投产管理-v2-信息架构.md) · v1 [`PRD-M-Live-抖音投产管理.md`](./PRD-M-Live-抖音投产管理.md)  
> **交互 SSOT（现状）**：[`docs/handoff/roi-20261030/03-页面UIUX规范.md`](../handoff/roi-20261030/03-页面UIUX规范.md)  
> **视觉**：[`UX-OPS-设计规范.md`](./UX-OPS-设计规范.md) · Element Plus 令牌（handoff 03 §10）

---

## 0. 相对 v1 的 UX 目标

| v1 痛点 | v2 处理 |
|---------|---------|
| 14 Tab 平铺在一行 `el-tabs` | **一级域导航** + **二级子路由**（每域 ≤5 项） |
| 分析页里嵌责任/费用大表单 | 分析只保留查询、摘要、趋势、下钻；责任 → 治理，费用核对 → 资金 |
| 三周期控件在 overview/report/author-roi **三套** | **共享「三周期筛选条」组件模式**（§4） |
| 客服入口与 ROI 菜单混淆 | `/ops/authorized-data` 在侧栏 **治理** 或 **独立「授权查询」**（无 ROI bootstrap） |
| 权限误解（bootstrap vs 原生） | 每页顶 **范围条**：capabilities + 原生 scope 文案（只读页必显） |

---

## 1. 全局导航结构

### 1.1 侧栏（Football 直播分组下）

```
抖音投产管理                    → /ops/roi  （重定向）
  ├─ 经营分析                  → /ops/roi/analytics
  ├─ 直播作业                  → /ops/roi/operations
  ├─ 资金与成本                → /ops/roi/finance
  └─ 治理与权限                → /ops/roi/governance

授权业务数据（可选同级菜单）   → /ops/authorized-data
  ※ 仅原生只读岗位显示；不依赖 ROI bootstrap
```

> 若菜单项数受限：将「授权业务数据」放在 **治理** 子菜单首位，权限由 **原生路由守卫** 控制（非 `GET /ops/roi/bootstrap`）。

### 1.2 页内二级导航（域内 Tab 或 Segmented）

| 域 | 二级项 | 路由 |
|----|--------|------|
| 经营分析 | 总览 · 投入产出报表 · 作者 ROI · 运营责任 ROI | `/ops/roi/analytics` · `.../report` · `.../author` · `.../operator` |
| 直播作业 | 账号 · 场次 · 费用申请 · 开播 IP · 企微 | `.../operations/*` |
| 资金与成本 | 财务 · 出纳 · 费用总账 | `.../finance/desk` · `cashier` · `ledger` |
| 治理与权限 | 经营责任 · 人员范围 · 只读委派 · 操作日志 · 岗位说明 | `.../governance/*` |

**懒加载**：各域 `defineAsyncComponent` 对应 v1 大组件（`AuthorOperatorRoi` 拆为 analytics 子路由；`ResponsibilityHistory`、`CostLedgerReview` 独立路由）。

### 1.3 `?workbench=` 过渡映射

| 旧 query | v2 路径 |
|----------|---------|
| `overview` | `/ops/roi/analytics`（默认子 Tab 总览） |
| `report` | `/ops/roi/analytics/report` |
| `author-roi` + 子 Tab author | `/ops/roi/analytics/author` |
| `author-roi` + operator | `/ops/roi/analytics/operator` |
| `author-roi` + responsibility | `/ops/roi/governance/responsibility` |
| `author-roi` + costs | `/ops/roi/finance/ledger` |
| `account` … `permissions` | 见 PRD v2 §2 表 |
| `media-delegations` | `/ops/roi/governance/delegations` |

---

## 2. 页面树（P-ID）

| 页面 ID | 名称 | 路由 | 域 |
|---------|------|------|-----|
| P-M-Live-v2-000 | 投产管理重定向 | `/ops/roi` | — |
| P-M-Live-v2-A01 | 经营分析壳 | `/ops/roi/analytics` | A |
| P-M-Live-v2-A02 | 投入产出报表 | `/ops/roi/analytics/report` | A |
| P-M-Live-v2-A03 | 作者 ROI | `/ops/roi/analytics/author` | A |
| P-M-Live-v2-A04 | 运营责任 ROI | `/ops/roi/analytics/operator` | A |
| P-M-Live-v2-B01–B05 | 作业五页 | `/ops/roi/operations/*` | B |
| P-M-Live-v2-C01–C03 | 资金三页 | `/ops/roi/finance/*` | C |
| P-M-Live-v2-D01–D05 | 治理五页 | `/ops/roi/governance/*` | D |
| P-M-Live-v2-N01 | 授权业务数据 | `/ops/authorized-data` | D（原生） |

---

## 3. 全局布局线框（各域壳共享）

```
+------------------------------------------------------------------+
| [范围条] 租户 · 岗位 · 原生范围摘要 · 只读/写 · 口径徽章          |
+------------------------------------------------------------------+
| [域内二级 Nav]  经营分析 | 总览 | 报表 | 作者 | 运营              |
+------------------------------------------------------------------+
| [可选 Alert] bootstrap/scope 失败 · 筛选已修改未查询              |
+------------------------------------------------------------------+
| （子页面主体）                                                    |
+------------------------------------------------------------------+
| [折叠] 设计说明 DesignNotes（分析域默认展开「三周期」节）          |
| [链接] M5 ROI 分析 · handoff 验收表 · 岗位说明                    |
+------------------------------------------------------------------+
```

| 区块 | 规则 |
|------|------|
| 范围条 | ROI 页：`bootstrap` 返回 roles + capabilities；**另**在只读原生页用 `nativeScope()` 文案（handoff 03 §7） |
| 口径徽章 | 报表页 vs 作者分析页 **不同模板**（PRD v2 §5） |
| DesignNotes | 从 v1 页脚迁入壳层；**分析域**默认展开 §二 三周期、§七 报表公式 |

---

## 4. 统一「三周期筛选条」（Shared Pattern）

**适用页**：P-M-Live-v2-A02 报表 · P-M-Live-v2-A03/A04 作者/运营分析（高级模式）。

```
+------------------------------------------------------------------+
| [基础模式 ○] 单一日期区间 → 同时作为营收+成本默认                  |
| [高级模式 ●] 营收周期 [____]  成本周期 [____]  注册周期 [____]   |
|              注册留空 = 不限（仅限制收入客户队列）                 |
+------------------------------------------------------------------+
| 查询摘要（成功后固定）：已应用区间 · 生成时间 · 口径版本 · 覆盖期   |
| [Tag] 筛选已修改，查询后生效                                       |
+------------------------------------------------------------------+
```

| 行为 | SSOT |
|------|------|
| 参数名 | `revenueStart/End` · `costStart/End` · `registerStart/End`（handoff 02 §6） |
| 时区 | Asia/Shanghai；结束日含整日（handoff 03 §4） |
| 未查询 | 汇总区显示「—」，禁止假数（handoff 03 §7） |
| 「最近 7 天有数据」 | 仅用户点击后改日期（handoff 03 §4） |

**与总览 A-001 区分**：总览仍用 **开播日期** + 快捷预设（v1 `overviewForm`）；页内 Hint：「需独立营收/成本/注册周期请用 **投入产出报表** 或 **作者 ROI**」。

---

## 5. 分页面线框（文本）

### 5.1 A · 经营分析

#### 总览 `/ops/roi/analytics`

```
[Panel] 快捷日期 | 开播日期 | 主播 | 账号 | 场次 | [查询]
[4 卡] 库存账号 | 场次数 | 投入成本 | 总营收
[Collapse] 场次列表 → drawer 详情
[Metrics] 获客与互动
[Forecast] 回本预测（锁定当前 query）
```

#### 投入产出报表 `/ops/roi/analytics/report`

```
[三周期筛选条 §4]
[Filters] 主播 | 账号 | 场次 | [搜索] [导出]
[Toggle] 汇总 / 展开场次 / 场均
[Table] 投入产出比 | 成本收益率 | 现金回收倍数（列头 Tooltip 公式）
```

#### 作者 ROI `/ops/roi/analytics/author`

```
[Info] 作者是收入主线；多账号不重复计收入
[三周期筛选条 + 作者多选 | 费用类型/来源/客户 | 趋势粒度]
[4 卡] 有效现金收入 | 已确认唯一成本 | 费用后余额 | 现金回收倍数
[Quality 行] 待核对 · 未分配 · warnings · 数据覆盖
[Table+Chart] 排行 | 趋势 | 成本类别表（无饼图 — handoff 03 §5）
[Drawer] 下钻 orders/costs/customers · 导出
[Actions] 未归属金额 · 跳转 governance/responsibility · finance/ledger
```

#### 运营责任 ROI `/ops/roi/analytics/operator`

```
[同上，维度=运营 + 责任运营选择器]
[Drawer] 责任区间 responsibilities · 链至 D-001 详情
```

**MEDIA 限制 UI**：余额/倍数列「—」；成本列标题「已分类直播成本（局部）」；导出按钮 disabled + Tooltip（handoff 03 §5）。

---

### 5.2 B · 直播作业

沿用 v1 UX §4.4–4.7 线框；变更点：

| 页 | v2 变更 |
|----|---------|
| 场次 | 费用草稿成功 **回执条**（id/expenseNo/version）固定于页顶，链至 ledger 或继续编辑 |
| 费用申请 | 与 session 分路由，避免与「直播费用草稿」混淆 |
| 账号/场次 | 保留 drawer 内 **操作日志**（`auditRead`） |

---

### 5.3 C · 资金与成本

#### 财务 / 出纳

```
[状态说明 Alert] 审批通过 ≠ 财务确认 ≠ 出纳付款
[OaWorkbench embedded full width]
```

#### 费用总账 `/ops/roi/finance/ledger`

```
[Filters] 日期 | 作者 | 运营 | 来源类型 | 状态
[Table] 台账行 → drawer：来源 | 去重 link | 归属 | 分类
[CostClassificationFields] 结构字段（DOUYIN_LIVE 校验 — handoff 02 §5）
```

**从 author-roi 迁移**：v1 子 Tab `costs` 整体迁入此页；分析页仅保留 **跳转链接**「核对费用来源」。

---

### 5.4 D · 治理与权限

#### 经营责任 `/ops/roi/governance/responsibility`

```
[ResponsibilityHistory 全宽]
[冲突预览] → 保存确认（handoff 03 §8）
[交叉链] 分析页未分配收入/成本
```

#### 人员范围 · 只读委派 · 岗位说明 · 审计

与 v1 `scope` · `MediaDelegations` · `PermissionsGuide` · `AuditLogs` 一致；**只读委派**表单仅在有 `manage`/管理员能力时出现（handoff 03 §9）。

#### 授权业务数据 `/ops/authorized-data`

```
[范围条] nativeScope 文案 · configured=false → 空态「原生关系待配置」
[Sub-tabs] 订单 | 客户 | 料码 | 作者 | IP 组
[Search] → 汇总 → 详情 drawer → 授权销售链（不跳旧会员页）
[Export] 仅 exportAllowed / superAdmin
```

**与 ROI 关系**：侧栏可并存；**禁止**在 authorized-data 内嵌 ROI bootstrap Tab。

---

## 6. M5 交叉链接（固定位置）

| 位置 | 文案 |
|------|------|
| 分析壳 DesignNotes 底部 | 「IP 组 / 账号台账 ROI（M5 公式）→ **财务管理 · ROI 分析**」 |
| M5 页（产品协调，非本模块实现） | 「直播场次与作者责任 ROI → **抖音投产管理 · 经营分析**」 |

---

## 7. 空态 / 错误 / 权限（统一）

| 场景 | 表现 |
|------|------|
| 本范围无可核验数据 | 「当前范围没有可核验数据；不以演示数补齐」（handoff 03 · v1 UX §5.2） |
| 原生关系待配置 | 「原生关系待配置，未开放业务数据」（authorized-data / P17） |
| 403 / 范围拒绝 | 明确错误；**不**回退全站列表（handoff 03 §7） |
| 超出独立库覆盖期 | quality / 覆盖期说明（handoff 01 §5 · P12） |
| 零成本 / 未知分母 | 比值「—」（P09） |
| bootstrap 成功但域内无子菜单 | 「当前账号尚未分配投产管理权限」 |

---

## 8. 响应式（继承 handoff 03 §10）

| 区域 | 断点 |
|------|------|
| 三周期筛选条 | ≥900 三列 · ≥600 两列 · 单列 |
| 分析摘要四卡 | 900↓ 两列 |
| 责任/费用表单 | 640↓ 单列 |
| 表格 | 必要横向滚动；排行不因分页重算总账 |

---

## 9. 页级 AC（v2 增量）

**AC-M-Live-v2-UX-001**（域导航）  
- When 进入 `/ops/roi/analytics/author`  
- Then 侧栏高亮「经营分析」，**不**显示作业/资金二级项为同级 Tab 混淆

**AC-M-Live-v2-UX-002**（责任迁移）  
- When 在作者 ROI 点击「经营责任」  
- Then 导航至 `/ops/roi/governance/responsibility`，**不**在分析路由下保留 responsibility 子 Tab

**AC-M-Live-v2-UX-003**（三周期一致）  
- When 在报表与作者 ROI 使用相同高级三周期并查询  
- Then 请求参数命名与 handoff 02 §6 一致，且查询摘要展示相同结构

**AC-M-Live-v2-UX-004**（authorized-data 隔离）  
- When 仅配置原生只读、无 ROI bootstrap  
- Then 可打开 `/ops/authorized-data`，**不可**访问 `/ops/roi/operations/session` 写接口（403）

**AC-M-Live-v2-UX-005**（workbench 兼容）  
- When 访问 `/ops/roi?workbench=author-roi`  
- Then 301/replace 至 `/ops/roi/analytics/author`（或等价映射）

---

## CHANGELOG

| 日期 | 版本 | 说明 |
|------|------|------|
| 2026-10-31 | v2.0 | 首版：域导航、页面树、三周期共享模式、分析/治理/资金拆分、authorized-data、M5 链、AC |

---

*原型阶段更新 [`UX-OPS-页面原型索引.md`](./UX-OPS-页面原型索引.md) 增加 P-M-Live-v2-* 条目。*
