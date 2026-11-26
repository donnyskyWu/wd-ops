-- =============================================================================
-- Manual release SQL · database: shenyu-system
-- Branch: feat/ops-operating-closure · Submodule migrations: V207–V249
-- Generated: 2026-11-26 by scripts/integration-config/release/_build_release_sql_20251126.py
-- Source SSOT: football-module-ops-server/src/main/resources/db/migration/
-- DO NOT run on wrong database. Review idempotency before production.
-- =============================================================================
SET NAMES utf8mb4;

USE `shenyu-system`;


-- ============================================================================
-- V207 — ops account stage and group positions
-- ============================================================================

-- 片 1：账号阶段、账号涨粉；IP 组岗位字典（开播运营、跟播、维护人）
-- 阶段不替代封禁。涨粉实绩 / 涨粉目标允许空白，不写 0。

INSERT INTO system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '账号阶段', 'dict_account_operate_stage', 0, '养号、正常运营、停用、废弃；不替代封禁', 'flyway-v207', NOW(), 'flyway-v207', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_type st
    WHERE st.type = 'dict_account_operate_stage' AND st.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '养号', 'NURTURE', 'dict_account_operate_stage', 0, '', '', '只作标记，不拦截开卖', 'flyway-v207', NOW(), 'flyway-v207', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_account_operate_stage' AND sd.value = 'NURTURE' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '正常运营', 'NORMAL_OPS', 'dict_account_operate_stage', 0, '', '', NULL, 'flyway-v207', NOW(), 'flyway-v207', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_account_operate_stage' AND sd.value = 'NORMAL_OPS' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '停用', 'STOPPED', 'dict_account_operate_stage', 0, '', '', '不能进入开卖', 'flyway-v207', NOW(), 'flyway-v207', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_account_operate_stage' AND sd.value = 'STOPPED' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 4, '废弃', 'RETIRED', 'dict_account_operate_stage', 0, '', '', '不能进入开卖', 'flyway-v207', NOW(), 'flyway-v207', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_account_operate_stage' AND sd.value = 'RETIRED' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 7, '开播运营', 'BROADCAST_OPERATOR', 'dict_position', 0, '', '', 'IP 组岗位', 'flyway-v207', NOW(), 'flyway-v207', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_position' AND sd.value = 'BROADCAST_OPERATOR' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 8, '跟播', 'FOLLOW_BROADCAST', 'dict_position', 0, '', '', 'IP 组岗位', 'flyway-v207', NOW(), 'flyway-v207', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_position' AND sd.value = 'FOLLOW_BROADCAST' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 9, '维护人', 'KEEPER', 'dict_position', 0, '', '', 'IP 组岗位', 'flyway-v207', NOW(), 'flyway-v207', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_position' AND sd.value = 'KEEPER' AND sd.deleted = b'0'
);


-- ============================================================================
-- V210 — ops group goal
-- ============================================================================

-- 片 4：组目标。年、季、月、周订单金额分开保存。基准业绩、目标业绩另表，不按系数生成。
-- 执行金额不落库，页面只读已有订单归因。本表没有退款列。

INSERT INTO system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '组目标周期', 'dict_group_goal_period', 0, '年、季、月、周', 'flyway-v210', NOW(), 'flyway-v210', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_type st
    WHERE st.type = 'dict_group_goal_period' AND st.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '年', 'YEAR', 'dict_group_goal_period', 0, '', '', NULL, 'flyway-v210', NOW(), 'flyway-v210', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_group_goal_period' AND sd.value = 'YEAR' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '季', 'QUARTER', 'dict_group_goal_period', 0, '', '', NULL, 'flyway-v210', NOW(), 'flyway-v210', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_group_goal_period' AND sd.value = 'QUARTER' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '月', 'MONTH', 'dict_group_goal_period', 0, '', '', NULL, 'flyway-v210', NOW(), 'flyway-v210', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_group_goal_period' AND sd.value = 'MONTH' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 4, '周', 'WEEK', 'dict_group_goal_period', 0, '', '', NULL, 'flyway-v210', NOW(), 'flyway-v210', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_group_goal_period' AND sd.value = 'WEEK' AND sd.deleted = b'0'
);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6401, '组目标', 'ops:group-goal:list', 2, 10, 6100, 'group-goal', 'ep:aim',
    'ops/group-goal/index', 'GroupGoal', 0, b'1', b'1', b'1', 'flyway-v210'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6401)
  AND NOT EXISTS (
      SELECT 1 FROM system_menu m
      WHERE m.permission = 'ops:group-goal:list' AND m.deleted = b'0'
  );

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6402, '保存组目标', 'ops:group-goal:save', 3, 1,
    (SELECT id FROM system_menu WHERE permission = 'ops:group-goal:list' AND deleted = b'0' LIMIT 1),
    '', '', '', NULL,
    0, b'1', b'1', b'1', 'flyway-v210'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6402)
  AND NOT EXISTS (
      SELECT 1 FROM system_menu m
      WHERE m.permission = 'ops:group-goal:save' AND m.deleted = b'0'
  );

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id)
SELECT 1, m.id, 'flyway-v210', 1
FROM system_menu m
WHERE m.permission IN ('ops:group-goal:list', 'ops:group-goal:save') AND m.deleted = b'0'
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu rm
      WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.deleted = b'0'
  );


-- ============================================================================
-- V211 — ops exit line and domain
-- ============================================================================

-- 片 5：出口线路、运营域名。不读取、不修改系统管理的域名配置。
-- 线路没有停用状态。命中风险名单后新开卖不可选，库里仍保留。
-- 域名阶段只有备案中、申诉中、使用、备用。自动检测和微信侧结果分列。

INSERT INTO system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '运营域名阶段', 'dict_ops_domain_stage', 0, '备案中、申诉中、使用、备用', 'flyway-v211', NOW(), 'flyway-v211', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_type st
    WHERE st.type = 'dict_ops_domain_stage' AND st.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '备案中', 'FILING', 'dict_ops_domain_stage', 0, '', '', NULL, 'flyway-v211', NOW(), 'flyway-v211', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_ops_domain_stage' AND sd.value = 'FILING' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '申诉中', 'APPEAL', 'dict_ops_domain_stage', 0, '', '', NULL, 'flyway-v211', NOW(), 'flyway-v211', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_ops_domain_stage' AND sd.value = 'APPEAL' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '使用', 'USE', 'dict_ops_domain_stage', 0, '', '', NULL, 'flyway-v211', NOW(), 'flyway-v211', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_ops_domain_stage' AND sd.value = 'USE' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 4, '备用', 'STANDBY', 'dict_ops_domain_stage', 0, '', '', NULL, 'flyway-v211', NOW(), 'flyway-v211', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_ops_domain_stage' AND sd.value = 'STANDBY' AND sd.deleted = b'0'
);

INSERT INTO system_role (
    id, name, code, sort, data_scope, data_scope_dept_ids, status, type, remark,
    creator, create_time, updater, update_time, deleted, tenant_id
)
SELECT
    262, '域名管理员', 'ops_domain_admin', 30, 5, '', 0, 2,
    '运营域名阶段只由这个角色修改。不是 IP 组里的维护人',
    'flyway-v211', NOW(), 'flyway-v211', NOW(), b'0', 1
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM system_role r
    WHERE r.code = 'ops_domain_admin' AND r.tenant_id = 1 AND r.deleted = b'0'
)
AND NOT EXISTS (
    SELECT 1 FROM system_role r WHERE r.id = 262
);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6410, '开播资源', '', 1, 20, 6100, 'broadcast', 'ep:connection',
    NULL, NULL, 0, b'1', b'1', b'1', 'flyway-v211'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6410);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6411, '出口线路', 'ops:exit-line:list', 2, 1, 6410, 'exit-line', 'ep:share',
    'ops/broadcast/exit-line/index', 'ExitLine', 0, b'1', b'1', b'1', 'flyway-v211'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6411);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6412, '运营域名', 'ops:ops-domain:list', 2, 2, 6410, 'ops-domain', 'ep:link',
    'ops/broadcast/ops-domain/index', 'OpsDomain', 0, b'1', b'1', b'1', 'flyway-v211'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6412);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6413, '检测页', 'ops:ops-domain:list', 2, 3, 6410, 'domain-check', '',
    'ops/broadcast/domain-check/index', 'OpsDomainCheck', 0, b'0', b'1', b'1', 'flyway-v211'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6413);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT 6414, '保存出口线路', 'ops:exit-line:save', 3, 1, 6411, '', '', '', NULL,
       0, b'1', b'1', b'1', 'flyway-v211'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6414);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT 6415, '标成命中风险名单', 'ops:exit-line:risk', 3, 2, 6411, '', '', '', NULL,
       0, b'1', b'1', b'1', 'flyway-v211'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6415);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT 6416, '保存运营域名', 'ops:ops-domain:save', 3, 1, 6412, '', '', '', NULL,
       0, b'1', b'1', b'1', 'flyway-v211'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6416);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT 6417, '修改域名阶段', 'ops:ops-domain:stage', 3, 2, 6412, '', '', '', NULL,
       0, b'1', b'1', b'1', 'flyway-v211'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6417);

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id)
SELECT 1, m.id, 'flyway-v211', 1
FROM system_menu m
WHERE m.id IN (6410, 6411, 6412, 6413, 6414, 6415, 6416, 6417) AND m.deleted = b'0'
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu rm
      WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.deleted = b'0'
  );

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id)
SELECT r.id, m.id, 'flyway-v211', 1
FROM system_role r
JOIN system_menu m ON m.id IN (6410, 6412, 6413, 6416, 6417) AND m.deleted = b'0'
WHERE r.code = 'ops_domain_admin' AND r.tenant_id = 1 AND r.deleted = b'0'
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu rm
      WHERE rm.role_id = r.id AND rm.menu_id = m.id AND rm.deleted = b'0'
  );


