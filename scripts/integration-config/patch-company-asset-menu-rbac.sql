-- ADR-094 公司资产管理：菜单元数据对齐 + 角色菜单补缺（manual-local / idempotent）
-- 目标库：shenyu-system · tenant_id=1 · user_type=2（Ops 菜单）

SET NAMES utf8mb4;

-- 1) 目录 6108 与父级 6100
UPDATE system_menu
SET name = '公司资产管理',
    path = 'company-asset',
    icon = 'ep:box',
    parent_id = 6100,
    sort = 8,
    status = 0,
    visible = b'1',
    always_show = b'1',
    user_type = 2,
    deleted = b'0',
    updater = 'patch-adr094'
WHERE id = 6108;

UPDATE system_menu
SET name = '运营数据',
    path = '/ops',
    visible = b'1',
    status = 0,
    user_type = 2,
    deleted = b'0',
    updater = 'patch-adr094'
WHERE id = 6100;

-- 开播资源目录下线（子项已挂 6108）
UPDATE system_menu
SET visible = b'0', always_show = b'0', updater = 'patch-adr094'
WHERE id = 6410 AND deleted = b'0';

-- 2) ADR-094 子菜单：缺则插入（与 seed-oa-system-menu.sql 一致）
INSERT INTO system_menu (id, name, permission, type, sort, parent_id, path, icon, component, component_name, status, visible, keep_alive, always_show, creator, user_type)
SELECT 6436, '资产总览', 'ops:home:view', 2, 1, 6108, 'overview', 'ep:odometer', 'ops/company-asset/AssetOverview', 'AssetOverview', 0, b'1', b'1', b'1', 'patch-adr094', 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6436);

INSERT INTO system_menu (id, name, permission, type, sort, parent_id, path, icon, component, component_name, status, visible, keep_alive, always_show, creator, user_type)
SELECT 6437, '外包实名', 'ops:outsourced-realname:list', 2, 4, 6108, 'outsourced-realname', 'ep:user', 'ops/company-asset/OutsourcedRealnameManage', 'OutsourcedRealname', 0, b'1', b'1', b'1', 'patch-adr094', 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6437);

INSERT INTO system_menu (id, name, permission, type, sort, parent_id, path, icon, component, component_name, status, visible, keep_alive, always_show, creator, user_type)
SELECT 6438, '设备管理', 'ops:device:list', 2, 7, 6108, 'device', 'ep:cpu', 'ops/company-asset/DeviceManage', 'DeviceManage', 0, b'1', b'1', b'1', 'patch-adr094', 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6438);

INSERT INTO system_menu (id, name, permission, type, sort, parent_id, path, icon, component, component_name, status, visible, keep_alive, always_show, creator, user_type)
SELECT 6439, '服务器', 'ops:server:list', 2, 10, 6108, 'server', 'ep:monitor', 'ops/company-asset/ServerManage', 'ServerManage', 0, b'1', b'1', b'1', 'patch-adr094', 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6439);

INSERT INTO system_menu (id, name, permission, type, sort, parent_id, path, icon, component, component_name, status, visible, keep_alive, always_show, creator, user_type)
SELECT 6440, '网站', 'ops:website:list', 2, 12, 6108, 'website', 'ep:chrome-filled', 'ops/company-asset/WebsiteManage', 'WebsiteManage', 0, b'1', b'1', b'1', 'patch-adr094', 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6440);

-- 3) 超级管理员：6108 全树（含按钮 6441–6452、6414–6417）
INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id, user_type)
SELECT 1, m.id, 'patch-adr094', 1, 2
FROM system_menu m
WHERE m.deleted = b'0'
  AND (
      m.id = 6108
      OR m.parent_id = 6108
      OR m.parent_id IN (6460, 6461, 6462, 6463)
      OR m.parent_id IN (6437, 6438, 6439, 6440, 6411, 6412, 6149)
  )
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu rm
      WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.deleted = b'0'
  );

-- 4) 已有 6108 的租户角色：补 ADR-094 新增页 + 开播资源迁入项（与旧 6148–6153 同级授予）
INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id, user_type)
SELECT r.id, m.id, 'patch-adr094', 1, 2
FROM system_role r
INNER JOIN system_menu m ON m.id IN (
    6108, 6460, 6461, 6462, 6463, 6436, 6437, 6438, 6439, 6440, 6411, 6412, 6413,
    6441, 6442, 6443, 6444, 6445, 6446,
    6447, 6448, 6449, 6450, 6451, 6452,
    6414, 6415, 6416, 6417, 6174
)
WHERE r.tenant_id = 1
  AND r.deleted = b'0'
  AND m.deleted = b'0'
  AND EXISTS (
      SELECT 1 FROM system_role_menu x
      WHERE x.role_id = r.id AND x.menu_id = 6108 AND x.deleted = b'0'
  )
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu rm
      WHERE rm.role_id = r.id AND rm.menu_id = m.id AND rm.deleted = b'0'
  );