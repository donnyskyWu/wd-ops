# UX-VA-REPORT — 虚拟资产查询报表

> **版本**：v1.0 | 2026-08-28  
> **关联 PRD**：[`PRD-VA-REPORT-查询报表.md`](./PRD-VA-REPORT-查询报表.md)

---

## 1. 页面清单

| 页面 ID | 名称 | 路由 | FR |
|---------|------|------|-----|
| P-VA-R-001 | 账号穿透 — 搜索列表 | `/ops/analysis/report/asset-account` | FR-VA-R-001 |
| P-VA-R-002 | 账号穿透 — 详情 | `/ops/analysis/report/asset-account/:id` | FR-VA-R-001 |
| P-VA-R-003 | SIM 穿透 — 搜索 | `/ops/analysis/report/asset-sim` | FR-VA-R-002 |
| P-VA-R-004 | SIM 穿透 — 详情 | `/ops/analysis/report/asset-sim/:id` | FR-VA-R-002 |
| P-VA-R-005 | 执照穿透 — 搜索 | `/ops/analysis/report/asset-company` | FR-VA-R-003 |
| P-VA-R-006 | 执照穿透 — 详情 | `/ops/analysis/report/asset-company/:id` | FR-VA-R-003 |
| P-VA-R-007 | 实名人反向全景 | `/ops/analysis/report/asset-realname` | FR-VA-R-004 |

---

## 2. 布局规范

穿透详情页统一 **「左摘要 + 右多块折叠面板」** 布局：

```
┌─────────────────────────────────────────────┐
│ 面包屑 · 导出 CSV · 跳转维护（外链）          │
├──────────┬──────────────────────────────────┤
│ 摘要卡片  │ el-collapse 多块：                │
│ 头像/名称 │  · 关联资产                       │
│ 关键指标  │  · 领用/风险/预警                 │
│ 状态 Tag  │  · 成本/直播摘要                  │
└──────────┴──────────────────────────────────┘
```

- **只读**：表单控件一律 `disabled` 或纯文本
- **跳转维护**：右上角「编辑档案」→ 对应 M4 维护页（新 Tab）

---

## 3. P-VA-R-001/002 账号穿透

### 列表筛选

| 控件 | 字段 |
|------|------|
| DictSelect | platformType |
| Input | accountName / externalAccountId |
| IpGroupTreeSelect | ipGroupId |
| RealNameSelect | realnameId |
| CompanySelect | companyId |
| DictSelect | accountStatus |

### 详情区块（Collapse）

| Panel | 内容 |
|-------|------|
| 基础 | 平台、名称、UID、类型、状态、注册时间 |
| 采购 | 金额、日期、提交人、凭证缩略图（M5 只读） |
| 实名人 | 姓名、证号脱敏、关系人列表 |
| 公司与资质 | 公司名、信用代码、执照缩略图 |
| 通信 | 手机、SIM、套餐、下次缴费 |
| 组织 | IP 组、运营人、管理员、授权到期 |
| 领用 | 当前领用人 + 历任表格 |
| 风险 | 最近事件表格 |
| 预警 | 未处理条数 + 列表 |
| 直播摘要 | 场次 count、最近 10 场 table |
| 附件 | 证件 grid |

行内：**穿透视图** 从 M4 账号列表跳转带 accountId。

---

## 4. P-VA-R-003/004 SIM 穿透

列表：运营商、手机号脱敏、套餐、nextPaymentDate、关联账号数。

详情额外 Panel：**设备信息**（phone 设备号、保管人）、**绑定账号全平台表格**。

---

## 5. P-VA-R-005/006 执照穿透

列表：公司名、信用代码、法人、nextAnnualReviewDate。

详情 Panel：**绑定账号**、**绑定 SIM/手机**、**关联实名人**。

---

## 6. P-VA-R-007 实名人反向全景

### 搜索区（页顶固定）

| 控件 | 说明 |
|------|------|
| Input | 姓名（模糊） |
| Input | 身份证号（精确，18 位） |
| BTN-SEARCH | 查询 |

**互斥**：姓名与身份证至少填一；身份证优先精确。

### 结果区（单页五段）

| Section | 表格 |
|---------|------|
| §1 手机号/SIM | SIM 列表 |
| §2 平台账号 | 全平台 account 列表 |
| §3 营业执照 | company 列表 |
| §4 领用记录 | custody 列表 |
| §5 风险与预警 | risk + alert 合并时间线 |

空态：「未找到该实名人或名下无资产」。

---

## 7. 权限与脱敏

| 角色 | 身份证列 | 手机列 |
|------|----------|--------|
| 管理员/运营管理者 | 完整 | 完整 |
| 数据分析师 | 脱敏 | 脱敏 |
| 运营组长 | 不可见反向页 | 本组资产 |

---

## 8. 菜单 Seed

| menu_id | 名称 | path | parent |
|---------|------|------|--------|
| 6170 | 虚拟资产报表 | - | 数据分析 |
| 6171 | 账号穿透 | `/ops/analysis/report/asset-account` | 6170 |
| 6172 | SIM 穿透 | `/ops/analysis/report/asset-sim` | 6170 |
| 6173 | 执照穿透 | `/ops/analysis/report/asset-company` | 6170 |
| 6174 | 实名人全景 | `/ops/analysis/report/asset-realname` | 6170 |

权限前缀：`oa:asset-report:*`

---

## 9. 空/错/加载态

与 M6 报表一致：Skeleton → 空插图 → Banner 重试。

穿透详情某子块 API 失败：**单块降级**「加载失败」不影响其他块。
