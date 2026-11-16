# SYS - 系统管理 API 契约（OPS 并入）

> `/admin-api/ims/system` ｜ SYS-001～008

| # | 方法 | 路径 | 说明 |
|---|------|------|------|
| 1 | GET | `/system/user/page` | 用户分页 |
| 2 | POST/PUT | `/system/user` | 创建/更新（不可改 id） |
| 3 | GET | `/system/role/list` | 角色 |
| 4 | PUT | `/system/role/{id}/menus` | 角色菜单 |
| 5 | GET | `/system/menu/tree` | 菜单树 |
| 6 | GET | `/system/dict-type/list` | 字典类型 |
| 7 | GET | `/system/dict-data/list` | 字典数据 `dictType` |
| 8 | GET/PUT | `/system/param` | 参数列表/更新 by key |
| 9 | GET | `/system/operate-log/page` | 操作日志 |
| 10 | GET | `/system/login-log/page` | 登录日志 |
| 11 | GET | `/system/notify/page` | 通知 |
| 12 | GET | `/system/tenant/page` | 租户分页（SYS-008） |
| 13 | GET | `/system/tenant-package/simple-list` | 套餐下拉 |
| 14 | PUT | `/system/tenant/{id}` | 更新租户（含 `packageId`、状态） |

**租户隔离**：除 platform 运维接口外，上述业务接口 **服务端注入** `tenant_id` 过滤；跨租户访问 → **1504**。

错误码：1211 禁止修改用户主键；1212 权限码不存在；1213 参数 key 未知。业务校验 1503 枚举仍可用于字典。
