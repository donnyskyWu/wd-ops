-- =============================================================================
-- 用途：M-Live 投产比 · 原生只读边界（ROI 媒体委托读）+ ROI 分析维度字典 + M5 财务 ROI 菜单/角色授权
-- 目标库：shenyu-system
-- 执行顺序：在 shenyu-ops.sql 之后、ops-server 发版前（见 README.md）
-- 幂等性：是（CREATE IF NOT EXISTS；字典 NOT EXISTS / ON DUPLICATE KEY UPDATE）
-- 回滚：生产需备份；边界表可停用行；字典勿删历史业务引用
-- 关联：ADR-084；native_read_boundary_20261030.md；Flyway V42 dict_roi_dimension
-- 生成：python docs/delivery/handover/sql-release-20261105/_build_sql_release_20261105.py
-- 说明：本库脚本无 CREATE FUNCTION/触发器，无需 log_bin_trust_function_creators（1419）
-- =============================================================================

SET NAMES utf8mb4;
USE `shenyu-system`;


-- =============================================================================
-- Section A: 原生只读边界表
-- SSOT: native_read_boundary_20261030.sql
-- =============================================================================

-- Native read boundary v1. Target database: shenyu-system, MySQL >= 8.0.29.
-- Additive EMPTY tables only. NO employee/role assignment, financial write or historical backfill.
-- Execution: native read boundary schema before deploying system/member/pay adapters.
-- Repeatable CREATE; existing same-name schema must be reviewed, never silently dropped.

