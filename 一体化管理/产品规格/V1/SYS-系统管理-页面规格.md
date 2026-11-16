# SYS - 系统管理 页面规格（OPS M9 并入）

> 依据：完整 PRD SYS-001～007；OPS `PRD-M9-系统管理.md`。AUTH-001～003 仍见 `AUTH-权限管理-页面规格.md`。  
> 前缀：`/admin-api/ims/system`

### 0.1 侧栏信息架构（走查 #15）

默认进入 **系统管理 → 用户**（`sysUser`）。废止完整原型单页「系统管理」七 Tab 混排。

```
系统与权限（L1 侧栏组）
└── 系统管理（L2 nav-sub-g）
    ├── 用户        /ims/system/user     SYS-001
    ├── 角色        /ims/system/role     SYS-002
    ├── 菜单        /ims/system/menu     SYS-003
    ├── 字典        /ims/system/dict     SYS-004
    ├── 参数        /ims/system/param    SYS-005
    ├── 日志        /ims/system/log      SYS-006
    ├── 通知        /ims/system/notify   SYS-007
    └── 租户套餐    /ims/system/tenant   SYS-008
```

**SYS-008（2026-10-01 · ADR-IMS-007）**：对齐 OPS **FR-M9-003** 租户管理 — 租户列表、绑定 **租户套餐**（`system_tenant_package`）、启用/停用；数据来自 **`system_tenant`** / **`system_tenant_package`**（shenyu-system SSOT）。权限：`ims:tenant:query`、`ims:tenant:update`（映射 `system:tenant:*` / `system:tenant-package:query`）。**不出** 套餐 CRUD 业务规则扩展（沿用 OPS 摘要：分配套餐、状态切换）。

## 页面

| 页面 | 路由 | 导航级别 | 功能点 |
|------|------|----------|--------|
| P1 用户 | `/ims/system/user` | L3 · 系统管理 | SYS-001 |
| P2 角色 | `/ims/system/role` | L3 · 系统管理 | SYS-002 |
| P3 菜单 | `/ims/system/menu` | L3 · 系统管理 | SYS-003 |
| P4 字典 | `/ims/system/dict` | L3 · 系统管理 | SYS-004 |
| P5 参数 | `/ims/system/param` | L3 · 系统管理 | SYS-005 |
| P6 日志 | `/ims/system/log` | L3 · 系统管理 | SYS-006 |
| P7 通知 | `/ims/system/notify` | L3 · 系统管理 | SYS-007 |
| P8 租户套餐 | `/ims/system/tenant` | L3 · 系统管理 | SYS-008 |

通用：左侧可部门树（用户页）；敏感列脱敏；权限码展示兼容 `ops:*`；**全模块查询须带 ctx.tenantId**（ADR-IMS-007）。

## P8 租户套餐（SYS-008）

QueryBar：租户名/联系人/状态。表格：租户 ID、名称、**套餐名称**、过期时间、状态。操作：分配套餐（抽屉 · 套餐下拉 · 确认）。**禁止**手输 menuId；套餐变更后菜单可见性由 **`system_tenant_package_menu`** 决定（与 OPS 一致）。

## P3 菜单

表格：菜单 ID、名称（目录缩进）、路由、权限码（兼容 `ops:*`）、类型（目录/菜单/按钮）、可见。抽屉：名称、路由、权限码、类型。数据来源 `GET /system/menu/tree`。

## P4 字典

左：字典类型列表（`dictType` + 值数量）。右：选中类型的 `dictLabel` / `dictValue` / 排序 / 状态。规则：`dictType` 小写+下划线；`dictValue` 全大写+下划线；停用值不可删。须含并入 OPS 业务字典：`dict_sop_node_type`、`dict_document_type`、`dict_marketing_plan_type`、`dict_position`、`dict_platform_type`、`dict_content_type`、`dict_ai_scene` 等（与系统字典合并）。

## P1 用户

查询：用户名/手机/部门/状态。表格：`system_users.id`、昵称、部门、IMS 角色、钉钉 userid、手机、状态。抽屉：IMS 角色。禁止改用户主键。

## P5 参数（必含 key）

`work.task.confirm.auto-ai-generate`（bool，默认 false）、`content.review.*`、钉钉开关、`air.key.ip_whitelist.enabled`。

## 规则

- 用户主键 = Football `system_users.id`（HTTP 读取）。角色菜单不回写 Football。
- 字典合并系统字典 + 营销计划等业务字典。
- 日志仅记 IMS 新操作。
