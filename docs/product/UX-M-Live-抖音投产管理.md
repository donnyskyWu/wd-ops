# UX-M-Live-抖音投产管理

> **版本**：v1.0 | 2026-10-30  
> **关联 PRD**：[`PRD-M-Live-抖音投产管理.md`](./PRD-M-Live-抖音投产管理.md)  
> **适用模块**：M-Live 抖音直播投产  
> **实现 SSOT**：`football-front/apps/web-ele/src/views/ops/roi/index.vue` · `AuthorOperatorRoi.vue` · `DesignNotes.vue`

---

> **视觉规范参考**：[`开发规范/UI设计与开发规范.md`](../../开发规范/UI设计与开发规范.md)  
> **实现技术栈**：[`TECH-CONSTRAINTS.md § 1.2`](../engineering/TECH-CONSTRAINTS.md)（Vue 3 + Element Plus）  
> **决策记录**：[`ADR-002`](../../adr/ADR-002-前端规范源选择.md)

## 0. OPS 设计 SSOT

> **设计规范**：[UX-OPS-设计规范.md](./UX-OPS-设计规范.md)  
> **Football 路由 SSOT**：[OPS-MENU-ROUTE-INDEX.md](../delivery/OPS-MENU-ROUTE-INDEX.md)（含 `/ops/roi` 运行时注入说明）  
> **与 M5 区分**：M5 ROI 见 [UX-M5-财务管理.md](./UX-M5-财务管理.md) **P-M5-003**（`/ops/finance/roi-analysis`）

---

## 1. 信息架构（IA）

### 1.1 菜单与路由

```
直播（/live · Football 运行时挂载）
  └─ 抖音投产管理  →  /ops/roi
       ?workbench=<key>   // 可选深链
```

- 侧栏入口由 `roi-tools.ts` 注入至已有 **Live** 分组；**不**占用 seed 菜单 6107 财务管理节点。
- 浏览器 Tab 标题随当前工作台变化（如「财务工作台」「作者 / 运营ROI」）。

### 1.2 单页内 IA：分析组 vs 运营工作台

| 分组 | 工作台 keys | 用户心智 |
|------|-------------|----------|
| **经营分析** | `author-roi` · `overview` · `report` | 看结果、看口径、看预测；读多写少 |
| **业务运营** | `account` · `session` · `expense` | 建主档、排期、发起费用 |
| **资金闭环** | `finance` · `cashier` | 确认成本 · 登记付款（OA finance 嵌入） |
| **承接与风控** | `wecom` · `ip` | 获客链接 · 开播 IP 黑名单 |
| **治理** | `scope` · `audit` · `permissions` | 授权 · 留痕 · 说明 |

页脚折叠 **`DesignNotes`**：业务流程、三周期、岗位表、漏斗、审计边界（与 PRD 同步版本）。

### 1.3 默认 landing（推荐）

与 `index.vue` `initialize()` 一致，便于验收：

| 角色倾向 | 默认 `workbench` |
|----------|------------------|
| 有 `manage` | `overview` |
| 仅 `finance` | `finance` |
| 仅 `cashier` | `cashier` |
| 仅 `account` | `account` |
| 仅 `session` | `session` |
| 有 `ipUse` 且无上述写岗 | `ip` |
| 其他可读 | `overview` |

URL 已带 `?workbench=` 且当前用户可见该 Tab 时，**以 URL 为准**。

---

## 2. 页面清单

| 页面 ID | 名称 | Football 路由 | 关联 FR | 鉴权 SSOT |
|---------|------|---------------|---------|-----------|
| P-M-Live-001 | 抖音投产管理 | `/ops/roi` | FR-M-Live-001～012 | `GET /ops/roi/bootstrap` → `capabilities` |

> 本模块为 **单页多工作台**；下表 `workbench` 为 P-M-Live-001 内 Tab，非独立 menu_id。

| workbench | Tab 标签 | 关联 FR |
|-----------|----------|---------|
| `author-roi` | 作者 / 运营ROI | FR-M-Live-004 |
| `overview` | 经营总览 | FR-M-Live-002 |
| `report` | 投入产出报表 | FR-M-Live-003 |
| `account` | 账号管理工作台 | FR-M-Live-005 |
| `session` | 新媒体运营工作台 | FR-M-Live-006 |
| `expense` | 费用申请与审批 | FR-M-Live-007 |
| `finance` | 财务工作台 | FR-M-Live-007 |
| `cashier` | 出纳工作台 | FR-M-Live-007 |
| `ip` | 开播 IP 与场次 | FR-M-Live-008 |
| `wecom` | 企微获客 | FR-M-Live-009 |
| `scope` | 人员与主播权限 | FR-M-Live-010 |
| `audit` | 操作日志 | FR-M-Live-011 |
| `permissions` | 岗位权限说明 | FR-M-Live-012 |

---

## 3. P-M-Live-001 全局布局（线框 · 文本）

