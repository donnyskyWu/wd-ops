# 本地应用 Flyway V238（资产穿透分析菜单）

**脚本**：`football-module-ops-server/src/main/resources/db/migration/V238__asset_trace_analysis_menu.sql`

## 手动（本地未跑 Flyway）

```powershell
Get-Content "scripts/integration-config/patch-asset-trace-menu-v238-shenyu-system.sql" -Raw | mysql -h 127.0.0.1 -u root -proot "shenyu-system"
```

## 验证

```sql
SELECT id, name, parent_id, path, component FROM `shenyu-system`.system_menu WHERE id = 6471;
SELECT role_id, menu_id FROM `shenyu-system`.system_role_menu WHERE menu_id = 6471 AND deleted = 0;
```

菜单挂 **6108**；**排序**见 [**APPLY-V246-asset-trace-menu-sort.md**](APPLY-V246-asset-trace-menu-sort.md)（V246 / `sort=6`，6108 下最后一位）。刷新前端菜单缓存后侧栏可见「资产穿透分析」。