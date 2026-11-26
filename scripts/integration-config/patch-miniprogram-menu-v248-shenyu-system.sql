-- ADR-110：与 V248 Flyway 同内容（本地未跑 Flyway 时手工执行 shenyu-system）

UPDATE system_menu
SET sort = 5, updater = 'patch-v248', update_time = NOW()
WHERE id = 6412 AND parent_id = 6463 AND deleted = b'0';

UPDATE system_menu
SET sort = 6, updater = 'patch-v248', update_time = NOW()
WHERE id = 6413 AND parent_id = 6463 AND deleted = b'0';

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator, user_type
)
SELECT
    6472, '小程序', 'ops:miniprogram:list', 2, 4, 6463, 'miniprogram', 'ep:cellphone',
    'ops/company-asset/MiniprogramManage', 'MiniprogramManage', 0, b'1', b'1', b'1', 'patch-v248', 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6472);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator, user_type
)
SELECT 6473, '小程序创建', 'ops:miniprogram:create', 3, 1, 6472, '', '', '', '', 0, b'1', b'1', b'1', 'patch-v248', 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6473);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator, user_type
)
SELECT 6474, '小程序更新', 'ops:miniprogram:update', 3, 2, 6472, '', '', '', '', 0, b'1', b'1', b'1', 'patch-v248', 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6474);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator, user_type
)
SELECT 6475, '小程序删除', 'ops:miniprogram:delete', 3, 3, 6472, '', '', '', '', 0, b'1', b'1', b'1', 'patch-v248', 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6475);