-- ============================================================================
-- V212 — ops domain detect and exit line group
-- ============================================================================

-- ADR-090：出口线路归属 IP 组；运营域名自动检测间隔；手工维护微信已经拦截。
-- 不读取、不修改系统管理的域名配置。

INSERT INTO system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '运营域名微信手工结果', 'dict_ops_domain_wechat_manual', 0, '只能手工维护。自动检测不得写入', 'flyway-v212', NOW(), 'flyway-v212', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_type st
    WHERE st.type = 'dict_ops_domain_wechat_manual' AND st.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '微信已经拦截', 'WECHAT_BLOCKED', 'dict_ops_domain_wechat_manual', 0, '', '', '手工维护，不能由源站探测写入', 'flyway-v212', NOW(), 'flyway-v212', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_ops_domain_wechat_manual' AND sd.value = 'WECHAT_BLOCKED' AND sd.deleted = b'0'
);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT 6418, '自动检测间隔', 'ops:ops-domain:detect-interval', 3, 3, 6412, '', '', '', NULL,
       0, b'1', b'1', b'1', 'flyway-v212'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6418);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT 6419, '手工维护微信已经拦截', 'ops:ops-domain:wechat-blocked', 3, 4, 6412, '', '', '', NULL,
       0, b'1', b'1', b'1', 'flyway-v212'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6419);

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id)
SELECT 1, m.id, 'flyway-v212', 1
FROM system_menu m
WHERE m.id IN (6418, 6419) AND m.deleted = b'0'
  AND EXISTS (SELECT 1 FROM system_role r WHERE r.id = 1 AND r.deleted = b'0')
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu rm
      WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.deleted = b'0'
  );

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id)
SELECT r.id, m.id, 'flyway-v212', r.tenant_id
FROM system_role r
JOIN system_menu m ON m.id IN (6418, 6419) AND m.deleted = b'0'
WHERE r.code IN ('super_admin', 'ops_domain_admin') AND r.deleted = b'0'
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu rm
      WHERE rm.role_id = r.id AND rm.menu_id = m.id AND rm.tenant_id = r.tenant_id AND rm.deleted = b'0'
  );


-- ============================================================================
-- V213 — ops report grain and view dict
-- ============================================================================

-- 片 6：报表区间、报表画面字典。岗位只补 V207 已写明的开播运营、跟播，不改维护人。

-- 片 6：报表区间、报表画面字典。岗位只补 V207 已写明的开播运营、跟播，不改维护人。

INSERT INTO system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '运营报表区间', 'dict_ops_report_grain', 0, '月、周、日，不同区间不相加', 'flyway-v213', NOW(), 'flyway-v213', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_type st
    WHERE st.type = 'dict_ops_report_grain' AND st.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '日', 'DAY', 'dict_ops_report_grain', 0, '', '', NULL, 'flyway-v213', NOW(), 'flyway-v213', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_ops_report_grain' AND sd.value = 'DAY' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '周', 'WEEK', 'dict_ops_report_grain', 0, '', '', NULL, 'flyway-v213', NOW(), 'flyway-v213', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_ops_report_grain' AND sd.value = 'WEEK' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '月', 'MONTH', 'dict_ops_report_grain', 0, '', '', NULL, 'flyway-v213', NOW(), 'flyway-v213', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_ops_report_grain' AND sd.value = 'MONTH' AND sd.deleted = b'0'
);

INSERT INTO system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '运营报表画面', 'dict_ops_report_view', 0, '数据报表只读画面', 'flyway-v213', NOW(), 'flyway-v213', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_type st
    WHERE st.type = 'dict_ops_report_view' AND st.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '次日计划与可播号池', 'NEXT_DAY', 'dict_ops_report_view', 0, '', '', NULL, 'flyway-v213', NOW(), 'flyway-v213', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_ops_report_view' AND sd.value = 'NEXT_DAY' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '当日逐场与待补齐', 'DAY_GAPS', 'dict_ops_report_view', 0, '', '', NULL, 'flyway-v213', NOW(), 'flyway-v213', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_ops_report_view' AND sd.value = 'DAY_GAPS' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '每日汇总', 'DAILY', 'dict_ops_report_view', 0, '', '', NULL, 'flyway-v213', NOW(), 'flyway-v213', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_ops_report_view' AND sd.value = 'DAILY' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 4, '周进度', 'WEEK_PROGRESS', 'dict_ops_report_view', 0, '', '', NULL, 'flyway-v213', NOW(), 'flyway-v213', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_ops_report_view' AND sd.value = 'WEEK_PROGRESS' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 5, '月进度', 'MONTH_PROGRESS', 'dict_ops_report_view', 0, '', '', NULL, 'flyway-v213', NOW(), 'flyway-v213', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_ops_report_view' AND sd.value = 'MONTH_PROGRESS' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 6, '资源异常', 'RESOURCE', 'dict_ops_report_view', 0, '', '', NULL, 'flyway-v213', NOW(), 'flyway-v213', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_ops_report_view' AND sd.value = 'RESOURCE' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 7, '快手按作者', 'KUAISHOU', 'dict_ops_report_view', 0, '', '', NULL, 'flyway-v213', NOW(), 'flyway-v213', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_ops_report_view' AND sd.value = 'KUAISHOU' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 8, '发单红黑', 'RED_BLACK', 'dict_ops_report_view', 0, '', '', NULL, 'flyway-v213', NOW(), 'flyway-v213', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_ops_report_view' AND sd.value = 'RED_BLACK' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 7, '开播运营', 'BROADCAST_OPERATOR', 'dict_position', 0, '', '', 'IP 组岗位', 'flyway-v207', NOW(), 'flyway-v207', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_position' AND sd.value = 'BROADCAST_OPERATOR' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 8, '跟播', 'FOLLOW_BROADCAST', 'dict_position', 0, '', '', 'IP 组岗位', 'flyway-v207', NOW(), 'flyway-v207', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_position' AND sd.value = 'FOLLOW_BROADCAST' AND sd.deleted = b'0'
);


-- ============================================================================
-- V214 — plan template nullable and report view
-- ============================================================================

-- 周排期或阶段计划可以不选 SOP。template_id 改为可空，不插入假模板。
-- 开播运营、跟播打开本组报表。不把数据报表授给全部角色。

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id)
SELECT r.id, m.id, 'flyway-v214', 1
FROM system_role r
JOIN system_menu m
    ON m.deleted = b'0' AND m.permission = 'ops:report:list'
WHERE r.deleted = b'0'
  AND r.code IN ('ops_operator', 'content_editor')
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu rm
      WHERE rm.role_id = r.id AND rm.menu_id = m.id AND rm.deleted = b'0'
  );

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id)
SELECT r.id, 6103, 'flyway-v214', 1
FROM system_role r
WHERE r.deleted = b'0'
  AND r.code = 'ops_operator'
  AND EXISTS (
      SELECT 1 FROM system_menu m
      WHERE m.id = 6103 AND m.deleted = b'0'
  )
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu rm
      WHERE rm.role_id = r.id AND rm.menu_id = 6103 AND rm.deleted = b'0'
  );


-- ============================================================================
-- V215 — ops company goal
-- ============================================================================

-- 公司目标按租户另存，不写进 IP 组月目标。周目标旧行保留，本脚本不删。

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6420, '目标管理', 'ops:group-goal:list', 2, 9, 6100, 'company-goal', 'ep:aim',
    'ops/company-goal/index', 'CompanyGoal', 0, b'1', b'1', b'1', 'flyway-v215'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6420)
  AND NOT EXISTS (
      SELECT 1 FROM system_menu m
      WHERE m.path = 'company-goal' AND m.component = 'ops/company-goal/index' AND m.deleted = b'0'
  );

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id)
SELECT rm.role_id, 6420, 'flyway-v215', rm.tenant_id
FROM system_role_menu rm
JOIN system_menu src
  ON src.id = rm.menu_id AND src.permission = 'ops:group-goal:list' AND src.deleted = b'0'
WHERE rm.deleted = b'0'
  AND EXISTS (SELECT 1 FROM system_menu m WHERE m.id = 6420 AND m.deleted = b'0')
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu x
      WHERE x.role_id = rm.role_id AND x.menu_id = 6420 AND x.deleted = b'0'
  );


-- ============================================================================
-- V217 — ops goal menu nest
-- ============================================================================

-- 目标管理：二级目录；原「目标管理」页改名「公司目标」，与「组目标」同挂其下。
-- 权限复用 ops:group-goal:*；目录菜单无 permission（同开播资源 6410）。
-- 迁移写 shenyu-system；本地运行库若为 shenyu-sys，手工执行时替换库名。

-- 目标管理：二级目录；原「目标管理」页改名「公司目标」，与「组目标」同挂其下。
-- 权限复用 ops:group-goal:*；目录菜单无 permission（同开播资源 6410）。
-- 迁移写 shenyu-system；本地运行库若为 shenyu-sys，手工执行时替换库名。

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6421, '目标管理', '', 1, 9, 6100, 'goal', 'ep:aim',
    NULL, NULL, 0, b'1', b'1', b'1', 'flyway-v217'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6421)
  AND NOT EXISTS (
      SELECT 1 FROM system_menu m
      WHERE m.parent_id = 6100 AND m.path = 'goal' AND m.type = 1 AND m.deleted = b'0'
  );

