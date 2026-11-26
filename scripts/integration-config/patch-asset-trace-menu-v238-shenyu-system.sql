-- ADR-106：资产穿透分析菜单（与 V238 Flyway 同内容；本地未跑 Flyway 时手工执行）
-- 排序：绿场 INSERT sort=6（6108 下最后）；已存在库请另跑 patch-asset-trace-menu-sort-v246-shenyu-system.sql
-- 用法：mysql -h 127.0.0.1 -u root -proot < scripts/integration-config/patch-asset-trace-menu-v238-shenyu-system.sql

INSERT INTO `shenyu-system`.system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6471, '资产穿透分析', 'ops:home:view', 2, 6, 6108, 'asset-trace', 'ep:connection',
    'ops/company-asset/AssetTraceAnalysis', 'AssetTraceAnalysis', 0, b'1', b'1', b'1', 'patch-v238'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `shenyu-system`.system_menu WHERE id = 6471);

INSERT INTO `shenyu-system`.system_role_menu (role_id, menu_id, creator, tenant_id)
SELECT 1, 6471, 'patch-v238', 1
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_role_menu rm
    WHERE rm.role_id = 1 AND rm.menu_id = 6471 AND rm.deleted = b'0'
);