```
+------------------------------------------------------------------+
| [加载中] / [bootstrap 失败 Alert] / [无 Tab 权限 Warning]          |
+------------------------------------------------------------------+
| el-tabs: 作者/运营ROI | 经营总览 | 投入产出报表 | ... (按 capabilities) |
+------------------------------------------------------------------+
| （当前工作台主体）                                                  |
+------------------------------------------------------------------+
| <details> 设计说明 · DesignNotes（可收起）                          |
+------------------------------------------------------------------+
```

| 区块 | 组件 | 说明 |
|------|------|------|
| 全局 Alert | `el-alert` | `loadError`：无法读取工作台；部分 records 失败时提示已读数据仍可用 |
| 工作台 Tabs | `el-tabs` `@tab-change` | 切换时 `router.replace({ query: { workbench } })` |
| 只读横幅 | 文案 | `readAll` 且无写 capability 时提示当前 Tab 只读 |
| 设计说明 | `DesignNotes.vue` | 默认 `open`；移动端单列栅格 |

---

## 4. 工作台线框与交互

### 4.1 `author-roi` — 作者 / 运营 ROI

```
[Info Alert] 作者是收入主线；运营按责任区间归集
[Sub-tabs] 作者ROI | 运营责任ROI | 领用与交接历史 | 唯一费用与来源核对
[Query Card] 作者多选 | 责任运营 | 基础日期 | 费用类型/来源/客户 | 高级三周期 Switch
[Summary 4 卡] 有效现金收入 | 已确认唯一成本 | 费用后余额 | 现金回收倍数
[Quality 行] 待核对条数 · 注册缺失 · 历史起止 · warnings
[Table] 汇总行 + 排行 + 分页
[Chart+Table] 趋势 | 成本类别结构
[Drawer] 订单/费用/客户/责任/未归属明细 · 导出
```

| 交互 | 规则 |
|------|------|
| 查询 | 筛选变更显示「筛选已修改，查询后生效」`el-tag` |
| 下钻 | 指标列 link 打开 drawer；`balance`/`recoveryMultiple` 打开「计算构成」 |
| 未归属 | 工具栏按钮展示 `unassignedRevenue/Cost` 金额 |
| 切换子 Tab | `author`↔`operator` 自动重新查询；`responsibility`/`costs` 加载独立子组件 |
| 导出 | CSV；文件名含维度与日期 |

**空态**：表格 `empty-text="当前范围没有可核验数据；不以演示数补齐"`。  
**错误态**：`el-alert type="error"` 展示接口 message；不保留上一轮 result。

### 4.2 `overview` — 经营总览

```
[Panel] 经营数据查询：快捷日期 | 开播日期 | 主播 | 账号 | 场次 | [查询]
[Summary 4 卡] 库存账号数 | 场次数 | 投入成本 | 总营收
[Collapse] 场次列表 → 点击进详情 drawer
[Panel] 整体获客与互动 · Metrics 组件
[Forecast] 回本预测（锁定当前 query）
```

| 交互 | 规则 |
|------|------|
| 归因提示 | `attributionStatus=pending_attribution` 时 info Alert |
| 未查询 | 汇总数字显示「—」；Metrics 区 `el-empty` |
| 与 report 关系 | Hint 引导需三周期时用「投入产出报表」 |

### 4.3 `report` — 投入产出报表

```
[Panel] 营收周期 | 成本周期 | 注册周期 （三个 daterange）
[Filters] 主播 | 账号 | 场次 | [搜索] [导出]
[汇总 / 展开场次 / 场均 Toggle]
[表格] 原报表字段含投入产出比、成本收益率、现金回收倍数
```

| 交互 | 规则 |
|------|------|
| 三周期 | 独立生效；搜索与导出同一组条件 |
| 比例 | 由分子分母重算；跨场人数不去重合计 |

### 4.4 `account` / `session` — 账号与新媒体运营

共用模式：**筛选行 + 表格 + 分页 + 详情 drawer/form**。

| 账号 | 新媒体运营 |
|------|------------|
| 采购资料、图片、价格、资质、封禁 | 排期、开下播、Metrics、鱼塘、小风车 |
| 库存与 `master-accounts` 待关联 | 下播截图、OCR 复核入口 |
| 发起采购类审批（钉钉权限核验后） | 费用关联 `sessionNo` |

详情 drawer 内：**附件**、**业务操作日志**入口（`auditRead`）、关联审批时间线。

### 4.5 `expense` · `finance` · `cashier` — OA 财务域

嵌入 **`OaWorkbench`**（`domain="finance"`）全宽主体；外层仅保留 Tabs 与全局 Alert。

| 工作台 | 用户目标 | 关键状态展示 |
|--------|----------|--------------|
| expense | 发起/跟踪报销、预支、欠款 | 钉钉模板 `canStart`；未核验时发起禁用 |
| finance | 确认成本、核销、应付 | 审批通过 ≠ 已确认成本 |
| cashier | 登记付款、合并清款 | 上传付款图；分摊与尚欠 |