UPDATE system_menu child
JOIN (
    SELECT id
    FROM system_menu
    WHERE deleted = b'0'
      AND (
            id = 6421
         OR (parent_id = 6100 AND path = 'goal' AND type = 1)
      )
    ORDER BY CASE WHEN id = 6421 THEN 0 ELSE 1 END
    LIMIT 1
) dir ON 1 = 1
SET child.name = '公司目标',
    child.parent_id = dir.id,
    child.sort = 1,
    child.updater = 'flyway-v217',
    child.update_time = NOW()
WHERE child.deleted = b'0'
  AND (child.id = 6420 OR (child.path = 'company-goal' AND child.component = 'ops/company-goal/index'))
  AND (child.name <> '公司目标' OR child.parent_id <> dir.id OR child.sort <> 1);

UPDATE system_menu child
JOIN (
    SELECT id
    FROM system_menu
    WHERE deleted = b'0'
      AND (
            id = 6421
         OR (parent_id = 6100 AND path = 'goal' AND type = 1)
      )
    ORDER BY CASE WHEN id = 6421 THEN 0 ELSE 1 END
    LIMIT 1
) dir ON 1 = 1
SET child.parent_id = dir.id,
    child.sort = 2,
    child.updater = 'flyway-v217',
    child.update_time = NOW()
WHERE child.deleted = b'0'
  AND (child.id = 6401 OR (child.path = 'group-goal' AND child.component = 'ops/group-goal/index'))
  AND (child.parent_id <> dir.id OR child.sort <> 2);

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id)
SELECT DISTINCT rm.role_id, dir.id, 'flyway-v217', rm.tenant_id
FROM system_role_menu rm
JOIN system_menu src
  ON src.id = rm.menu_id
 AND src.deleted = b'0'
 AND (
       src.id IN (6401, 6420)
    OR src.path IN ('company-goal', 'group-goal')
 )
JOIN (
    SELECT id
    FROM system_menu
    WHERE deleted = b'0'
      AND (
            id = 6421
         OR (parent_id = 6100 AND path = 'goal' AND type = 1)
      )
    ORDER BY CASE WHEN id = 6421 THEN 0 ELSE 1 END
    LIMIT 1
) dir ON 1 = 1
WHERE rm.deleted = b'0'
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu x
      WHERE x.role_id = rm.role_id AND x.menu_id = dir.id AND x.deleted = b'0'
  );


-- ============================================================================
-- V220 — ops work report menu
-- ============================================================================

-- 工作汇报：运营数据二级目录；权限复用 ops:report:list；发送仍走现有 notifyOpsReport。
-- 本地 shenyu-sys 手工执行时将 shenyu-system 替换为 shenyu-sys。

-- 工作汇报：运营数据二级目录；权限复用 ops:report:list；发送仍走现有 notifyOpsReport。
-- 本地 shenyu-sys 手工执行时将 shenyu-system 替换为 shenyu-sys。

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6430, '工作汇报', '', 1, 12, 6100, 'work-report', 'ep:message',
    NULL, NULL, 0, b'1', b'1', b'1', 'flyway-v220'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6430)
  AND NOT EXISTS (
      SELECT 1 FROM system_menu m
      WHERE m.parent_id = 6100 AND m.path = 'work-report' AND m.type = 1 AND m.deleted = b'0'
  );

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT 6431, '本组日报', 'ops:report:list', 2, 1, 6430, 'group-daily', 'ep:document',
       'ops/work-report/GroupDaily', 'WorkReportGroupDaily', 0, b'1', b'1', b'1', 'flyway-v220'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6431);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT 6432, '公司日周月', 'ops:report:list', 2, 2, 6430, 'company', 'ep:trend-charts',
       'ops/work-report/CompanyReports', 'WorkReportCompany', 0, b'1', b'1', b'1', 'flyway-v220'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6432);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT 6433, '计划与缺口', 'ops:report:list', 2, 3, 6430, 'plan-gaps', 'ep:calendar',
       'ops/work-report/PlanAndGaps', 'WorkReportPlanGaps', 0, b'1', b'1', b'1', 'flyway-v220'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6433);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT 6434, '异常摘要', 'ops:report:list', 2, 4, 6430, 'resource-exception', 'ep:warning',
       'ops/work-report/ResourceException', 'WorkReportResourceException', 0, b'1', b'1', b'1', 'flyway-v220'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6434);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT 6435, '汇报附录', 'ops:report:list', 2, 5, 6430, 'appendix', 'ep:notebook',
       'ops/work-report/Appendix', 'WorkReportAppendix', 0, b'1', b'1', b'1', 'flyway-v220'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6435);

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id)
SELECT DISTINCT rm.role_id, m.id, 'flyway-v220', rm.tenant_id
FROM system_role_menu rm
JOIN system_menu src
    ON src.id = rm.menu_id AND src.deleted = b'0' AND src.permission = 'ops:report:list'
JOIN system_menu m ON m.id IN (6430, 6431, 6432, 6433, 6434, 6435) AND m.deleted = b'0'
WHERE rm.deleted = b'0'
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu x
      WHERE x.role_id = rm.role_id AND x.menu_id = m.id AND x.deleted = b'0'
  );

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id)
SELECT 1, m.id, 'flyway-v220', 1
FROM system_menu m
WHERE m.id IN (6430, 6431, 6432, 6433, 6434, 6435) AND m.deleted = b'0'
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu rm
      WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.deleted = b'0'
  );


-- ============================================================================
-- V221 — ops company asset menu consolidation
-- ============================================================================

-- ADR-094 / P0：公司资产管理 — 合并账号管理 + 开播资源（无新表）

-- ADR-094 / P0：公司资产管理 — 合并账号管理 + 开播资源（无新表）

UPDATE system_menu
SET name = '公司资产管理',
    path = 'company-asset',
    icon = 'ep:box',
    updater = 'flyway-v221',
    update_time = NOW()
WHERE id = 6108 AND deleted = b'0';

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6436, '资产总览', 'ops:home:view', 2, 1, 6108, 'overview', 'ep:odometer',
    'ops/company-asset/AssetOverview', 'AssetOverview', 0, b'1', b'1', b'1', 'flyway-v221'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6436);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6437, '外包实名', 'ops:realname:list', 2, 4, 6108, 'outsourced-realname', 'ep:user',
    'ops/company-asset/OutsourcedRealnameManage', 'OutsourcedRealname', 0, b'1', b'1', b'1', 'flyway-v221'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6437);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6438, '设备管理', 'ops:phone:list', 2, 7, 6108, 'device', 'ep:cpu',
    'ops/company-asset/DeviceManage', 'DeviceManage', 0, b'1', b'1', b'1', 'flyway-v221'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6438);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6439, '服务器', 'ops:company:list', 2, 10, 6108, 'server', 'ep:monitor',
    'ops/company-asset/ServerManage', 'ServerManage', 0, b'1', b'1', b'1', 'flyway-v221'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6439);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6440, '网站', 'ops:ops-domain:list', 2, 12, 6108, 'website', 'ep:chrome-filled',
    'ops/company-asset/WebsiteManage', 'WebsiteManage', 0, b'1', b'1', b'1', 'flyway-v221'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6440);

UPDATE system_menu SET sort = 2, parent_id = 6108, updater = 'flyway-v221', update_time = NOW()
WHERE id = 6148 AND deleted = b'0';

UPDATE system_menu SET sort = 3, parent_id = 6108, updater = 'flyway-v221', update_time = NOW()
WHERE id = 6152 AND deleted = b'0';

UPDATE system_menu SET sort = 5, parent_id = 6108, updater = 'flyway-v221', update_time = NOW()
WHERE id = 6151 AND deleted = b'0';

UPDATE system_menu SET sort = 6, parent_id = 6108, updater = 'flyway-v221', update_time = NOW()
WHERE id = 6153 AND deleted = b'0';

UPDATE system_menu SET sort = 8, parent_id = 6108, updater = 'flyway-v221', update_time = NOW()
WHERE id = 6149 AND deleted = b'0';

UPDATE system_menu SET sort = 9, parent_id = 6108, updater = 'flyway-v221', update_time = NOW()
WHERE id = 6150 AND deleted = b'0';

UPDATE system_menu
SET parent_id = 6108,
    name = 'IP 地址',
    path = 'ip-address',
    sort = 11,
    updater = 'flyway-v221',
    update_time = NOW()
WHERE id = 6411 AND deleted = b'0';

UPDATE system_menu
SET parent_id = 6108, sort = 13, updater = 'flyway-v221', update_time = NOW()
WHERE id = 6412 AND deleted = b'0';

UPDATE system_menu
SET parent_id = 6108, sort = 14, updater = 'flyway-v221', update_time = NOW()
WHERE id = 6413 AND deleted = b'0';

UPDATE system_menu
SET visible = b'0', always_show = b'0', updater = 'flyway-v221', update_time = NOW()
WHERE id = 6410 AND deleted = b'0';

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id)
SELECT 1, m.id, 'flyway-v221', 1
FROM system_menu m
WHERE m.id IN (6436, 6437, 6438, 6439, 6440) AND m.deleted = b'0'
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu rm
      WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.deleted = b'0'
  );


-- ============================================================================
-- V222 — ops outsourced realname
-- ============================================================================

-- P1-① 外包实名（ADR-094 / PRD §3.3）
-- 表字段：镜像 oa_realname 最小集 + vendor_name；PRD 未锁定中间人/合同等扩展字段，禁止推断。
-- 状态复用 dict_realname_status；证件类型复用 dict_id_type。

UPDATE system_menu
SET permission = 'ops:outsourced-realname:list',
    updater = 'flyway-v222',
    update_time = NOW()