CREATE TABLE IF NOT EXISTS system_native_read_boundary (
  id BIGINT NOT NULL AUTO_INCREMENT,
  tenant_id BIGINT NOT NULL,
  admin_user_id BIGINT NOT NULL,
  role_id BIGINT NOT NULL,
  boundary_kind VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  business_match_type INT NULL,
  evidence_ref VARCHAR(512) NOT NULL,
  allow_export TINYINT NOT NULL DEFAULT 0,
  enabled TINYINT NOT NULL DEFAULT 0,
  valid_from DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  valid_until DATETIME NULL,
  creator VARCHAR(64) NOT NULL DEFAULT '',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updater VARCHAR(64) NOT NULL DEFAULT '',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted BIT(1) NOT NULL DEFAULT b'0',
  PRIMARY KEY (id),
  KEY idx_native_boundary_principal (tenant_id,admin_user_id,enabled,deleted,role_id),
  CONSTRAINT ck_native_boundary_kind CHECK (
    (boundary_kind='AUTHOR' AND business_match_type IS NULL) OR
    (boundary_kind='SERVICE' AND business_match_type IS NOT NULL AND business_match_type BETWEEN 1 AND 5)),
  CONSTRAINT ck_native_boundary_export CHECK (allow_export IN (0,1)),
  CONSTRAINT ck_native_boundary_identity CHECK (admin_user_id>0 AND role_id>0),
  CONSTRAINT ck_native_boundary_interval CHECK (valid_until IS NULL OR valid_until>valid_from),
  CONSTRAINT ck_native_boundary_evidence CHECK (CHAR_LENGTH(TRIM(evidence_ref))>0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Explicit native admin read restriction; no menu or financial-write grant';

CREATE TABLE IF NOT EXISTS system_native_service_subject (
  id BIGINT NOT NULL AUTO_INCREMENT,
  tenant_id BIGINT NOT NULL,
  boundary_id BIGINT NOT NULL,
  subject_type VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  subject_id BIGINT NOT NULL,
  servicing_admin_user_id BIGINT NOT NULL,
  service_team_id BIGINT NULL,
  evidence_ref VARCHAR(512) NOT NULL,
  team_authorization_ref VARCHAR(512) NOT NULL DEFAULT '',
  enabled TINYINT NOT NULL DEFAULT 0,
  valid_from DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  valid_until DATETIME NULL,
  creator VARCHAR(64) NOT NULL DEFAULT '',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updater VARCHAR(64) NOT NULL DEFAULT '',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted BIT(1) NOT NULL DEFAULT b'0',
  PRIMARY KEY (id),
  KEY idx_native_service_boundary (tenant_id,boundary_id,enabled,deleted,subject_type,subject_id),
  CONSTRAINT ck_native_service_type CHECK (subject_type IN ('CUSTOMER','LIVE_CODE')),
  CONSTRAINT ck_native_service_ids CHECK (boundary_id>0 AND subject_id>0 AND servicing_admin_user_id>0),
  CONSTRAINT ck_native_service_interval CHECK (valid_until IS NULL OR valid_until>valid_from),
  CONSTRAINT ck_native_service_evidence CHECK (CHAR_LENGTH(TRIM(evidence_ref))>0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Actual served customer/live-code evidence; follows and remarks are insufficient';
CREATE TABLE IF NOT EXISTS system_native_service_team_member (
  id BIGINT NOT NULL AUTO_INCREMENT,
  tenant_id BIGINT NOT NULL,
  team_id BIGINT NOT NULL,
  leader_admin_user_id BIGINT NOT NULL,
  member_admin_user_id BIGINT NOT NULL,
  business_match_type INT NOT NULL,
  evidence_ref VARCHAR(512) NOT NULL,
  enabled TINYINT NOT NULL DEFAULT 0,
  valid_from DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  valid_until DATETIME NULL,
  creator VARCHAR(64) NOT NULL DEFAULT '',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updater VARCHAR(64) NOT NULL DEFAULT '',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted BIT(1) NOT NULL DEFAULT b'0',
  PRIMARY KEY (id),
  KEY idx_native_team_current (tenant_id,team_id,business_match_type,enabled,deleted),
  CONSTRAINT ck_native_team_identity CHECK (team_id>0 AND leader_admin_user_id>0 AND member_admin_user_id>0),
  CONSTRAINT ck_native_team_business CHECK (business_match_type BETWEEN 1 AND 5),
  CONSTRAINT ck_native_team_interval CHECK (valid_until IS NULL OR valid_until>valid_from),
  CONSTRAINT ck_native_team_evidence CHECK (CHAR_LENGTH(TRIM(evidence_ref))>0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Explicit current native service leader/member relation; no department/name inference';

-- Validate SHOW CREATE TABLE, zero rows at first install, and native role freshness before enabling any grant.
-- Rollback app release first, retain additive tables/evidence; no DROP in automated rollback.

-- =============================================================================
-- Section B: dict_roi_dimension
-- SSOT: V42__dict_roi_dimension.sql (system 读路径)
-- =============================================================================

-- Section B: dict_roi_dimension（Flyway V42 → shenyu-system 读路径）
-- DictService @DS("system")；与 ops 库 sys_dict_* 解耦

INSERT INTO system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT 'ROI分析维度', 'dict_roi_dimension', 0, 'M-Live/ROI handoff 20261105 from V42', 'sql-release-20261105', NOW(), 'sql-release-20261105', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
  SELECT 1 FROM system_dict_type WHERE type = 'dict_roi_dimension' AND deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, 'IP组', 'IP_GROUP', 'dict_roi_dimension', 0, '', '', 'V42', 'sql-release-20261105', NOW(), 'sql-release-20261105', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
  SELECT 1 FROM system_dict_data WHERE dict_type = 'dict_roi_dimension' AND value = 'IP_GROUP' AND deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '账号', 'ACCOUNT', 'dict_roi_dimension', 0, '', '', 'V42', 'sql-release-20261105', NOW(), 'sql-release-20261105', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
  SELECT 1 FROM system_dict_data WHERE dict_type = 'dict_roi_dimension' AND value = 'ACCOUNT' AND deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '人员', 'PERSON', 'dict_roi_dimension', 0, '', '', 'V42', 'sql-release-20261105', NOW(), 'sql-release-20261105', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
  SELECT 1 FROM system_dict_data WHERE dict_type = 'dict_roi_dimension' AND value = 'PERSON' AND deleted = b'0'
);

-- =============================================================================
-- Section C: M5 财务 ROI 菜单、finance 角色与 role_menu
-- SSOT: docs/deploy/ops-greenfield-production/sql/02-shenyu-system-menus.sql (6100/6107/6146/6147, finance, 70000/70071/70036/70037)
-- 数据源：127.0.0.1 shenyu-system 实测行（2026-11-10）；幂等 INSERT … WHERE NOT EXISTS
-- 说明：M-Live「抖音投产管理」侧栏仍由 roi-tools.ts 运行时注入；Section D 补齐 system_menu 供管理后台「菜单管理」与交接 SQL 可见（与 Section C M5 菜单无关）
-- =============================================================================

INSERT INTO system_menu (id, name, permission, type, sort, parent_id, path, icon, component, component_name, status, visible, keep_alive, always_show, creator, user_type)
SELECT 6100, '运营数据', '', 1, 5, 0, '/ops', 'ep:data-analysis', NULL, NULL, 0, b'1', b'1', b'1', 'integration', 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6100);

INSERT INTO system_menu (id, name, permission, type, sort, parent_id, path, icon, component, component_name, status, visible, keep_alive, always_show, creator, user_type)
SELECT 6107, '财务管理', '', 1, 7, 6100, 'finance', 'ep:folder', NULL, NULL, 0, b'1', b'1', b'1', 'integration', 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6107);

INSERT INTO system_menu (id, name, permission, type, sort, parent_id, path, icon, component, component_name, status, visible, keep_alive, always_show, creator, user_type)
SELECT 6146, '账号成本管理', 'ops:cost:list', 2, 1, 6107, 'account-cost', 'ep:document', 'ops/finance/AccountCostManage', 'AccountCost', 0, b'1', b'1', b'1', 'integration', 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6146);

INSERT INTO system_menu (id, name, permission, type, sort, parent_id, path, icon, component, component_name, status, visible, keep_alive, always_show, creator, user_type)
SELECT 6147, 'ROI分析', 'ops:roi:list', 2, 2, 6107, 'roi-analysis', 'ep:document', 'ops/finance/RoiAnalysis', 'RoiAnalysis', 0, b'1', b'1', b'1', 'integration', 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6147);

-- super_admin（role_id=1）：父级目录 + 财务 ROI 页，避免侧栏丢父节点
INSERT INTO system_role_menu (id, role_id, menu_id, creator, tenant_id, user_type)
SELECT 70000, 1, 6100, 'sql-release-20261105', 1, 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_role_menu WHERE id = 70000);

