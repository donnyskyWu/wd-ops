-- ADR-094 选项 A：四分组目录（6460–6463）+ reparent；与 V227 Flyway 同内容（manual-local / idempotent）
-- 目标库：shenyu-system（本地 integration 与 Beta 同名）

SET NAMES utf8mb4;

INSERT INTO system_menu (id, name, permission, type, sort, parent_id, path, icon, component, component_name, status, visible, keep_alive, always_show, creator, user_type)
SELECT 6460, '1 主体与人员', '', 1, 2, 6108, 'subject', 'ep:folder', NULL, NULL, 0, b'1', b'1', b'1', 'patch-v227', 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6460);

INSERT INTO system_menu (id, name, permission, type, sort, parent_id, path, icon, component, component_name, status, visible, keep_alive, always_show, creator, user_type)
SELECT 6461, '2 终端与通信号', '', 1, 3, 6108, 'terminal', 'ep:folder', NULL, NULL, 0, b'1', b'1', b'1', 'patch-v227', 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6461);

INSERT INTO system_menu (id, name, permission, type, sort, parent_id, path, icon, component, component_name, status, visible, keep_alive, always_show, creator, user_type)
SELECT 6462, '3 账号', '', 1, 4, 6108, 'account', 'ep:folder', NULL, NULL, 0, b'1', b'1', b'1', 'patch-v227', 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6462);

INSERT INTO system_menu (id, name, permission, type, sort, parent_id, path, icon, component, component_name, status, visible, keep_alive, always_show, creator, user_type)
SELECT 6463, '4 网资与上线', '', 1, 5, 6108, 'network', 'ep:folder', NULL, NULL, 0, b'1', b'1', b'1', 'patch-v227', 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6463);

UPDATE system_menu SET parent_id = 6460, sort = 1, updater = 'patch-v227' WHERE id = 6148 AND deleted = b'0';
UPDATE system_menu SET parent_id = 6460, sort = 2, updater = 'patch-v227' WHERE id = 6152 AND deleted = b'0';
UPDATE system_menu SET parent_id = 6460, sort = 3, updater = 'patch-v227' WHERE id = 6437 AND deleted = b'0';
UPDATE system_menu SET parent_id = 6461, sort = 1, updater = 'patch-v227' WHERE id = 6151 AND deleted = b'0';
UPDATE system_menu SET parent_id = 6461, sort = 2, updater = 'patch-v227' WHERE id = 6153 AND deleted = b'0';
UPDATE system_menu SET parent_id = 6461, sort = 3, updater = 'patch-v227' WHERE id = 6438 AND deleted = b'0';
UPDATE system_menu SET parent_id = 6462, sort = 1, updater = 'patch-v227' WHERE id = 6149 AND deleted = b'0';
UPDATE system_menu SET parent_id = 6462, sort = 2, updater = 'patch-v227' WHERE id = 6150 AND deleted = b'0';
UPDATE system_menu SET parent_id = 6463, sort = 1, updater = 'patch-v227' WHERE id = 6439 AND deleted = b'0';
UPDATE system_menu SET parent_id = 6463, sort = 2, updater = 'patch-v227' WHERE id = 6411 AND deleted = b'0';
UPDATE system_menu SET parent_id = 6463, sort = 3, updater = 'patch-v227' WHERE id = 6440 AND deleted = b'0';
UPDATE system_menu SET parent_id = 6463, sort = 4, updater = 'patch-v227' WHERE id = 6412 AND deleted = b'0';
UPDATE system_menu SET parent_id = 6463, sort = 5, updater = 'patch-v227' WHERE id = 6413 AND deleted = b'0';
UPDATE system_menu SET parent_id = 6108, sort = 1, updater = 'patch-v227' WHERE id = 6436 AND deleted = b'0';

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id, user_type)
SELECT DISTINCT rm.role_id, g.id, 'patch-v227', rm.tenant_id, 2
FROM system_role_menu rm
JOIN system_menu g ON g.id IN (6460, 6461, 6462, 6463) AND g.deleted = b'0'
WHERE rm.menu_id = 6108 AND rm.deleted = b'0'
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu x
      WHERE x.role_id = rm.role_id AND x.menu_id = g.id AND x.deleted = b'0'
  );

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id, user_type)
SELECT 1, m.id, 'patch-v227', 1, 2
FROM system_menu m
WHERE m.id IN (6460, 6461, 6462, 6463) AND m.deleted = b'0'
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu rm
      WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.deleted = b'0'
  );