WHERE id = 6437 AND deleted = b'0';

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6441, '外包实名创建', 'ops:outsourced-realname:create', 3, 1, 6437, '', '', '', '', 0, b'1', b'1', b'1', 'flyway-v222'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6441);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6442, '外包实名更新', 'ops:outsourced-realname:update', 3, 2, 6437, '', '', '', '', 0, b'1', b'1', b'1', 'flyway-v222'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6442);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6443, '外包实名删除', 'ops:outsourced-realname:delete', 3, 3, 6437, '', '', '', '', 0, b'1', b'1', b'1', 'flyway-v222'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6443);

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id)
SELECT 1, m.id, 'flyway-v222', 1
FROM system_menu m
WHERE m.id IN (6441, 6442, 6443) AND m.deleted = b'0'
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu rm
      WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.deleted = b'0'
  );


-- ============================================================================
-- V223 — ops device
-- ============================================================================

-- P1-② 设备管理（ADR-094 / PRD §3.2）；手机 Option A：可选 phone_id，不改 oa_phone
-- 字典 seed 限定库 `shenyu-sys`（本地/联调 overlay）；`system_menu` 段仍 `shenyu-system`（本地手工同 V227 替换）。

INSERT INTO system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '设备类型', 'dict_device_type', 0, '直播机/电脑/办公设备', 'flyway-v223', NOW(), 'flyway-v223', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_type st
    WHERE st.type = 'dict_device_type' AND st.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '直播机', 'LIVE', 'dict_device_type', 0, 'default', '', NULL, 'flyway-v223', NOW(), 'flyway-v223', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_device_type' AND sd.value = 'LIVE' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '电脑', 'PC', 'dict_device_type', 0, 'default', '', NULL, 'flyway-v223', NOW(), 'flyway-v223', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_device_type' AND sd.value = 'PC' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '办公设备', 'OFFICE', 'dict_device_type', 0, 'default', '', NULL, 'flyway-v223', NOW(), 'flyway-v223', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_device_type' AND sd.value = 'OFFICE' AND sd.deleted = b'0'
);

INSERT INTO system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '设备状态', 'dict_device_status', 0, '在库/领用/停用/报废', 'flyway-v223', NOW(), 'flyway-v223', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_type st
    WHERE st.type = 'dict_device_status' AND st.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '在库', 'IN_STOCK', 'dict_device_status', 0, 'default', '', NULL, 'flyway-v223', NOW(), 'flyway-v223', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_device_status' AND sd.value = 'IN_STOCK' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '领用中', 'IN_USE', 'dict_device_status', 0, 'default', '', NULL, 'flyway-v223', NOW(), 'flyway-v223', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_device_status' AND sd.value = 'IN_USE' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '停用', 'DISABLED', 'dict_device_status', 0, 'default', '', NULL, 'flyway-v223', NOW(), 'flyway-v223', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_device_status' AND sd.value = 'DISABLED' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 4, '报废', 'SCRAPPED', 'dict_device_status', 0, 'default', '', NULL, 'flyway-v223', NOW(), 'flyway-v223', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_device_status' AND sd.value = 'SCRAPPED' AND sd.deleted = b'0'
);

UPDATE system_menu
SET permission = 'ops:device:list',
    updater = 'flyway-v223',
    update_time = NOW()
WHERE id = 6438 AND deleted = b'0';

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6444, '设备创建', 'ops:device:create', 3, 1, 6438, '', '', '', '', 0, b'1', b'1', b'1', 'flyway-v223'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6444);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6445, '设备更新', 'ops:device:update', 3, 2, 6438, '', '', '', '', 0, b'1', b'1', b'1', 'flyway-v223'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6445);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6446, '设备删除', 'ops:device:delete', 3, 3, 6438, '', '', '', '', 0, b'1', b'1', b'1', 'flyway-v223'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6446);

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id)
SELECT 1, m.id, 'flyway-v223', 1
FROM system_menu m
WHERE m.id IN (6444, 6445, 6446) AND m.deleted = b'0'
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu rm
      WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.deleted = b'0'
  );


-- ============================================================================
-- V224 — ops server
-- ============================================================================

-- P1-④ 服务器管理（ADR-094 / PRD §4.2）
-- 字典 seed 限定库 `shenyu-sys`（本地/联调 overlay）；`system_menu` 段仍 `shenyu-system`（本地手工同 V227 替换）。

INSERT INTO system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '服务器状态', 'dict_server_status', 0, '使用中/空闲/维护/下线', 'flyway-v224', NOW(), 'flyway-v224', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_type st
    WHERE st.type = 'dict_server_status' AND st.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '使用中', 'IN_USE', 'dict_server_status', 0, 'default', '', NULL, 'flyway-v224', NOW(), 'flyway-v224', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_server_status' AND sd.value = 'IN_USE' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '空闲', 'IDLE', 'dict_server_status', 0, 'default', '', NULL, 'flyway-v224', NOW(), 'flyway-v224', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_server_status' AND sd.value = 'IDLE' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '维护中', 'MAINTENANCE', 'dict_server_status', 0, 'default', '', NULL, 'flyway-v224', NOW(), 'flyway-v224', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_server_status' AND sd.value = 'MAINTENANCE' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 4, '已下线', 'DECOM', 'dict_server_status', 0, 'default', '', NULL, 'flyway-v224', NOW(), 'flyway-v224', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_server_status' AND sd.value = 'DECOM' AND sd.deleted = b'0'
);

UPDATE system_menu
SET permission = 'ops:server:list',
    updater = 'flyway-v224',
    update_time = NOW()
WHERE id = 6439 AND deleted = b'0';

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6447, '服务器创建', 'ops:server:create', 3, 1, 6439, '', '', '', '', 0, b'1', b'1', b'1', 'flyway-v224'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6447);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6448, '服务器更新', 'ops:server:update', 3, 2, 6439, '', '', '', '', 0, b'1', b'1', b'1', 'flyway-v224'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6448);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6449, '服务器删除', 'ops:server:delete', 3, 3, 6439, '', '', '', '', 0, b'1', b'1', b'1', 'flyway-v224'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6449);

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id)
SELECT 1, m.id, 'flyway-v224', 1
FROM system_menu m
WHERE m.id IN (6447, 6448, 6449) AND m.deleted = b'0'
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu rm
      WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.deleted = b'0'
  );


-- ============================================================================
-- V225 — ops website
-- ============================================================================

-- P1-⑤ 网站管理（ADR-094 / PRD §3.5）
-- 字典 seed 限定库 `shenyu-sys`（本地/联调 overlay）；`system_menu` 段仍 `shenyu-system`（本地手工同 V227 替换）。

INSERT INTO system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '网站状态', 'dict_website_status', 0, '使用中/空闲/维护/下线', 'flyway-v225', NOW(), 'flyway-v225', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_type st
    WHERE st.type = 'dict_website_status' AND st.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '使用中', 'IN_USE', 'dict_website_status', 0, 'default', '', NULL, 'flyway-v225', NOW(), 'flyway-v225', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_website_status' AND sd.value = 'IN_USE' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '空闲', 'IDLE', 'dict_website_status', 0, 'default', '', NULL, 'flyway-v225', NOW(), 'flyway-v225', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_website_status' AND sd.value = 'IDLE' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '维护中', 'MAINTENANCE', 'dict_website_status', 0, 'default', '', NULL, 'flyway-v225', NOW(), 'flyway-v225', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_website_status' AND sd.value = 'MAINTENANCE' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 4, '已下线', 'DECOM', 'dict_website_status', 0, 'default', '', NULL, 'flyway-v225', NOW(), 'flyway-v225', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_website_status' AND sd.value = 'DECOM' AND sd.deleted = b'0'
);

INSERT INTO system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '网站环境', 'dict_website_env', 0, '生产/测试', 'flyway-v225', NOW(), 'flyway-v225', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_type st
    WHERE st.type = 'dict_website_env' AND st.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '生产', 'PROD', 'dict_website_env', 0, 'default', '', NULL, 'flyway-v225', NOW(), 'flyway-v225', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_website_env' AND sd.value = 'PROD' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '测试', 'TEST', 'dict_website_env', 0, 'default', '', NULL, 'flyway-v225', NOW(), 'flyway-v225', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_website_env' AND sd.value = 'TEST' AND sd.deleted = b'0'
);

UPDATE system_menu
SET permission = 'ops:website:list',
    updater = 'flyway-v225',
    update_time = NOW()
WHERE id = 6440 AND deleted = b'0';

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6450, '网站创建', 'ops:website:create', 3, 1, 6440, '', '', '', '', 0, b'1', b'1', b'1', 'flyway-v225'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6450);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6451, '网站更新', 'ops:website:update', 3, 2, 6440, '', '', '', '', 0, b'1', b'1', b'1', 'flyway-v225'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6451);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6452, '网站删除', 'ops:website:delete', 3, 3, 6440, '', '', '', '', 0, b'1', b'1', b'1', 'flyway-v225'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6452);

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id)
SELECT 1, m.id, 'flyway-v225', 1
FROM system_menu m
WHERE m.id IN (6450, 6451, 6452) AND m.deleted = b'0'
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu rm
      WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.deleted = b'0'
  );


