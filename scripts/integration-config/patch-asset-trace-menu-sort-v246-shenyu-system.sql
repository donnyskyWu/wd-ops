-- ADR-106：资产穿透分析菜单排序（与 V246 Flyway 同内容；本地未跑 Flyway 时手工执行）
-- 用法：Get-Content scripts/integration-config/patch-asset-trace-menu-sort-v246-shenyu-system.sql -Raw | mysql -h 127.0.0.1 -u root -proot shenyu-system

UPDATE system_menu m
INNER JOIN (
    SELECT COALESCE(MAX(sort), 0) + 1 AS target_sort
    FROM system_menu
    WHERE parent_id = 6108 AND deleted = b'0' AND id <> 6471
) t ON 1 = 1
SET m.sort = t.target_sort,
    m.updater = 'patch-v246',
    m.update_time = NOW()
WHERE m.id = 6471 AND m.parent_id = 6108 AND m.deleted = b'0';