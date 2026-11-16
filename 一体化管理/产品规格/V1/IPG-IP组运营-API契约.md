# IPG - IP 组 API 契约（OPS 并入）

> **SSOT 字段与校验**：`docs/engineering/API-M1-运营管理.md` §2（路径前缀 OPS 为 `/admin-api/oa`，IMS 为 `/admin-api/ims`）。  
> 错误码：1001～1004 组 CRUD；**1203** 大组绑账号非法；**1204** 成员用户不存在（须 IMS/Football 可存 user id）。

## 树与 CRUD（IPG-001）

| # | 方法 | IMS 路径 | 说明 |
|---|------|----------|------|
| 1 | GET | `/admin-api/ims/ip-group/tree` | 全量树（管理员） |
| 1b | GET | `/admin-api/ims/ip-group/accessible-tree` | 数据权限过滤树（运营角色） |
| 2 | GET | `/admin-api/ims/ip-group/list` | 分页列表（keyword、groupType、status） |
| 3 | POST | `/admin-api/ims/ip-group/create` | 创建大组/小组 |
| 4 | PUT | `/admin-api/ims/ip-group/update` | 更新基本信息（含 level、sortOrder、remark、status） |
| 5 | DELETE | `/admin-api/ims/ip-group/delete?id=` | 删除（有成员/账号/作者则失败） |

**树节点 VO**（与 OPS 同构）：`id, groupName, groupType(BIG/SMALL), parentId, leaderUserName, memberCount, accountCount, anchorCount, level, status, children[]`

## 成员（IPG-002）

| # | 方法 | 路径 | 说明 |
|---|------|------|------|
| 6 | GET | `/admin-api/ims/ip-group/{id}/members` | 成员列表 |
| 7 | POST | `/admin-api/ims/ip-group/{id}/members` | 添加成员（userId + position + relationType） |
| 8 | PUT | `/admin-api/ims/ip-group/{id}/members/{memberId}` | 修改岗位/主兼 |
| 9 | DELETE | `/admin-api/ims/ip-group/{id}/members/{memberId}` | 移除成员 |

岗位枚举：`dict_position`（@InDict）；写入 userId 须 `FootballSystemUserValidator.resolveStorableUserId`（ADR-056）。

## 账号绑定（IPG-003）

| # | 方法 | 路径 | 说明 |
|---|------|------|------|
| 10 | GET | `/admin-api/ims/ip-group/{id}/accounts` | 已绑账号 |
| 11 | POST | `/admin-api/ims/ip-group/{id}/accounts` | 关联账号（仅 SMALL；accountId 选择器） |

## 关联作者（IPG-001 / IPG-004 组内）

| # | 方法 | 路径 | 说明 |
|---|------|------|------|
| 12 | GET | `/admin-api/ims/ip-group/{id}/anchors` | 关联作者列表 |
| 13 | POST | `/admin-api/ims/ip-group/{id}/anchors` | 绑定作者（`author_user.id`，ADR-051） |

## 统计（详情 Tab）

| # | 方法 | 路径 | 说明 |
|---|------|------|------|
| 14 | GET | `/admin-api/ims/ip-group/{id}/stats` | 粉丝/作品/账号/ROI 等聚合 |

## 作者与分析（独立页 IPG-004～005）

| # | 方法 | 路径 | 说明 |
|---|------|------|------|
| 15 | GET | `/admin-api/ims/ip-group/author/page` | 作者分页（P2） |
| 16 | GET | `/admin-api/ims/ops/account-analysis` | 账号分析 |
| 17 | GET | `/admin-api/ims/ops/work-analysis` | 作品/粉丝分析 |
| 18 | GET | `/admin-api/ims/ops/internal-content` | 内部内容分析 |

分析指标来自 **IMS 采集库**，实现期禁止回源 OPS 库。

## 扩展列

- `oa_ip_group.ding_dept_id`：可空，钉钉部门映射（IMS 组织同步）
