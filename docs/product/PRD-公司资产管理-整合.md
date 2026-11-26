# PRD — 公司资产管理（模块整合）

> **版本**：v0.3（2026-11-23）  
> **状态**：已确认（设计 + P0 菜单；P3-③ Spec 定稿；侧栏四分组 **选项 A**）  
> **SSOT 配套**：[`ADR-094-公司资产管理模块整合`](../adr/ADR-094-公司资产管理模块整合.md) · [`ADR-095-运营域名关联服务器与出口线路`](../adr/ADR-095-运营域名关联服务器与出口线路.md) · 原 M4 [`PRD-M4-账号管理`](./PRD-M4-账号管理.md) · 经营闭环开播资源见 [`PRD-神鱼运营管理-经营闭环`](./PRD-神鱼运营管理-经营闭环.md)

---

## 1. 概述

### 1.1 一句话

在「运营数据」下用单一二级目录 **公司资产管理** 承接原 **账号管理** 与 **开播资源**，统一维护公司主体、实名与通信资产、账号资产、开播网络与域名资产，并新增 **资产总览** 作为家底入口。

### 1.2 背景

| 现状 | 问题 |
|------|------|
| 账号链分散在「账号管理」 | 与开播所需的线路、域名割裂，运营需在两处跳转 |
| 「开播资源」独立成支 | 与公司主体、手机、账号缺乏同一信息架构 |
| 无总览页 | 管理层难以快速盘点各类资产数量与风险 |

### 1.3 目标

| 维度 | 目标 |
|------|------|
| 信息架构 | 一套菜单、**资产总览 + 四业务分组**、组内固定顺序，下线「账号管理」「开播资源」目录名 |
| 复用 | P0 仅迁菜单与总览占位；既有 CRUD/API 不动 |
| 扩展 | P1+ 补外包实名、设备、服务器、网站、IP 地址数据模型 |

---

## 2. 菜单结构（SSOT）

**父级**：运营数据（6100）→ **公司资产管理**（原 6108，path `company-asset`）

**侧栏结构（2026-11-23 用户选项 A）**：资产总览直挂 6108；其余功能页挂在四个 **`type=1` 分组**（6460–6463）下。分组无独立权限码；叶子 **path / component 不变**，静态路由仍为 `#/ops/company-asset/{leaf}`（见 ADR-094 §2.1）。

| 层级 | menu_id | 名称 | path（段） | 类型 | 说明 |
|------|---------|------|------------|------|------|
| 直挂 6108 | 6436 | 资产总览 | `overview` | 页面 | P1-③ 汇总；`GET .../company-asset/overview` |
| 分组 | 6460 | 1 主体与人员 | `subject` | 目录 | |
| └ | 6148 | 公司管理 | `company` | 页面 | 原 M4 |
| └ | 6152 | 实名人管理 | `realname` | 页面 | 原 M4 |
| └ | 6437 | 外包实名 | `outsourced-realname` | 页面 | P1-① |
| 分组 | 6461 | 2 终端与通信号 | `terminal` | 目录 | |
| └ | 6151 | 手机管理 | `phone` | 页面 | **手机 Option A**（§3.2） |
| └ | 6153 | 手机卡管理 | `simcard` | 页面 | |
| └ | 6438 | 设备管理 | `device` | 页面 | P1-② |
| 分组 | 6462 | 3 账号 | `account` | 目录 | |
| └ | 6149 | 平台账号管理 | `internal-account` | 页面 | 经营闭环增补 |
| └ | 6150 | 个人账号管理 | `personal-account` | 页面 | P1-⑥ |
| 分组 | 6463 | 4 网资与上线 | `network` | 目录 | |
| └ | 6439 | 服务器 | `server` | 页面 | P1-④ |
| └ | 6411 | IP 地址 | `ip-address` | 页面 | P2-① · `oa_exit_line` |
| └ | 6440 | 网站 | `website` | 页面 | P1-⑤ |
| └ | 6472 | 小程序 | `miniprogram` | 页面 | ADR-110 · P0 |
| └ | 6412 | 运营域名 | `ops-domain` | 页面 | 原开播资源 |
| └ | 6413 | 检测页 | `domain-check` | 页面 | `visible=0`，域名检测 |