INSERT INTO system_role_menu (id, role_id, menu_id, creator, tenant_id, user_type)
SELECT 70071, 1, 6107, 'sql-release-20261105', 1, 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_role_menu WHERE id = 70071);

INSERT INTO system_role_menu (id, role_id, menu_id, creator, tenant_id, user_type)
SELECT 70036, 1, 6146, 'sql-release-20261105', 1, 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_role_menu WHERE id = 70036);

INSERT INTO system_role_menu (id, role_id, menu_id, creator, tenant_id, user_type)
SELECT 70037, 1, 6147, 'sql-release-20261105', 1, 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_role_menu WHERE id = 70037);

-- 财务人员（finance）：投产比交接常用角色（备注含成本/ROI）
INSERT INTO system_role (
    name, code, sort, data_scope, data_scope_dept_ids, status, type, remark,
    creator, create_time, updater, update_time, deleted, tenant_id
)
SELECT
    '财务人员', 'finance', 22, 1, '', 0, 2,
    'ADR-064：财务域；成本/ROI/绩效结果',
    'sql-release-20261105', NOW(), 'sql-release-20261105', NOW(), b'0', 1
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM system_role x WHERE x.code = 'finance' AND x.tenant_id = 1 AND x.deleted = b'0'
);

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id, user_type)
SELECT r.id, m.id, 'sql-release-20261105', 1, 2
FROM system_role r
INNER JOIN system_menu m ON m.id IN (6107, 6146, 6147)
WHERE r.code = 'finance' AND r.tenant_id = 1 AND r.deleted = b'0'
  AND m.deleted = b'0'
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu rm
      WHERE rm.role_id = r.id AND rm.menu_id = m.id AND rm.deleted = b'0'
  );