-- ============================================================================
-- POST-V225 — patch-company-asset-dicts-v223-v225-shenyu-sys.sql
-- POST-V225 — dict backfill (idempotent; Flyway V223–V225 also seeds)
-- ============================================================================
-- P1 公司资产：V223–V225 字典补齐（idempotent）
-- 目标库：shenyu-system（本地/联调 overlay 与 football-integration-overlay.yml 一致）
-- 背景：Flyway V223–V225 字典段已对齐 shenyu-system；已手工落迁移且当时未进字典的环境用本脚本补。
-- 业务表仍在 shenyu-ops；字典仅在 Football system 库（shenyu-system，非 ops 库）。
-- 用法：mysql -h 127.0.0.1 -u root -proot < patch-company-asset-dicts-v223-v225-shenyu-sys.sql


-- dict_device_type
INSERT INTO `shenyu-system`.system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '设备类型', 'dict_device_type', 0, '直播机/电脑/办公设备', 'patch-v223-dict', NOW(), 'patch-v223-dict', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_type st
    WHERE st.type = 'dict_device_type' AND st.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '直播机', 'LIVE', 'dict_device_type', 0, 'default', '', NULL, 'patch-v223-dict', NOW(), 'patch-v223-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_device_type' AND sd.value = 'LIVE' AND sd.deleted = b'0'
);
INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '电脑', 'PC', 'dict_device_type', 0, 'default', '', NULL, 'patch-v223-dict', NOW(), 'patch-v223-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_device_type' AND sd.value = 'PC' AND sd.deleted = b'0'
);
INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '办公设备', 'OFFICE', 'dict_device_type', 0, 'default', '', NULL, 'patch-v223-dict', NOW(), 'patch-v223-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_device_type' AND sd.value = 'OFFICE' AND sd.deleted = b'0'
);

-- dict_device_status
INSERT INTO `shenyu-system`.system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '设备状态', 'dict_device_status', 0, '在库/领用/停用/报废', 'patch-v223-dict', NOW(), 'patch-v223-dict', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_type st
    WHERE st.type = 'dict_device_status' AND st.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '在库', 'IN_STOCK', 'dict_device_status', 0, 'default', '', NULL, 'patch-v223-dict', NOW(), 'patch-v223-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_device_status' AND sd.value = 'IN_STOCK' AND sd.deleted = b'0'
);
INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '领用中', 'IN_USE', 'dict_device_status', 0, 'default', '', NULL, 'patch-v223-dict', NOW(), 'patch-v223-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_device_status' AND sd.value = 'IN_USE' AND sd.deleted = b'0'
);
INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '停用', 'DISABLED', 'dict_device_status', 0, 'default', '', NULL, 'patch-v223-dict', NOW(), 'patch-v223-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_device_status' AND sd.value = 'DISABLED' AND sd.deleted = b'0'
);
INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 4, '报废', 'SCRAPPED', 'dict_device_status', 0, 'default', '', NULL, 'patch-v223-dict', NOW(), 'patch-v223-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_device_status' AND sd.value = 'SCRAPPED' AND sd.deleted = b'0'
);

-- dict_server_status
INSERT INTO `shenyu-system`.system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '服务器状态', 'dict_server_status', 0, '使用中/空闲/维护/下线', 'patch-v224-dict', NOW(), 'patch-v224-dict', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_type st
    WHERE st.type = 'dict_server_status' AND st.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '使用中', 'IN_USE', 'dict_server_status', 0, 'default', '', NULL, 'patch-v224-dict', NOW(), 'patch-v224-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_server_status' AND sd.value = 'IN_USE' AND sd.deleted = b'0'
);
INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '空闲', 'IDLE', 'dict_server_status', 0, 'default', '', NULL, 'patch-v224-dict', NOW(), 'patch-v224-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_server_status' AND sd.value = 'IDLE' AND sd.deleted = b'0'
);
INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '维护中', 'MAINTENANCE', 'dict_server_status', 0, 'default', '', NULL, 'patch-v224-dict', NOW(), 'patch-v224-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_server_status' AND sd.value = 'MAINTENANCE' AND sd.deleted = b'0'
);
INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 4, '已下线', 'DECOM', 'dict_server_status', 0, 'default', '', NULL, 'patch-v224-dict', NOW(), 'patch-v224-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_server_status' AND sd.value = 'DECOM' AND sd.deleted = b'0'
);

-- dict_website_status
INSERT INTO `shenyu-system`.system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '网站状态', 'dict_website_status', 0, '使用中/空闲/维护/下线', 'patch-v225-dict', NOW(), 'patch-v225-dict', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_type st
    WHERE st.type = 'dict_website_status' AND st.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '使用中', 'IN_USE', 'dict_website_status', 0, 'default', '', NULL, 'patch-v225-dict', NOW(), 'patch-v225-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_website_status' AND sd.value = 'IN_USE' AND sd.deleted = b'0'
);
INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '空闲', 'IDLE', 'dict_website_status', 0, 'default', '', NULL, 'patch-v225-dict', NOW(), 'patch-v225-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_website_status' AND sd.value = 'IDLE' AND sd.deleted = b'0'
);
INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '维护中', 'MAINTENANCE', 'dict_website_status', 0, 'default', '', NULL, 'patch-v225-dict', NOW(), 'patch-v225-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_website_status' AND sd.value = 'MAINTENANCE' AND sd.deleted = b'0'
);
INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 4, '已下线', 'DECOM', 'dict_website_status', 0, 'default', '', NULL, 'patch-v225-dict', NOW(), 'patch-v225-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_website_status' AND sd.value = 'DECOM' AND sd.deleted = b'0'
);

-- dict_website_env
INSERT INTO `shenyu-system`.system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '网站环境', 'dict_website_env', 0, '生产/测试', 'patch-v225-dict', NOW(), 'patch-v225-dict', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_type st
    WHERE st.type = 'dict_website_env' AND st.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '生产', 'PROD', 'dict_website_env', 0, 'default', '', NULL, 'patch-v225-dict', NOW(), 'patch-v225-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_website_env' AND sd.value = 'PROD' AND sd.deleted = b'0'
);
INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '测试', 'TEST', 'dict_website_env', 0, 'default', '', NULL, 'patch-v225-dict', NOW(), 'patch-v225-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_website_env' AND sd.value = 'TEST' AND sd.deleted = b'0'
);


-- ============================================================================
-- V227 — ops company asset menu groups
-- ============================================================================

-- ADR-094 选项 A（2026-11-23）：公司资产管理下四分组目录；叶子 path/组件不变。
-- 本地 shenyu-sys 手工执行时将 `shenyu-system` 替换为 `shenyu-sys`。

-- ADR-094 选项 A（2026-11-23）：公司资产管理下四分组目录；叶子 path/组件不变。
-- 本地 shenyu-sys 手工执行时将 `shenyu-system` 替换为 `shenyu-sys`。

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT 6460, '1 主体与人员', '', 1, 2, 6108, 'subject', 'ep:folder',
       NULL, NULL, 0, b'1', b'1', b'1', 'flyway-v227'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6460);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT 6461, '2 终端与通信号', '', 1, 3, 6108, 'terminal', 'ep:folder',
       NULL, NULL, 0, b'1', b'1', b'1', 'flyway-v227'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6461);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT 6462, '3 账号', '', 1, 4, 6108, 'account', 'ep:folder',
       NULL, NULL, 0, b'1', b'1', b'1', 'flyway-v227'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6462);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT 6463, '4 网资与上线', '', 1, 5, 6108, 'network', 'ep:folder',
       NULL, NULL, 0, b'1', b'1', b'1', 'flyway-v227'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6463);

UPDATE system_menu
SET parent_id = 6460, sort = 1, updater = 'flyway-v227', update_time = NOW()
WHERE id = 6148 AND deleted = b'0';

UPDATE system_menu
SET parent_id = 6460, sort = 2, updater = 'flyway-v227', update_time = NOW()
WHERE id = 6152 AND deleted = b'0';

UPDATE system_menu
SET parent_id = 6460, sort = 3, updater = 'flyway-v227', update_time = NOW()
WHERE id = 6437 AND deleted = b'0';

UPDATE system_menu
SET parent_id = 6461, sort = 1, updater = 'flyway-v227', update_time = NOW()
WHERE id = 6151 AND deleted = b'0';

UPDATE system_menu
SET parent_id = 6461, sort = 2, updater = 'flyway-v227', update_time = NOW()
WHERE id = 6153 AND deleted = b'0';

UPDATE system_menu
SET parent_id = 6461, sort = 3, updater = 'flyway-v227', update_time = NOW()
WHERE id = 6438 AND deleted = b'0';

UPDATE system_menu
SET parent_id = 6462, sort = 1, updater = 'flyway-v227', update_time = NOW()
WHERE id = 6149 AND deleted = b'0';

UPDATE system_menu
SET parent_id = 6462, sort = 2, updater = 'flyway-v227', update_time = NOW()
WHERE id = 6150 AND deleted = b'0';

UPDATE system_menu
SET parent_id = 6463, sort = 1, updater = 'flyway-v227', update_time = NOW()
WHERE id = 6439 AND deleted = b'0';

UPDATE system_menu
SET parent_id = 6463, sort = 2, updater = 'flyway-v227', update_time = NOW()
WHERE id = 6411 AND deleted = b'0';

UPDATE system_menu
SET parent_id = 6463, sort = 3, updater = 'flyway-v227', update_time = NOW()
WHERE id = 6440 AND deleted = b'0';

UPDATE system_menu
SET parent_id = 6463, sort = 4, updater = 'flyway-v227', update_time = NOW()
WHERE id = 6412 AND deleted = b'0';

UPDATE system_menu
SET parent_id = 6463, sort = 5, updater = 'flyway-v227', update_time = NOW()
WHERE id = 6413 AND deleted = b'0';