**兼容**：`#/ops/internal/*`、`#/ops/broadcast/*` 由前端 redirect 至 `#/ops/company-asset/*`；`exit-line` → `ip-address`。

---

## 3. 业务规则（摘要）

### 3.1 继承 M4 铁律

强关联选择器 + 后端校验、`@InDict` 枚举、`tenant_id` 隔离、敏感字段 AES-256、业务码 1500–1504、用户身份 ADR-056 — **整合不改变**，见 GLOBAL-CONVENTIONS。

### 3.2 手机 Option A（已选）

- **定义**：继续使用现有 **手机管理** 实体（IMEI/品牌/型号等与 M4 FR-M4-003 一致）。
- **本期**：不将「手机」并入「设备管理」，不调整 `oa_phone` 表结构。
- **设备管理（P1）**：登记非手机类硬件（电脑、直播机等）；**领用人** `assignee_id` 须经 `FootballSystemUserValidator` 写入/回显。

### 3.3 外包实名（P1）

- 信息架构与 **实名人管理** 同型（列表、详情、脱敏、公司选择器）。
- 差异：主体类型为外包/代理，字段集在 P1 API Spec 锁定前 **禁止推断**。

### 3.4 IP 地址 vs 出口线路（P1 数据）

- P0：菜单与路由名改为 **IP 地址**，仍读写 `oa_exit_line`。
- P1：可选迁表/扩字段（独立 Slice + ADR 修订），本期 **禁止** 后端迁移脚本。

### 3.5 网站 vs 运营域名

- **运营域名**：开播选用、阶段、微信检测 — 沿用现有模块。
- **网站**：公司备案站点、管理页资产 — P1 新建，不与 `oa_ops_domain` 混用。

### 3.7 运营域名 · 服务器 / IP（P3-③ SSOT）

> 细则与 Flyway 附录见 [**ADR-095**](../adr/ADR-095-运营域名关联服务器与出口线路.md)。

| 关联 | 权威字段 | 维护入口 |
|------|----------|----------|
| 运营域名 → 服务器 | `oa_ops_domain.server_id` | 运营域名 **新增** / **编辑关联** |
| 运营域名 → IP（出口线路） | `oa_ops_domain.exit_line_id` | 同上；UI 称 **IP 地址**，表仍为 `oa_exit_line` |
| 网站 → 运营域名 | `oa_website.ops_domain_id` | **网站管理** 表单 |
| 网站 → 服务器 | `oa_website.server_id` | **网站管理** 表单 |

- 域名直挂与网站字段 **互不同步**；允许不一致。
- **禁止**合并或读写 `system_domain_config`。
- P2 **禁止**改 `oa_exit_line` 表结构；P3-③ 仅在 `oa_ops_domain` 增可空 FK 列。

---

## 4. 范围与切片

### 4.1 P0（本期）

| ID | 交付物 |
|----|--------|
| P0-1 | 本文档 + ADR-094 + 简版 UX |
| P0-2 | `system_menu` 整合（seed + Flyway V221；四分组 Flyway **V227**） |
| P0-3 | 资产总览 Vue 占位 + 新菜单 stub 页 |
| P0-4 | `ops.ts` 旧路径 redirect |

**Out of P0**：新表、IP 迁移、外包/设备/服务器/网站 API、总览聚合接口。

### 4.2 P1 建议（见 ADR §5）

外包实名 CRUD、设备+UserSelect、服务器、网站、IP 模型演进、~~资产总览真聚合~~（**P1-③ ✅**）、更新 `OPS-MENU-ROUTE-INDEX` / `oa-menu-permission-map.csv`、ux-routes 烟雾项。

| P1 切片 | 交付物 | 状态 |
|---------|--------|------|
| P1-① | `oa_outsourced_realname` + CRUD + 脱敏 + 总览计数 | ✅ |
| P1-② | `oa_device` + CRUD + UserSelect 领用人 + 总览计数 | ✅ |
| P1-③ | 资产总览租户聚合 API + `AssetOverview.vue` 指标回填 | ✅ |
| P1-④ | `oa_server` + CRUD + `dict_server_status` + 总览 server 计数 + `ServerSelect` | ✅ |
| P1-⑤ | `oa_website` + CRUD + `dict_website_*` + 总览 website 计数 + 服务器/运营域名可选关联 | ✅ |
| P1-⑥ | 个人账号页：`/ops/internal/personal-account/**` + `/internal/wework/**` CRUD；菜单 6150 | ✅ |