-- =============================================================================
-- Section D: M-Live 抖音投产管理菜单（直播 → 四域）与 super_admin role_menu
-- SSOT: football-front/apps/web-ele/src/router/roi-tools.ts · parent system_menu.id=5245（直播管理）
-- 数据源：127.0.0.1 shenyu-system max(menu.id)=6290（2026-11-10）；幂等 INSERT … WHERE NOT EXISTS
-- 鉴权：无菜单 permission 码；页面内由 GET /admin-api/ops/roi/bootstrap → capabilities 控制（勿用 ops:roi:list，该码属 M5 6147）
-- finance 角色无 5245 直播分组，故不绑定本节菜单（M5 见 Section C）
-- =============================================================================

INSERT INTO system_menu (id, name, permission, type, sort, parent_id, path, icon, component, component_name, status, visible, keep_alive, always_show, creator, user_type)
SELECT 6291, '抖音投产管理', '', 1, 12, 5245, '/ops/roi', 'lucide:chart-no-axes-combined', NULL, NULL, 0, b'1', b'0', b'1', 'sql-release-20261105', 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6291);

INSERT INTO system_menu (id, name, permission, type, sort, parent_id, path, icon, component, component_name, status, visible, keep_alive, always_show, creator, user_type)
SELECT 6292, '投产分析', '', 2, 1, 6291, 'insight', '', 'ops/roi/RoiInsight', 'LiveRoiInsight', 0, b'1', b'1', b'1', 'sql-release-20261105', 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6292);

INSERT INTO system_menu (id, name, permission, type, sort, parent_id, path, icon, component, component_name, status, visible, keep_alive, always_show, creator, user_type)
SELECT 6293, '直播作业', '', 2, 2, 6291, 'operations', '', 'ops/roi/index', 'LiveRoiOperations', 0, b'1', b'1', b'1', 'sql-release-20261105', 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6293);

INSERT INTO system_menu (id, name, permission, type, sort, parent_id, path, icon, component, component_name, status, visible, keep_alive, always_show, creator, user_type)
SELECT 6294, '资金与成本', '', 2, 3, 6291, 'finance', '', 'ops/roi/index', 'LiveRoiFinance', 0, b'1', b'1', b'1', 'sql-release-20261105', 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6294);

INSERT INTO system_menu (id, name, permission, type, sort, parent_id, path, icon, component, component_name, status, visible, keep_alive, always_show, creator, user_type)
SELECT 6295, '治理与权限', '', 2, 4, 6291, 'governance', '', 'ops/roi/index', 'LiveRoiGovernance', 0, b'1', b'1', b'1', 'sql-release-20261105', 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6295);

INSERT INTO system_role_menu (id, role_id, menu_id, creator, tenant_id, user_type)
SELECT 72204, 1, 6291, 'sql-release-20261105', 1, 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_role_menu WHERE id = 72204);

INSERT INTO system_role_menu (id, role_id, menu_id, creator, tenant_id, user_type)
SELECT 72205, 1, 6292, 'sql-release-20261105', 1, 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_role_menu WHERE id = 72205);

INSERT INTO system_role_menu (id, role_id, menu_id, creator, tenant_id, user_type)
SELECT 72206, 1, 6293, 'sql-release-20261105', 1, 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_role_menu WHERE id = 72206);

INSERT INTO system_role_menu (id, role_id, menu_id, creator, tenant_id, user_type)
SELECT 72207, 1, 6294, 'sql-release-20261105', 1, 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_role_menu WHERE id = 72207);

INSERT INTO system_role_menu (id, role_id, menu_id, creator, tenant_id, user_type)
SELECT 72208, 1, 6295, 'sql-release-20261105', 1, 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_role_menu WHERE id = 72208);