-- 资产总览仍直挂 6108
UPDATE system_menu
SET parent_id = 6108, sort = 1, updater = 'flyway-v227', update_time = NOW()
WHERE id = 6436 AND deleted = b'0';

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id)
SELECT DISTINCT rm.role_id, g.id, 'flyway-v227', rm.tenant_id
FROM system_role_menu rm
JOIN system_menu g ON g.id IN (6460, 6461, 6462, 6463) AND g.deleted = b'0'
WHERE rm.menu_id = 6108
  AND rm.deleted = b'0'
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu x
      WHERE x.role_id = rm.role_id AND x.menu_id = g.id AND x.deleted = b'0'
  );

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id)
SELECT 1, m.id, 'flyway-v227', 1
FROM system_menu m
WHERE m.id IN (6460, 6461, 6462, 6463) AND m.deleted = b'0'
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu rm
      WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.deleted = b'0'
  );


-- ============================================================================
-- POST-V227 — patch-company-asset-menu-rbac.sql
-- POST-V227 — role_menu / user_type backfill (not fully in Flyway)
-- ============================================================================
-- ADR-094 公司资产管理：菜单元数据对齐 + 角色菜单补缺（manual-local / idempotent）
-- 目标库：shenyu-system · tenant_id=1 · user_type=2（Ops 菜单）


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


-- ============================================================================
-- V229 — ops personal wechat ledger fields
-- ============================================================================

-- FR-M4-006 个微台账：好友数（手动）+ 账号情况（对齐 Excel「账号情况」列）；字典 seed 限定 shenyu-sys

INSERT INTO system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '个微账号情况', 'dict_account_risk_status', 0, '对齐盘点 Excel 账号情况列', 'flyway-v229', NOW(), 'flyway-v229', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_type st
    WHERE st.type = 'dict_account_risk_status' AND st.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '正常', 'NORMAL', 'dict_account_risk_status', 0, 'success', '', NULL, 'flyway-v229', NOW(), 'flyway-v229', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_account_risk_status' AND sd.value = 'NORMAL' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '减少推荐', 'LIMITED_RECOMMEND', 'dict_account_risk_status', 0, 'warning', '', NULL, 'flyway-v229', NOW(), 'flyway-v229', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_account_risk_status' AND sd.value = 'LIMITED_RECOMMEND' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '禁止发私信', 'NO_PRIVATE_MSG', 'dict_account_risk_status', 0, 'warning', '', NULL, 'flyway-v229', NOW(), 'flyway-v229', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_account_risk_status' AND sd.value = 'NO_PRIVATE_MSG' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 4, '封禁', 'BANNED', 'dict_account_risk_status', 0, 'danger', '', NULL, 'flyway-v229', NOW(), 'flyway-v229', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_account_risk_status' AND sd.value = 'BANNED' AND sd.deleted = b'0'
);


-- ============================================================================
-- V232 — ops exit line ip literal and asset fk
-- ============================================================================

-- ADR-099：IP 地址页增加字面量 ip_address + dict_ip_version；服务器/网站可关联 exit_line_id
-- 运营域名 exit_line_id 已存在（V226）

INSERT INTO system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT 'IP 地址类型', 'dict_ip_version', 0, 'IPv4/IPv6', 'flyway-v232', NOW(), 'flyway-v232', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_type st
    WHERE st.type = 'dict_ip_version' AND st.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, 'IPv4', 'IPV4', 'dict_ip_version', 0, 'default', '', NULL, 'flyway-v232', NOW(), 'flyway-v232', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_ip_version' AND sd.value = 'IPV4' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, 'IPv6', 'IPV6', 'dict_ip_version', 0, 'default', '', NULL, 'flyway-v232', NOW(), 'flyway-v232', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_ip_version' AND sd.value = 'IPV6' AND sd.deleted = b'0'
);


-- ============================================================================
-- V233 — ops slot device
-- ============================================================================

-- ADR-100 P0-S2：设备槽位台账 oa_slot_device + oa_phone_platform_slot；字典 seed 限定 `shenyu-sys`
-- 菜单与权限见 V234

-- dict_platform_slot_type
INSERT INTO system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '平台槽位类型', 'dict_platform_slot_type', 0, 'ADR-100 固定7平台', 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_type st WHERE st.type = 'dict_platform_slot_type' AND st.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '企微', 'WEWORK', 'dict_platform_slot_type', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_platform_slot_type' AND sd.value = 'WEWORK' AND sd.deleted = b'0');

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '个微', 'PERSONAL_WECHAT', 'dict_platform_slot_type', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_platform_slot_type' AND sd.value = 'PERSONAL_WECHAT' AND sd.deleted = b'0');

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '抖音', 'DOUYIN', 'dict_platform_slot_type', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_platform_slot_type' AND sd.value = 'DOUYIN' AND sd.deleted = b'0');

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 4, '快手', 'KUAISHOU', 'dict_platform_slot_type', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_platform_slot_type' AND sd.value = 'KUAISHOU' AND sd.deleted = b'0');

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 5, '公众号', 'OFFICIAL_ACCOUNT', 'dict_platform_slot_type', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_platform_slot_type' AND sd.value = 'OFFICIAL_ACCOUNT' AND sd.deleted = b'0');

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 6, '服务号', 'SERVICE_ACCOUNT', 'dict_platform_slot_type', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_platform_slot_type' AND sd.value = 'SERVICE_ACCOUNT' AND sd.deleted = b'0');

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 7, '视频号', 'CHANNEL', 'dict_platform_slot_type', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_platform_slot_type' AND sd.value = 'CHANNEL' AND sd.deleted = b'0');

-- dict_slot_device_status
INSERT INTO system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '槽位整机状态', 'dict_slot_device_status', 0, 'ADR-100', 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_type st WHERE st.type = 'dict_slot_device_status' AND st.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '待核实', 'PENDING_VERIFY', 'dict_slot_device_status', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_slot_device_status' AND sd.value = 'PENDING_VERIFY' AND sd.deleted = b'0');

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '空闲', 'IDLE', 'dict_slot_device_status', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_slot_device_status' AND sd.value = 'IDLE' AND sd.deleted = b'0');

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '在用', 'IN_USE', 'dict_slot_device_status', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_slot_device_status' AND sd.value = 'IN_USE' AND sd.deleted = b'0');

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 4, '维修', 'REPAIR', 'dict_slot_device_status', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_slot_device_status' AND sd.value = 'REPAIR' AND sd.deleted = b'0');

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 5, '报废', 'SCRAPPED', 'dict_slot_device_status', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_slot_device_status' AND sd.value = 'SCRAPPED' AND sd.deleted = b'0');

-- dict_platform_slot_status
INSERT INTO system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '平台槽位状态', 'dict_platform_slot_status', 0, 'ADR-100', 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_type st WHERE st.type = 'dict_platform_slot_status' AND st.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '未开通', 'NOT_OPENED', 'dict_platform_slot_status', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_platform_slot_status' AND sd.value = 'NOT_OPENED' AND sd.deleted = b'0');

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '空闲', 'IDLE', 'dict_platform_slot_status', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_platform_slot_status' AND sd.value = 'IDLE' AND sd.deleted = b'0');

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '使用中', 'IN_USE', 'dict_platform_slot_status', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_platform_slot_status' AND sd.value = 'IN_USE' AND sd.deleted = b'0');

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 4, '限流', 'THROTTLED', 'dict_platform_slot_status', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_platform_slot_status' AND sd.value = 'THROTTLED' AND sd.deleted = b'0');

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 5, '冷却', 'COOLDOWN', 'dict_platform_slot_status', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_platform_slot_status' AND sd.value = 'COOLDOWN' AND sd.deleted = b'0');

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 6, '已封', 'BANNED', 'dict_platform_slot_status', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_platform_slot_status' AND sd.value = 'BANNED' AND sd.deleted = b'0');

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 7, '已弃用', 'DEPRECATED', 'dict_platform_slot_status', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_platform_slot_status' AND sd.value = 'DEPRECATED' AND sd.deleted = b'0');

-- dict_slot_primary_platform
INSERT INTO system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '槽位主用平台', 'dict_slot_primary_platform', 0, 'ADR-100', 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_type st WHERE st.type = 'dict_slot_primary_platform' AND st.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '待定', 'TBD', 'dict_slot_primary_platform', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_slot_primary_platform' AND sd.value = 'TBD' AND sd.deleted = b'0');

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '企微主用', 'WEWORK_PRIMARY', 'dict_slot_primary_platform', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_slot_primary_platform' AND sd.value = 'WEWORK_PRIMARY' AND sd.deleted = b'0');

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '抖音主用', 'DOUYIN_PRIMARY', 'dict_slot_primary_platform', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_slot_primary_platform' AND sd.value = 'DOUYIN_PRIMARY' AND sd.deleted = b'0');

-- dict_slot_online_status
INSERT INTO system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '槽位整机在线', 'dict_slot_online_status', 0, 'ADR-100', 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_type st WHERE st.type = 'dict_slot_online_status' AND st.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '未知', 'UNKNOWN', 'dict_slot_online_status', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_slot_online_status' AND sd.value = 'UNKNOWN' AND sd.deleted = b'0');

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '在线', 'ONLINE', 'dict_slot_online_status', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_slot_online_status' AND sd.value = 'ONLINE' AND sd.deleted = b'0');

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '离线', 'OFFLINE', 'dict_slot_online_status', 0, 'default', '', NULL, 'flyway-v233', NOW(), 'flyway-v233', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM system_dict_data sd WHERE sd.dict_type = 'dict_slot_online_status' AND sd.value = 'OFFLINE' AND sd.deleted = b'0');


-- ============================================================================
-- V234 — ops slot device menu
-- ============================================================================