### 4.3 P2（整合收尾）

| P2 切片 | 交付物 | 状态 |
|---------|--------|------|
| P2-① | IP 地址：菜单 6411 `ip-address`、前端 redirect、`ExitLine` 页头/空态「IP 地址」、总览 `exitLine` 计数；API 仍为 `/ops/exit-line/*`；通知深链 `notifyOpsUser` → `/company-asset/ops-domain`；前端 `resolveOpsNavUrl` 兼容历史 `/broadcast|internal/…` | ✅ |

**Out of P2-①**：`oa_exit_line` 迁表/扩字段（ipv4、server_id 等）、权限码改名。

### 4.4 P3（网资关联只读）

| P3 切片 | 交付物 | 状态 |
|---------|--------|------|
| P3-① | 运营域名列表 **详情** 对话框：Tab「基本信息」+ Tab「关联网站」（只读）；关联网站数据来自 `GET /admin-api/ops/website/list?opsDomainId=`（`oa_website.ops_domain_id`，租户校验）；经网站反显 **关联服务器** 名称（只读） | ✅ |
| P3-② | 网站列表 **详情** 对话框：Tab「基本信息」（含 **关联服务器** 名称，只读）+ Tab「关联运营域名」（只读）；域名数据来自 `GET /admin-api/ops/ops-domain/get?id=`（`oa_website.ops_domain_id`，租户校验） | ✅ |

**Out of P3-① / P3-②**：无 `ops:website:list` / `ops:ops-domain:list` 时的跨权只读 API。

### 4.5 P3-③（运营域名直挂服务器与 IP）

| P3 切片 | 交付物 | 状态 |
|---------|--------|------|
| P3-③ | `oa_ops_domain` 增可空 `server_id`、`exit_line_id`（Flyway **V226**，见 ADR-095 附录）；`POST create` / **新增** `PUT update` 写入关联；`page`/`get` 富化 `serverName`、`exitLineName`；前端新增/编辑关联 + `ExitLineSelect`；列表列 **关联服务器** / **关联 IP**；详情基本信息 Tab 只读直挂服务器与 IP；权限仍 `ops:ops-domain:save|list` | ✅ |

**数据**

- 表 `oa_ops_domain` 在 `domain_name` 后增：`server_id`、`exit_line_id`（均可空，`tenant_id` 隔离；索引见 ADR-095）。
- **Out**：`oa_exit_line` / `oa_server` 改表；历史数据回填；`system_domain_config`。

**API**（`/admin-api/ops/ops-domain`）

- `OpsDomainSaveReq`：`serverId`、`exitLineId` 可选。
- `PUT /update`：`id` + 可选 `serverId`、`exitLineId`（清空传 `null`）。
- 校验：不存在 → 1501；跨租户 → 1504（与网站关联校验同型）。

**验收**

| AC | 期望 |
|----|------|
| AC-P3-03 | 执行 V226 后历史域名 `server_id`/`exit_line_id` 均为 NULL |
| AC-P3-04 | 新增与编辑关联可选填/清空 `ServerSelect`、`ExitLineSelect` |
| AC-P3-05 | 关联他租户 `server_id` 或 `exit_line_id` 保存返回 1504 |
| AC-P3-06 | 关联不存在 id 保存返回 1501 |
| AC-P3-07 | 列表与详情接口返回 `serverName`、`exitLineName`（未关联为 null） |
| AC-P3-08 | 详情「基本信息」只读展示直挂服务器与 IP；「关联网站」与 P3-① 一致 |
| AC-P3-09 | P3-② 网站详情 Tab 行为不变 |
| AC-P3-10 | 运营域名 **列表** 展示 **关联服务器**、**关联 IP** 列（名称富化；未关联显示 —） |

**Out of P3-③**：域名改名全量编辑；`oa_exit_line` 扩字段；开卖任务自动改读域名直挂字段。

### 4.6 资产盘点 IP 组挂接（P0 · 2026-11-24）