行内 **`@audit`** 打开侧滑审计（`recordType` 依业务）；**`@open-session`** 跳转场次详情。

### 4.6 `ip` — 开播 IP

```
[当前 IP 检测] [手动输入 IP 校验] [黑名单列表]
```

封禁场次将 IP 前三段写入黑名单；结果仅为内部风险提示 copy。

### 4.7 `wecom` — 企微获客

`IntegrationsPanel`：链接列表、欢迎语编辑、客户列表；配置/回调/发送成功分态展示。

### 4.8 `scope` — 人员与主播权限

`PersonnelWorkbench`：运营—主播范围；`configureRoles` 控制是否可改岗位能力。

### 4.9 `audit` — 操作日志

```
[Filters] 模块 | 操作者 | 主播 | 动作 | 日期 | 关键词 | 业务编号
[Table] 列表分页
[Drawer] 详情：changes 前后值 · 敏感 masked
```

- **仅 GET**；无新增/编辑/删除按钮。  
- 筛选选项来自 `filters` 下拉（服务端按权限裁剪）。

### 4.10 `permissions` — 岗位权限说明

表格：岗位、人员示例、数据范围、允许、禁止；下方 capabilities `el-tag` 绿/灰对照当前登录人。

---

## 5. 关键控件与状态矩阵

### 5.1 capabilities → Tab 可见性

| capability | 影响 Tab |
|------------|----------|
| `report` | author-roi（部分）、overview、report |
| `readAll` | 全部可读 Tab（写仍受细粒度 capability 约束） |
| `account` / `session` / `finance` / `cashier` / `wecom` | 对应运营/资金 Tab |
| `manage` | scope；默认 landing overview |
| `auditRead` | audit；业务 drawer 内日志按钮 |
| `ipUse` | ip |

### 5.2 空态 / 错误态 / 加载态（统一约定）

| 场景 | 表现 |
|------|------|
| bootstrap 失败 | 顶部 error Alert，文案含登录/租户/授权 |
| 无任意 Tab | warning「尚未分配投产管理权限」 |
| 单 Tab 数据加载 | `v-loading` 或 panel 内 hint「正在查询…」 |
| 列表无数据 | 表格 `empty-text` 或 `el-empty`；**禁止**填充演示数 |
| 部分 records 失败 | 全局 warning；已加载 kind 仍可操作 |
| 钉钉权限慢/不可用 | 费用发起禁用 + note；**不**阻断其他 Tab（与 initialize 注释一致） |
| 企微接口失败 | 仅 wecom Tab 受影响 |
| 审计历史不完整 | 详情标注「未记录」/ `legacy`；不隐藏行 |

### 5.3 并发与切换

- 分析查询、明细 drawer 使用 generation 计数，**忽略过期响应**（与 `AuthorOperatorRoi` 一致）。  
- Tab 切换不强制销毁 `DesignNotes`；嵌入 OA 在 expense/finance/cashier 间切换时 remount 由 Vue `v-if` 控制。

---

## 6. 与 M5 ROI 页的 UX 对照

| 项 | P-M-Live-001 `/ops/roi` | P-M5-003 `/ops/finance/roi-analysis` |
|----|-------------------------|--------------------------------------|
| 筛选 | 主播/账号/场次/三周期/责任运营 | IP 组树、AccountSelect、人员维度 |
| 主指标 | 原报表三比例 + 作者/运营分析指标 | 卡片 ROI = 营收/成本合计 |
| 趋势 | 直播场次报表、analysis 趋势 | M5 折线/双轴/成本结构饼图 |
| 菜单 | 直播 → 抖音投产管理 | 财务管理 → ROI分析 |

交叉链接：M5 页脚或帮助区可链到 PRD §1.2；本页 `DesignNotes` 末段可文字链「账号台账 ROI 见财务管理」。

---

## 7. 页级 AC（UX）

**AC-M-Live-UX-001**（Tab 与 URL 同步）  
- When 点击「操作日志」Tab  
- Then URL 含 `workbench=audit` 且侧栏仍高亮「抖音投产管理」

**AC-M-Live-UX-002**（author-roi 高级三周期）  
- When 打开独立营收/成本/注册 Switch  
- Then 基础日期控件 disabled，展示三个独立 daterange

**AC-M-Live-UX-003**（只读全局查看）  
- Given `readAll` 且无 `session`  
- When 进入新媒体运营工作台  
- Then 无保存/发起类主按钮（readOnlyPage）

**AC-M-Live-UX-004**（审计只读）  
- When 进入 audit 工作台  
- Then 页面无 POST/PUT/DELETE 业务按钮；详情仅展示 changes

---

## CHANGELOG

| 日期 | 版本 | 说明 |
|------|------|------|
| 2026-10-30 | v1.0 | 首版：IA、12 工作台线框、状态矩阵、M5 对照 |

---

*原型截图入库时更新 [UX-OPS-页面原型索引.md](./UX-OPS-页面原型索引.md) P-M-Live-001 条目。*