-- ADR-100：设备槽位台账菜单（6461 终端与通信号 · sort 4）+ 调机看板 + 权限按钮

-- ADR-100：设备槽位台账菜单（6461 终端与通信号 · sort 4）+ 调机看板 + 权限按钮

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6464, '设备槽位台账', 'ops:slot-device:list', 2, 4, 6461, 'slot-device', 'ep:cellphone',
    'ops/company-asset/SlotDeviceManage', 'SlotDeviceManage', 0, b'1', b'1', b'1', 'flyway-v234'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6464);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6470, '调机看板', 'ops:slot-device:view-dashboard', 2, 5, 6461, 'slot-device/dashboard', 'ep:data-analysis',
    'ops/company-asset/SlotDashboard', 'SlotDashboard', 0, b'1', b'1', b'1', 'flyway-v234'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6470);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6465, '槽位台账创建', 'ops:slot-device:create', 3, 1, 6464, '', '', '', '', 0, b'1', b'1', b'1', 'flyway-v234'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6465);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6466, '槽位台账更新', 'ops:slot-device:update', 3, 2, 6464, '', '', '', '', 0, b'1', b'1', b'1', 'flyway-v234'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6466);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6467, '槽位台账删除', 'ops:slot-device:delete', 3, 3, 6464, '', '', '', '', 0, b'1', b'1', b'1', 'flyway-v234'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6467);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6468, '槽位台账详情', 'ops:slot-device:get', 3, 4, 6464, '', '', '', '', 0, b'1', b'1', b'1', 'flyway-v234'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6468);

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id)
SELECT 1, m.id, 'flyway-v234', 1
FROM system_menu m
WHERE m.id IN (6464, 6465, 6466, 6467, 6468, 6470) AND m.deleted = b'0'
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu rm
      WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.deleted = b'0'
  );


-- ============================================================================
-- V235 — ops dict cloud vendor
-- ============================================================================

-- 服务器云厂商字典（PRD 公司资产 P1-④）
-- 字典 seed 限定库 `shenyu-sys`（本地/联调 overlay；与 V224/V232 一致）

INSERT INTO system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '云厂商', 'dict_cloud_vendor', 0, '服务器/云主机供应商', 'flyway-v235', NOW(), 'flyway-v235', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_type st
    WHERE st.type = 'dict_cloud_vendor' AND st.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '阿里云', 'ALIYUN', 'dict_cloud_vendor', 0, 'default', '', NULL, 'flyway-v235', NOW(), 'flyway-v235', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_cloud_vendor' AND sd.value = 'ALIYUN' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '腾讯云', 'TENCENT', 'dict_cloud_vendor', 0, 'default', '', NULL, 'flyway-v235', NOW(), 'flyway-v235', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_cloud_vendor' AND sd.value = 'TENCENT' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '华为云', 'HUAWEI', 'dict_cloud_vendor', 0, 'default', '', NULL, 'flyway-v235', NOW(), 'flyway-v235', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_cloud_vendor' AND sd.value = 'HUAWEI' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 4, 'AWS', 'AWS', 'dict_cloud_vendor', 0, 'default', '', NULL, 'flyway-v235', NOW(), 'flyway-v235', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_cloud_vendor' AND sd.value = 'AWS' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 5, '微软 Azure', 'AZURE', 'dict_cloud_vendor', 0, 'default', '', NULL, 'flyway-v235', NOW(), 'flyway-v235', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_cloud_vendor' AND sd.value = 'AZURE' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 6, '百度云', 'BAIDU', 'dict_cloud_vendor', 0, 'default', '', NULL, 'flyway-v235', NOW(), 'flyway-v235', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_cloud_vendor' AND sd.value = 'BAIDU' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 99, '其他', 'OTHER', 'dict_cloud_vendor', 0, 'default', '', NULL, 'flyway-v235', NOW(), 'flyway-v235', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_cloud_vendor' AND sd.value = 'OTHER' AND sd.deleted = b'0'
);


-- ============================================================================
-- V237 — oa phone recharge log
-- ============================================================================

-- ADR-105：手机号话费充值/扣费流水；余额 = 租户+手机维度 SUM(充值-扣费)

INSERT INTO system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '手机话费流水类型', 'dict_phone_recharge_type', 0, 'ADR-105 充值/扣费', 'flyway-v237', NOW(), 'flyway-v237', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_type st
    WHERE st.type = 'dict_phone_recharge_type' AND st.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '充值', 'RECHARGE', 'dict_phone_recharge_type', 0, 'success', '', NULL, 'flyway-v237', NOW(), 'flyway-v237', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_phone_recharge_type' AND sd.value = 'RECHARGE' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '扣费', 'DEDUCT', 'dict_phone_recharge_type', 0, 'warning', '', NULL, 'flyway-v237', NOW(), 'flyway-v237', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_phone_recharge_type' AND sd.value = 'DEDUCT' AND sd.deleted = b'0'
);


-- ============================================================================
-- V238 — asset trace analysis menu
-- ============================================================================

-- ADR-106：资产穿透分析菜单（直挂 6108 · sort 2）+ role_id=1

-- ADR-106：资产穿透分析菜单（直挂 6108 · sort 2）+ role_id=1

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6471, '资产穿透分析', 'ops:home:view', 2, 2, 6108, 'asset-trace', 'ep:connection',
    'ops/company-asset/AssetTraceAnalysis', 'AssetTraceAnalysis', 0, b'1', b'1', b'1', 'flyway-v238'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6471);

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id)
SELECT 1, 6471, 'flyway-v238', 1
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM system_role_menu rm
    WHERE rm.role_id = 1 AND rm.menu_id = 6471 AND rm.deleted = b'0'
);


-- ============================================================================
-- V239 — phone platform slot on phone
-- ============================================================================

-- ADR-107：平台槽位挂 oa_phone；货位 shelf_code；绑定日志；企微换绑上限参数

UPDATE system_menu
SET visible = b'0', updater = 'flyway-v239', update_time = NOW()
WHERE id = 6464 AND deleted = b'0';


-- ============================================================================
-- POST-V239 — patch-dict-platform-slot-status-deprecate-legacy-shenyu-system.sql
-- POST-V239 — deprecate legacy slot-status labels
-- ============================================================================
-- ADR-107：手机槽位 UI 仅三态；扩展槽位态标记 deprecated（不删行、不改 value）
-- 用法：mysql -h 127.0.0.1 -u root -proot < scripts/integration-config/patch-dict-platform-slot-status-deprecate-legacy-shenyu-system.sql


UPDATE system_dict_data sd
SET sd.remark = TRIM(CONCAT(IFNULL(sd.remark, ''), ' [deprecated-ADR-107-phone-slot-UI]')),
    sd.updater = 'patch-slot-3state',
    sd.update_time = NOW()
WHERE sd.dict_type = 'dict_platform_slot_status'
  AND sd.deleted = b'0'
  AND sd.value IN ('THROTTLED', 'COOLDOWN', 'BANNED', 'DEPRECATED')
  AND (sd.remark IS NULL OR sd.remark NOT LIKE '%deprecated-ADR-107-phone-slot-UI%');


-- ============================================================================
-- V242 — dict platform slot official account
-- ============================================================================

-- ADR-107 增补 2026-11-26：dict_platform_slot_type 补公众号（部分环境仅有 ADR-107 六平台字典）

-- ADR-107 增补 2026-11-26：dict_platform_slot_type 补公众号（部分环境仅有 ADR-107 六平台字典）
INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 5, '公众号', 'OFFICIAL_ACCOUNT', 'dict_platform_slot_type', 0, 'default', '', NULL, 'flyway-v242', NOW(), 'flyway-v242', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_platform_slot_type' AND sd.value = 'OFFICIAL_ACCOUNT' AND sd.deleted = b'0'
);


-- ============================================================================
-- V245 — dict account status platform values
-- ============================================================================

-- ADR-109：dict_account_status 平台账号运营状态（oa_account.status；非 shortVideoStatus/liveStatus 原文）
-- 策略：软增新值；保留历史项并写 remark 映射，不物理删除
-- ----- shenyu-sys（与 V242 同源 · 联调 Flyway） -----

-- ADR-109：dict_account_status 平台账号运营状态（oa_account.status；非 shortVideoStatus/liveStatus 原文）
-- 策略：软增新值；保留历史项并写 remark 映射，不物理删除

-- ----- shenyu-sys（与 V242 同源 · 联调 Flyway） -----
INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '限流', 'RATE_LIMIT', 'dict_account_status', 0, 'warning', '', NULL, 'flyway-v245', NOW(), 'flyway-v245', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_account_status' AND sd.value = 'RATE_LIMIT' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '冷却', 'COOLING', 'dict_account_status', 0, 'warning', '', NULL, 'flyway-v245', NOW(), 'flyway-v245', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_account_status' AND sd.value = 'COOLING' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 4, '已弃用', 'DEPRECATED', 'dict_account_status', 0, 'info', '', NULL, 'flyway-v245', NOW(), 'flyway-v245', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_account_status' AND sd.value = 'DEPRECATED' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 5, '封1天', 'BAN_1D', 'dict_account_status', 0, 'danger', '', NULL, 'flyway-v245', NOW(), 'flyway-v245', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_account_status' AND sd.value = 'BAN_1D' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 6, '封3天', 'BAN_3D', 'dict_account_status', 0, 'danger', '', NULL, 'flyway-v245', NOW(), 'flyway-v245', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_account_status' AND sd.value = 'BAN_3D' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 7, '封7天', 'BAN_7D', 'dict_account_status', 0, 'danger', '', NULL, 'flyway-v245', NOW(), 'flyway-v245', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_account_status' AND sd.value = 'BAN_7D' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 8, '封15天', 'BAN_15D', 'dict_account_status', 0, 'danger', '', NULL, 'flyway-v245', NOW(), 'flyway-v245', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_account_status' AND sd.value = 'BAN_15D' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 9, '封30天', 'BAN_30D', 'dict_account_status', 0, 'danger', '', NULL, 'flyway-v245', NOW(), 'flyway-v245', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_account_status' AND sd.value = 'BAN_30D' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 10, '封3年', 'BAN_3Y', 'dict_account_status', 0, 'danger', '', NULL, 'flyway-v245', NOW(), 'flyway-v245', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_account_status' AND sd.value = 'BAN_3Y' AND sd.deleted = b'0'
);

