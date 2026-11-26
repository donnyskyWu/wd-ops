# 本地应用 Flyway V246（资产穿透分析菜单排序）

**背景**：V238 将 **6471 资产穿透分析** 挂于 **6108 公司资产管理**，`sort=2`，与 **6460 1 主体与人员** 并列，侧栏顺序错误。产品要求置于 6108 下**最后一位**（四分组之后）。

**脚本**：`football-module-ops-server/src/main/resources/db/migration/V246__asset_trace_analysis_menu_sort_last.sql`

## 6108 下兄弟菜单（修订前 · 本地实测）

| id | name | sort | type |
|----|------|------|------|
| 6436 | 资产总览 | 1 | 2 |
| 6460 | 1 主体与人员 | 2 | 1 |
| **6471** | **资产穿透分析** | **2** | 2 |
| 6461 | 2 终端与通信号 | 3 | 1 |
| 6462 | 3 账号 | 4 | 1 |
| 6463 | 4 网资与上线 | 5 | 1 |

`parent_id` 均为 **6108**；排序列 **`system_menu.sort`**（同 parent 内升序）。

## 手工（本地未跑 Flyway）

```powershell
Get-Content "scripts/integration-config/patch-asset-trace-menu-sort-v246-shenyu-system.sql" -Raw | mysql -h 127.0.0.1 -u root -proot shenyu-system
```

等价单条（本环境 max 兄弟 sort=5 → **6471 sort=6**）：

```sql
UPDATE shenyu-system.system_menu SET sort = 6, updater = 'patch-v246', update_time = NOW()
WHERE id = 6471 AND parent_id = 6108 AND deleted = 0;
```

## 验证

```sql
SELECT id, name, parent_id, sort, type, path
FROM shenyu-system.system_menu
WHERE parent_id = 6108 AND deleted = 0
ORDER BY sort, id;
```

期望 **6471** 的 `sort` 大于其余兄弟（本地：**6**）。刷新菜单缓存后重新登录查看侧栏。

## 绿场 / patch-v238

`scripts/integration-config/patch-asset-trace-menu-v238-shenyu-system.sql` 已改为 INSERT `sort=6`；从 V238 升上来的库执行本 patch 或 Flyway V246。