| ID | 交付物 | 状态 |
|----|--------|------|
| INV-P0-IP | `V228`：`oa_phone` / `oa_personal_wechat_account` / `oa_wework_employee` 增可空 `ip_group_id`；三实体 CRUD + 列表 `ipGroupId` 筛选 + `ipGroupName` 富化；前端 `PhoneManage`、个微、企微员工 `IpGroupTreeSelect` | ✅ |

**Out**：Excel 批量导入、资产总览按 IP 组聚合、平台账号式 `assertIpGroupAccessible` 必填。详见 [ADR-096](../adr/ADR-096-资产盘点IP组维度挂接.md)。

### 3.4 服务器（P1-④）

- 表 `oa_server`：`tenant_id`、`company_id`（CompanySelect + 后端租户校验）、`name`、`provider`（`dict_cloud_vendor`，可选 · `@InDict`）/`region`（手动输入）/`host_identifier` 可选、`status`（`dict_server_status`：IN_USE / IDLE / MAINTENANCE / DECOM）、`expire_date`、备注与标准审计字段。
- API：`/admin-api/ops/server/*`；权限 `ops:server:list|create|update|delete`。
- **Out of P1-④**：网站、IP 迁移、网站-服务器关联（→ **P1-⑤**）。

### 3.6 网站（P1-⑤）

- 表 `oa_website`：`tenant_id`；`company_id` / `server_id` / `ops_domain_id` 可选，写入前按租户校验关联实体；`name`、`access_url` 可选；`env`（`dict_website_env`：PROD / TEST，可选）；`status`（`dict_website_status`：IN_USE / IDLE / MAINTENANCE / DECOM）；备注与标准审计字段。
- API：`/admin-api/ops/website/*`；权限 `ops:website:list|create|update|delete`（菜单 6440，按钮 6450–6452）。
- 前端：`WebsiteManage.vue`；选择器 `CompanySelect`、`ServerSelect`、`OpsDomainSelect`。
- 资产总览增加 **网站** 租户计数。
- **Out of P1-⑤**：IP 地址（`oa_exit_line`）迁表 / 扩字段。

### 3.7 微信小程序（P0 · ADR-110）

- 表 `oa_miniprogram`：**仅微信**；`company_id` **必填**；`realname_id` / `phone_id` / `account_id`（`oa_account`）可选，租户 FK 校验；`name`、`app_id`（租户内唯一）必填；**不存 AppSecret**；`env` / `status` 复用 `dict_website_env` / `dict_website_status`。
- API：`/admin-api/ops/miniprogram/*`；权限 `ops:miniprogram:list|create|update|delete`（菜单 6472，按钮 6473–6475；6463 下 sort 4）。
- 前端：`MiniprogramManage.vue`；`CompanySelect`（必填）、`RealNameSelect`、`PhoneSelect`、`AccountSelect`。
- P0：资产总览 **小程序** 计数；公司 `linked-assets` 小程序分区。
- **Out**：开放平台同步、AppSecret、穿透 `entryType=miniprogram`。

---

## 5. 验收（P0）

| AC | 期望 |
|----|------|
| AC-P0-01 | 侧栏仅见「公司资产管理」，无「账号管理」「开播资源」 |
| AC-P0-02 | 侧栏为资产总览 + 四分组；组内叶子顺序与 §2 表一致（检测页仍隐藏） |
| AC-P0-03 | 资产总览可打开，展示占位文案与各子模块快捷入口 |
| AC-P0-04 | 公司/手机/平台账号等原页功能与整合前一致 |
| AC-P0-05 | 旧书签 `#/ops/internal/phone` 等可 redirect 到新路径 |
| AC-P0-06 | 「IP 地址」菜单打开仍为原出口线路维护页 |

---

## 6. 关联文档

| 文档 | 用途 |
|------|------|
| [`UX-公司资产管理-整合`](./UX-公司资产管理-整合.md) | 总览布局与命名 |
| [`PRD-M4-账号管理`](./PRD-M4-账号管理.md) | 原 FR 细节 |
| [`ADR-056-Football用户身份SSOT`](../adr/ADR-056-Football用户身份SSOT.md) | 设备领用人 |
| [`ADR-090-出口线路维护人与运营域名检测口径`](../adr/ADR-090-出口线路维护人与运营域名检测口径.md) | 线路/域名 |