INSERT INTO system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 11, '永封', 'BAN_FOREVER', 'dict_account_status', 0, 'danger', '', NULL, 'flyway-v245', NOW(), 'flyway-v245', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM system_dict_data sd
    WHERE sd.dict_type = 'dict_account_status' AND sd.value = 'BAN_FOREVER' AND sd.deleted = b'0'
);

UPDATE system_dict_data
SET remark = 'legacy-map:DISABLED→DEPRECATED', sort = 98, updater = 'flyway-v245', update_time = NOW()
WHERE dict_type = 'dict_account_status' AND value = 'DISABLED' AND deleted = b'0'
  AND (remark IS NULL OR remark = '');


-- ============================================================================
-- V246 — asset trace analysis menu sort last
-- ============================================================================

-- ADR-106：资产穿透分析（6471）在 公司资产管理（6108）下置于最后一位（V238 曾 sort=2 与分组并列）
-- 兄弟：6436 sort=1；6460–6463 sort=2–5

-- ADR-106：资产穿透分析（6471）在 公司资产管理（6108）下置于最后一位（V238 曾 sort=2 与分组并列）
-- 兄弟：6436 sort=1；6460–6463 sort=2–5

UPDATE system_menu m
INNER JOIN (
    SELECT COALESCE(MAX(sort), 0) + 1 AS target_sort
    FROM system_menu
    WHERE parent_id = 6108 AND deleted = b'0' AND id <> 6471
) t ON 1 = 1
SET m.sort = t.target_sort,
    m.updater = 'flyway-v246',
    m.update_time = NOW()
WHERE m.id = 6471 AND m.parent_id = 6108 AND m.deleted = b'0';


-- ============================================================================
-- V248 — ops miniprogram menu
-- ============================================================================

-- ADR-110：小程序管理菜单 6472–6475；6463 下 sort 4，运营域名/检测页顺延

-- ADR-110：小程序管理菜单 6472–6475；6463 下 sort 4，运营域名/检测页顺延

UPDATE system_menu
SET sort = 5, updater = 'flyway-v248', update_time = NOW()
WHERE id = 6412 AND parent_id = 6463 AND deleted = b'0';

UPDATE system_menu
SET sort = 6, updater = 'flyway-v248', update_time = NOW()
WHERE id = 6413 AND parent_id = 6463 AND deleted = b'0';

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6472, '小程序', 'ops:miniprogram:list', 2, 4, 6463, 'miniprogram', 'ep:cellphone',
    'ops/company-asset/MiniprogramManage', 'MiniprogramManage', 0, b'1', b'1', b'1', 'flyway-v248'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6472);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6473, '小程序创建', 'ops:miniprogram:create', 3, 1, 6472, '', '', '', '', 0, b'1', b'1', b'1', 'flyway-v248'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6473);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6474, '小程序更新', 'ops:miniprogram:update', 3, 2, 6472, '', '', '', '', 0, b'1', b'1', b'1', 'flyway-v248'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6474);

INSERT INTO system_menu (
    id, name, permission, type, sort, parent_id, path, icon, component, component_name,
    status, visible, keep_alive, always_show, creator
)
SELECT
    6475, '小程序删除', 'ops:miniprogram:delete', 3, 3, 6472, '', '', '', '', 0, b'1', b'1', b'1', 'flyway-v248'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM system_menu WHERE id = 6475);

INSERT INTO system_role_menu (role_id, menu_id, creator, tenant_id)
SELECT 1, m.id, 'flyway-v248', 1
FROM system_menu m
WHERE m.id IN (6472, 6473, 6474, 6475) AND m.deleted = b'0'
  AND NOT EXISTS (
      SELECT 1 FROM system_role_menu rm
      WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.deleted = b'0'
  );


-- ============================================================================
-- V249 — ops menu icons
-- ============================================================================

-- V249：运营数据（6100 子树）菜单图标差异化；仅更新 system_menu.icon
-- Map: scripts/integration-config/ops-menu-icon-map-v249.json
-- Ops 运营数据菜单图标差异化（仅 icon 字段）
-- SSOT map: scripts/integration-config/ops-menu-icon-map-v249.json
-- 目标库: shenyu-system（手工执行时 USE shenyu-system;）

-- V249：运营数据（6100 子树）菜单图标差异化；仅更新 system_menu.icon
-- Map: scripts/integration-config/ops-menu-icon-map-v249.json
-- Ops 运营数据菜单图标差异化（仅 icon 字段）
-- SSOT map: scripts/integration-config/ops-menu-icon-map-v249.json
-- 目标库: shenyu-system（手工执行时 USE shenyu-system;）
SET NAMES utf8mb4;

BEGIN;

DROP TEMPORARY TABLE IF EXISTS ops_menu_icon_v249;

CREATE TEMPORARY TABLE ops_menu_icon_v249 (id BIGINT NOT NULL PRIMARY KEY, icon VARCHAR(64) NOT NULL);

INSERT INTO ops_menu_icon_v249 (id, icon) VALUES
    (6100, 'ep:data-analysis'),
    (6101, 'ep:view'),
    (6102, 'ep:edit-pen'),
    (6103, 'ep:pie-chart'),
    (6104, 'ep:download'),
    (6105, 'ep:setting'),
    (6106, 'ep:trophy'),
    (6107, 'ep:wallet'),
    (6108, 'ep:box'),
    (6109, 'ep:compass'),
    (6110, 'ep:tools'),
    (6111, 'ep:promotion'),
    (6112, 'ep:medal'),
    (6113, 'ep:flag'),
    (6114, 'ep:collection-tag'),
    (6115, 'ep:user'),
    (6116, 'ep:warning-filled'),
    (6117, 'ep:notebook'),
    (6118, 'ep:circle-check'),
    (6119, 'ep:reading'),
    (6120, 'ep:grid'),
    (6121, 'ep:calendar'),
    (6122, 'ep:list'),
    (6123, 'ep:checked'),
    (6124, 'ep:tickets'),
    (6125, 'ep:search'),
    (6126, 'ep:data-line'),
    (6127, 'ep:money'),
    (6128, 'ep:filter'),
    (6129, 'ep:odometer'),
    (6130, 'ep:trend-charts'),
    (6131, 'ep:monitor'),
    (6132, 'ep:platform'),
    (6133, 'ep:document-copy'),
    (6136, 'ep:timer'),
    (6140, 'ep:bell'),
    (6141, 'ep:set-up'),
    (6142, 'ep:link'),
    (6143, 'ep:video-play'),
    (6144, 'ep:medal'),
    (6145, 'ep:files'),
    (6146, 'ep:wallet'),
    (6147, 'ep:pie-chart'),
    (6148, 'ep:house'),
    (6149, 'ep:platform'),
    (6150, 'ep:user-filled'),
    (6151, 'ep:iphone'),
    (6152, 'ep:avatar'),
    (6153, 'ep:phone-filled'),
    (6154, 'ep:data-line'),
    (6156, 'ep:pie-chart'),
    (6157, 'ep:avatar'),
    (6158, 'ep:picture-filled'),
    (6159, 'ep:collection'),
    (6160, 'ep:cpu'),
    (6161, 'ep:chat-dot-round'),
    (6162, 'ep:upload-filled'),
    (6163, 'ep:files'),
    (6164, 'ep:download'),
    (6165, 'ep:collection'),
    (6166, 'ep:shopping-cart'),
    (6167, 'ep:bell-filled'),
    (6168, 'ep:odometer'),
    (6175, 'ep:finished'),
    (6194, 'ep:memo'),
    (6401, 'ep:flag'),
    (6411, 'ep:share'),
    (6412, 'ep:link'),
    (6413, 'ep:view'),
    (6420, 'ep:office-building'),
    (6421, 'ep:aim'),
    (6430, 'ep:message'),
    (6431, 'ep:sunny'),
    (6432, 'ep:trend-charts'),
    (6433, 'ep:calendar'),
    (6434, 'ep:warning'),
    (6435, 'ep:notebook'),
    (6436, 'ep:odometer'),
    (6437, 'ep:user'),
    (6438, 'ep:cpu'),
    (6439, 'ep:monitor'),
    (6440, 'ep:chrome-filled'),
    (6460, 'ep:avatar'),
    (6461, 'ep:watch'),
    (6462, 'ep:key'),
    (6463, 'ep:connection'),
    (6464, 'ep:grid'),
    (6470, 'ep:pie-chart'),
    (6471, 'ep:connection'),
    (6472, 'ep:cellphone');

UPDATE system_menu m
INNER JOIN ops_menu_icon_v249 p ON p.id = m.id
SET m.icon = p.icon, m.updater = 'patch-v249', m.update_time = NOW()
WHERE m.deleted = b'0'
  AND (m.icon IS NULL OR m.icon COLLATE utf8mb4_unicode_ci <> p.icon COLLATE utf8mb4_unicode_ci);

COMMIT;
