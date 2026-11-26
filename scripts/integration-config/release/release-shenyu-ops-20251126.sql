-- =============================================================================
-- Manual release SQL · database: shenyu-ops
-- Branch: feat/ops-operating-closure · Submodule migrations: V207–V249
-- Generated: 2026-11-26 by scripts/integration-config/release/_build_release_sql_20251126.py
-- Source SSOT: football-module-ops-server/src/main/resources/db/migration/
-- DO NOT run on wrong database. Review idempotency before production.
-- =============================================================================
SET NAMES utf8mb4;


-- ============================================================================
-- V207 — ops account stage and group positions
-- ============================================================================

-- 片 1：账号阶段、账号涨粉；IP 组岗位字典（开播运营、跟播、维护人）
-- 阶段不替代封禁。涨粉实绩 / 涨粉目标允许空白，不写 0。

-- 片 1：账号阶段、账号涨粉；IP 组岗位字典（开播运营、跟播、维护人）
-- 阶段不替代封禁。涨粉实绩 / 涨粉目标允许空白，不写 0。

SET @needs_operate_stage := (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'oa_account'
      AND COLUMN_NAME = 'operate_stage'
);

SET @sql_operate_stage := IF(@needs_operate_stage = 0,
    'ALTER TABLE oa_account ADD COLUMN operate_stage VARCHAR(32) NULL COMMENT ''账号阶段 dict_account_operate_stage：养号、正常运营、停用、废弃'' AFTER status',
    'SELECT ''V207 skip: operate_stage exists'' AS notice'
);

PREPARE stmt_operate_stage FROM @sql_operate_stage;

EXECUTE stmt_operate_stage;

DEALLOCATE PREPARE stmt_operate_stage;

SET @needs_fan_actual := (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'oa_account'
      AND COLUMN_NAME = 'fan_growth_actual'
);

SET @sql_fan_actual := IF(@needs_fan_actual = 0,
    'ALTER TABLE oa_account ADD COLUMN fan_growth_actual BIGINT NULL COMMENT ''账号涨粉实绩，空白不是 0，与当场涨粉分开'' AFTER operate_stage',
    'SELECT ''V207 skip: fan_growth_actual exists'' AS notice'
);

PREPARE stmt_fan_actual FROM @sql_fan_actual;

EXECUTE stmt_fan_actual;

DEALLOCATE PREPARE stmt_fan_actual;

SET @needs_fan_target := (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'oa_account'
      AND COLUMN_NAME = 'fan_growth_target'
);

SET @sql_fan_target := IF(@needs_fan_target = 0,
    'ALTER TABLE oa_account ADD COLUMN fan_growth_target BIGINT NULL COMMENT ''账号涨粉目标，空白不是 0，与当场涨粉分开'' AFTER fan_growth_actual',
    'SELECT ''V207 skip: fan_growth_target exists'' AS notice'
);

PREPARE stmt_fan_target FROM @sql_fan_target;

EXECUTE stmt_fan_target;

DEALLOCATE PREPARE stmt_fan_target;


-- ============================================================================
-- V208 — ops week and day plan
-- ============================================================================

-- 片 2：任务登记日计划。线路、域名可空，本片不建线路库和运营域名。
-- 计划数字留在登记行。直播作业只记关联，不在本脚本加复盘或费用。

-- 片 2：任务登记日计划。线路、域名可空，本片不建线路库和运营域名。
-- 计划数字留在登记行。直播作业只记关联，不在本脚本加复盘或费用。

SET @needs_sell := (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'oa_work_task_assignment'
      AND COLUMN_NAME = 'sell_enabled'
);

SET @sql_sell := IF(@needs_sell = 0,
    'ALTER TABLE oa_work_task_assignment ADD COLUMN sell_enabled TINYINT NULL COMMENT ''是否开卖 1=是 0=否'' AFTER sales_platform',
    'SELECT ''V208 skip: sell_enabled exists'' AS notice'
);

PREPARE stmt_sell FROM @sql_sell;

EXECUTE stmt_sell;

DEALLOCATE PREPARE stmt_sell;

SET @needs_share := (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'oa_work_task_assignment'
      AND COLUMN_NAME = 'session_share'
);

SET @sql_share := IF(@needs_share = 0,
    'ALTER TABLE oa_work_task_assignment ADD COLUMN session_share VARCHAR(200) NULL COMMENT ''早场/中晚场份额，按所填保存，空白不是 0'' AFTER sell_enabled',
    'SELECT ''V208 skip: session_share exists'' AS notice'
);

PREPARE stmt_share FROM @sql_share;

EXECUTE stmt_share;

DEALLOCATE PREPARE stmt_share;

SET @needs_follow := (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'oa_work_task_assignment'
      AND COLUMN_NAME = 'follow_user_id'
);

SET @sql_follow := IF(@needs_follow = 0,
    'ALTER TABLE oa_work_task_assignment ADD COLUMN follow_user_id BIGINT NULL COMMENT ''跟播，Football 用户 id'' AFTER session_share',
    'SELECT ''V208 skip: follow_user_id exists'' AS notice'
);

PREPARE stmt_follow FROM @sql_follow;

EXECUTE stmt_follow;

DEALLOCATE PREPARE stmt_follow;

SET @needs_strategy := (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'oa_work_task_assignment'
      AND COLUMN_NAME = 'traffic_strategy'
);

SET @sql_strategy := IF(@needs_strategy = 0,
    'ALTER TABLE oa_work_task_assignment ADD COLUMN traffic_strategy VARCHAR(500) NULL COMMENT ''投流策略，按所填保存'' AFTER follow_user_id',
    'SELECT ''V208 skip: traffic_strategy exists'' AS notice'
);

PREPARE stmt_strategy FROM @sql_strategy;

EXECUTE stmt_strategy;

DEALLOCATE PREPARE stmt_strategy;

SET @needs_line := (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'oa_work_task_assignment'
      AND COLUMN_NAME = 'exit_line_id'
);

SET @sql_line := IF(@needs_line = 0,
    'ALTER TABLE oa_work_task_assignment ADD COLUMN exit_line_id BIGINT NULL COMMENT ''出口线路，本片可空'' AFTER traffic_strategy',
    'SELECT ''V208 skip: exit_line_id exists'' AS notice'
);

PREPARE stmt_line FROM @sql_line;

EXECUTE stmt_line;

DEALLOCATE PREPARE stmt_line;

SET @needs_domain := (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'oa_work_task_assignment'
      AND COLUMN_NAME = 'ops_domain_id'
);

SET @sql_domain := IF(@needs_domain = 0,
    'ALTER TABLE oa_work_task_assignment ADD COLUMN ops_domain_id BIGINT NULL COMMENT ''运营域名，本片可空'' AFTER exit_line_id',
    'SELECT ''V208 skip: ops_domain_id exists'' AS notice'
);

PREPARE stmt_domain FROM @sql_domain;

EXECUTE stmt_domain;

DEALLOCATE PREPARE stmt_domain;

SET @needs_nurture := (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'oa_work_task_assignment'
      AND COLUMN_NAME = 'nurture_mark'
);

SET @sql_nurture := IF(@needs_nurture = 0,
    'ALTER TABLE oa_work_task_assignment ADD COLUMN nurture_mark TINYINT NULL COMMENT ''保存时的养号标记，1=养号'' AFTER ops_domain_id',
    'SELECT ''V208 skip: nurture_mark exists'' AS notice'
);

PREPARE stmt_nurture FROM @sql_nurture;

EXECUTE stmt_nurture;

DEALLOCATE PREPARE stmt_nurture;

SET @needs_session := (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'oa_work_task_assignment'
      AND COLUMN_NAME = 'live_session_id'
);

SET @sql_session := IF(@needs_session = 0,
    'ALTER TABLE oa_work_task_assignment ADD COLUMN live_session_id VARCHAR(36) NULL COMMENT ''关联的一场直播作业 roi_record.id'' AFTER nurture_mark',
    'SELECT ''V208 skip: live_session_id exists'' AS notice'
);

PREPARE stmt_session FROM @sql_session;

EXECUTE stmt_session;

DEALLOCATE PREPARE stmt_session;


-- ============================================================================
-- V209 — ops live session execution
-- ============================================================================

-- 片 3：已关联的直播作业记下确认当时的 IP 组。费用仍是场次上的一笔，不另建对照表。
-- 复盘、引流、待补齐写在场次 payload，不回写任务登记。
-- live_session_id (utf8mb4_general_ci) vs roi_record.id (utf8mb4_unicode_ci) → ERROR 1267 without explicit collation.

-- 片 3：已关联的直播作业记下确认当时的 IP 组。费用仍是场次上的一笔，不另建对照表。
-- 复盘、引流、待补齐写在场次 payload，不回写任务登记。

-- live_session_id (utf8mb4_general_ci) vs roi_record.id (utf8mb4_unicode_ci) → ERROR 1267 without explicit collation.
UPDATE roi_record r
INNER JOIN oa_work_task_assignment a
    ON a.tenant_id = r.tenant_id
   AND a.live_session_id COLLATE utf8mb4_unicode_ci = r.id
INNER JOIN oa_work_task_sheet s
    ON s.tenant_id = a.tenant_id AND s.id = a.sheet_id
SET r.payload = JSON_SET(r.payload, '$.ipGroupId', CAST(s.ip_group_id AS CHAR))
WHERE r.kind = 'session'
  AND s.ip_group_id IS NOT NULL
  AND (
      JSON_EXTRACT(r.payload, '$.ipGroupId') IS NULL
      OR JSON_UNQUOTE(JSON_EXTRACT(r.payload, '$.ipGroupId')) IN ('', 'null')
  );


-- ============================================================================
-- V210 — ops group goal
-- ============================================================================

-- 片 4：组目标。年、季、月、周订单金额分开保存。基准业绩、目标业绩另表，不按系数生成。
-- 执行金额不落库，页面只读已有订单归因。本表没有退款列。

-- 片 4：组目标。年、季、月、周订单金额分开保存。基准业绩、目标业绩另表，不按系数生成。
-- 执行金额不落库，页面只读已有订单归因。本表没有退款列。

CREATE TABLE IF NOT EXISTS oa_group_goal (
    id                 BIGINT         NOT NULL AUTO_INCREMENT PRIMARY KEY,
    tenant_id          BIGINT         NOT NULL,
    ip_group_id        BIGINT         NOT NULL,
    period_type        VARCHAR(16)    NOT NULL COMMENT 'dict_group_goal_period：YEAR QUARTER MONTH WEEK',
    period_key         VARCHAR(32)    NOT NULL COMMENT '年 2026；季 2026-Q1；月 2026-03；周为该周周一',
    parent_period_key  VARCHAR(32)    NULL COMMENT '下一时间级的上级周期。年为空',
    period_start       DATE           NOT NULL,
    period_end         DATE           NOT NULL,
    order_amount       DECIMAL(16,2)  NULL COMMENT '订单金额目标。空白不是 0，差额不回写到这里',
    creator            VARCHAR(64)    DEFAULT 'system',
    create_time        TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updater            VARCHAR(64)    DEFAULT 'system',
    update_time        TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted            SMALLINT       NOT NULL DEFAULT 0,
    UNIQUE KEY uk_oa_group_goal_period (tenant_id, ip_group_id, period_type, period_key, deleted),
    KEY idx_oa_group_goal_group (tenant_id, ip_group_id)
);

CREATE TABLE IF NOT EXISTS oa_group_performance (
    id               BIGINT         NOT NULL AUTO_INCREMENT PRIMARY KEY,
    tenant_id        BIGINT         NOT NULL,
    ip_group_id      BIGINT         NOT NULL,
    baseline_amount  DECIMAL(16,2)  NULL COMMENT '基准业绩，手填',
    target_amount    DECIMAL(16,2)  NULL COMMENT '目标业绩，手填，不按 120 生成',
    creator          VARCHAR(64)    DEFAULT 'system',
    create_time      TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updater          VARCHAR(64)    DEFAULT 'system',
    update_time      TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted          SMALLINT       NOT NULL DEFAULT 0,
    UNIQUE KEY uk_oa_group_performance (tenant_id, ip_group_id, deleted)
);


-- ============================================================================
-- V211 — ops exit line and domain
-- ============================================================================

-- 片 5：出口线路、运营域名。不读取、不修改系统管理的域名配置。
-- 线路没有停用状态。命中风险名单后新开卖不可选，库里仍保留。
-- 域名阶段只有备案中、申诉中、使用、备用。自动检测和微信侧结果分列。

-- 片 5：出口线路、运营域名。不读取、不修改系统管理的域名配置。
-- 线路没有停用状态。命中风险名单后新开卖不可选，库里仍保留。
-- 域名阶段只有备案中、申诉中、使用、备用。自动检测和微信侧结果分列。

CREATE TABLE IF NOT EXISTS oa_exit_line (
    id           BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY,
    tenant_id    BIGINT       NOT NULL,
    line_name    VARCHAR(200) NOT NULL COMMENT '线路',
    risk_hit     TINYINT      NOT NULL DEFAULT 0 COMMENT '1=已命中风险名单，新开卖不可选',
    creator      VARCHAR(64)  DEFAULT 'system',
    create_time  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updater      VARCHAR(64)  DEFAULT 'system',
    update_time  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted      SMALLINT     NOT NULL DEFAULT 0,
    KEY idx_oa_exit_line_tenant (tenant_id, deleted)
);

CREATE TABLE IF NOT EXISTS oa_ops_domain (
    id               BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY,
    tenant_id        BIGINT       NOT NULL,
    domain_name      VARCHAR(255) NOT NULL COMMENT '运营域名',
    stage            VARCHAR(32)  NOT NULL COMMENT 'dict_ops_domain_stage',
    auto_open        TINYINT      NULL COMMENT '自动检测能否打开。1=可打开 0=打不开。不是微信内打开',
    auto_detected_at TIMESTAMP    NULL COMMENT '自动检测时间',
    wechat_result    VARCHAR(32)  NULL COMMENT '微信内打开 或 微信内未确认',
    wechat_result_at TIMESTAMP    NULL COMMENT '微信侧结果时间',
    creator          VARCHAR(64)  DEFAULT 'system',
    create_time      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updater          VARCHAR(64)  DEFAULT 'system',
    update_time      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted          SMALLINT     NOT NULL DEFAULT 0,
    KEY idx_oa_ops_domain_tenant (tenant_id, deleted)
);

INSERT INTO sys_role (id, tenant_id, code, name, status, data_scope, remark, creator, updater)
SELECT 8, 1, 'ops_domain_admin', '域名管理员', 'ENABLED', 'SELF',
       '运营域名阶段只由这个角色修改。不是 IP 组里的维护人', 'flyway-v211', 'flyway-v211'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM sys_role r WHERE r.code = 'ops_domain_admin' AND r.tenant_id = 1 AND r.deleted = 0
)
AND NOT EXISTS (
    SELECT 1 FROM sys_role r WHERE r.id = 8
);


-- ============================================================================
-- V212 — ops domain detect and exit line group
-- ============================================================================

-- ADR-090：出口线路归属 IP 组；运营域名自动检测间隔；手工维护微信已经拦截。
-- 不读取、不修改系统管理的域名配置。

-- ADR-090：出口线路归属 IP 组；运营域名自动检测间隔；手工维护微信已经拦截。
-- 不读取、不修改系统管理的域名配置。

SET @needs_ip_group := (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'oa_exit_line'
      AND COLUMN_NAME = 'ip_group_id'
);

SET @sql_ip_group := IF(@needs_ip_group = 0,
    'ALTER TABLE oa_exit_line ADD COLUMN ip_group_id BIGINT NULL COMMENT ''归属 IP 组'' AFTER line_name',
    'SELECT ''V212 skip: ip_group_id exists'' AS notice'
);

PREPARE stmt_ip_group FROM @sql_ip_group;

EXECUTE stmt_ip_group;

DEALLOCATE PREPARE stmt_ip_group;

CREATE TABLE IF NOT EXISTS oa_ops_domain_detect_setting (
    id                BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY,
    tenant_id         BIGINT       NOT NULL,
    interval_minutes  INT          NOT NULL DEFAULT 60 COMMENT '自动检测间隔分钟，默认 60',
    last_run_at       TIMESTAMP    NULL COMMENT '最近一次自动检测开始回写的时间',
    creator           VARCHAR(64)  DEFAULT 'system',
    create_time       TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updater           VARCHAR(64)  DEFAULT 'system',
    update_time       TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted           SMALLINT     NOT NULL DEFAULT 0,
    UNIQUE KEY uk_oa_ops_domain_detect_tenant (tenant_id)
);


-- ============================================================================
-- V213 — ops report grain and view dict
-- No shenyu-ops DDL (system-only or DML-only in system DB)
-- ============================================================================


-- ============================================================================
-- V214 — plan template nullable and report view
-- ============================================================================

-- 周排期或阶段计划可以不选 SOP。template_id 改为可空，不插入假模板。
-- 开播运营、跟播打开本组报表。不把数据报表授给全部角色。

-- 周排期或阶段计划可以不选 SOP。template_id 改为可空，不插入假模板。
-- 开播运营、跟播打开本组报表。不把数据报表授给全部角色。

SET @nullable := (
    SELECT IS_NULLABLE
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'oa_content_plan'
      AND COLUMN_NAME = 'template_id'
);

SET @sql_template := IF(@nullable = 'NO',
    'ALTER TABLE oa_content_plan MODIFY COLUMN template_id BIGINT NULL COMMENT ''SOP 模板，周排期或阶段计划可空''',
    'SELECT ''V214 skip: template_id already nullable'' AS notice'
);

PREPARE stmt_template FROM @sql_template;

EXECUTE stmt_template;

DEALLOCATE PREPARE stmt_template;


-- ============================================================================
-- V215 — ops company goal
-- ============================================================================

-- 公司目标按租户另存，不写进 IP 组月目标。周目标旧行保留，本脚本不删。

-- 公司目标按租户另存，不写进 IP 组月目标。周目标旧行保留，本脚本不删。

CREATE TABLE IF NOT EXISTS oa_company_goal (
    id                 BIGINT         NOT NULL AUTO_INCREMENT PRIMARY KEY,
    tenant_id          BIGINT         NOT NULL,
    period_type        VARCHAR(16)    NOT NULL COMMENT 'dict_group_goal_period：YEAR QUARTER MONTH',
    period_key         VARCHAR(32)    NOT NULL COMMENT '年 2026；季 2026-Q1；月 2026-03',
    parent_period_key  VARCHAR(32)    NULL,
    period_start       DATE           NOT NULL,
    period_end         DATE           NOT NULL,
    order_amount       DECIMAL(16,2)  NULL COMMENT '手填目标。空白拿掉这一档，0 仍保留',
    creator            VARCHAR(64)    DEFAULT 'system',
    create_time        TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updater            VARCHAR(64)    DEFAULT 'system',
    update_time        TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted            SMALLINT       NOT NULL DEFAULT 0,
    UNIQUE KEY uk_oa_company_goal_period (tenant_id, period_type, period_key, deleted),
    KEY idx_oa_company_goal_tenant (tenant_id)
);


-- ============================================================================
-- V216 — ops day gmv traffic and month traffic
-- ============================================================================

-- ADR-091：日 GMV/日流量挂在日计划表头；组目标本月流量计划。
-- 本地 Flyway 可能关闭：脚本入库后手工应用到 shenyu-ops。

-- ADR-091：日 GMV/日流量挂在日计划表头；组目标本月流量计划。
-- 本地 Flyway 可能关闭：脚本入库后手工应用到 shenyu-ops。

SET @needs_day_gmv := (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'oa_work_task_sheet'
      AND COLUMN_NAME = 'day_gmv'
);

SET @sql_day_gmv := IF(@needs_day_gmv = 0,
    'ALTER TABLE oa_work_task_sheet ADD COLUMN day_gmv DECIMAL(16,2) NULL COMMENT ''日 GMV，按组+工作日一份，空白不是 0'' AFTER remark',
    'SELECT ''V216 skip: day_gmv exists'' AS notice'
);

PREPARE stmt_day_gmv FROM @sql_day_gmv;

EXECUTE stmt_day_gmv;

DEALLOCATE PREPARE stmt_day_gmv;

SET @needs_day_traffic := (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'oa_work_task_sheet'
      AND COLUMN_NAME = 'day_traffic'
);

SET @sql_day_traffic := IF(@needs_day_traffic = 0,
    'ALTER TABLE oa_work_task_sheet ADD COLUMN day_traffic DECIMAL(16,2) NULL COMMENT ''日流量，按组+工作日一份，空白不是 0'' AFTER day_gmv',
    'SELECT ''V216 skip: day_traffic exists'' AS notice'
);

PREPARE stmt_day_traffic FROM @sql_day_traffic;

EXECUTE stmt_day_traffic;

DEALLOCATE PREPARE stmt_day_traffic;

SET @needs_traffic_plan := (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'oa_group_goal'
      AND COLUMN_NAME = 'traffic_plan'
);

SET @sql_traffic_plan := IF(@needs_traffic_plan = 0,
    'ALTER TABLE oa_group_goal ADD COLUMN traffic_plan DECIMAL(16,2) NULL COMMENT ''本月流量计划，空白不是 0'' AFTER order_amount',
    'SELECT ''V216 skip: traffic_plan exists'' AS notice'
);

PREPARE stmt_traffic_plan FROM @sql_traffic_plan;

EXECUTE stmt_traffic_plan;

DEALLOCATE PREPARE stmt_traffic_plan;


-- ============================================================================
-- V217 — ops goal menu nest
-- No shenyu-ops DDL (system-only or DML-only in system DB)
-- ============================================================================


-- ============================================================================
-- V218 — ops group goal confirm
-- ============================================================================

-- 组目标月档确认状态。未确认可编辑；已确认后月度目标与本月流量计划不可改。
-- 本地 Flyway 可能关闭：脚本入库后手工应用到 shenyu-ops。

-- 组目标月档确认状态。未确认可编辑；已确认后月度目标与本月流量计划不可改。
-- 本地 Flyway 可能关闭：脚本入库后手工应用到 shenyu-ops。

SET @needs_confirmed := (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'oa_group_goal'
      AND COLUMN_NAME = 'confirmed'
);

SET @sql_confirmed := IF(@needs_confirmed = 0,
    'ALTER TABLE oa_group_goal ADD COLUMN confirmed SMALLINT NOT NULL DEFAULT 0 COMMENT ''0未确认 1已确认，默认未确认'' AFTER traffic_plan',
    'SELECT ''V218 skip: confirmed exists'' AS notice'
);

PREPARE stmt_confirmed FROM @sql_confirmed;

EXECUTE stmt_confirmed;

DEALLOCATE PREPARE stmt_confirmed;

SET @needs_confirm_time := (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'oa_group_goal'
      AND COLUMN_NAME = 'confirm_time'
);

SET @sql_confirm_time := IF(@needs_confirm_time = 0,
    'ALTER TABLE oa_group_goal ADD COLUMN confirm_time TIMESTAMP NULL COMMENT ''确认时间'' AFTER confirmed',
    'SELECT ''V218 skip: confirm_time exists'' AS notice'
);

PREPARE stmt_confirm_time FROM @sql_confirm_time;

EXECUTE stmt_confirm_time;

DEALLOCATE PREPARE stmt_confirm_time;


-- ============================================================================
-- V219 — ops company goal confirm
-- ============================================================================

-- 公司目标年/季/月各档确认状态。未确认可编辑；已确认后不能改金额。
-- 本地 Flyway 可能关闭：脚本入库后手工应用到 shenyu-ops。

-- 公司目标年/季/月各档确认状态。未确认可编辑；已确认后不能改金额。
-- 本地 Flyway 可能关闭：脚本入库后手工应用到 shenyu-ops。

SET @needs_confirmed := (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'oa_company_goal'
      AND COLUMN_NAME = 'confirmed'
);

SET @sql_confirmed := IF(@needs_confirmed = 0,
    'ALTER TABLE oa_company_goal ADD COLUMN confirmed SMALLINT NOT NULL DEFAULT 0 COMMENT ''0未确认 1已确认，默认未确认'' AFTER order_amount',
    'SELECT ''V219 skip: confirmed exists'' AS notice'
);

PREPARE stmt_confirmed FROM @sql_confirmed;

EXECUTE stmt_confirmed;

DEALLOCATE PREPARE stmt_confirmed;

SET @needs_confirm_time := (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'oa_company_goal'
      AND COLUMN_NAME = 'confirm_time'
);

SET @sql_confirm_time := IF(@needs_confirm_time = 0,
    'ALTER TABLE oa_company_goal ADD COLUMN confirm_time TIMESTAMP NULL COMMENT ''确认时间'' AFTER confirmed',
    'SELECT ''V219 skip: confirm_time exists'' AS notice'
);

PREPARE stmt_confirm_time FROM @sql_confirm_time;

EXECUTE stmt_confirm_time;

DEALLOCATE PREPARE stmt_confirm_time;


-- ============================================================================
-- V220 — ops work report menu
-- No shenyu-ops DDL (system-only or DML-only in system DB)
-- ============================================================================


-- ============================================================================
-- V221 — ops company asset menu consolidation
-- No shenyu-ops DDL (system-only or DML-only in system DB)
-- ============================================================================


-- ============================================================================
-- V222 — ops outsourced realname
-- ============================================================================

-- P1-① 外包实名（ADR-094 / PRD §3.3）
-- 表字段：镜像 oa_realname 最小集 + vendor_name；PRD 未锁定中间人/合同等扩展字段，禁止推断。
-- 状态复用 dict_realname_status；证件类型复用 dict_id_type。

-- P1-① 外包实名（ADR-094 / PRD §3.3）
-- 表字段：镜像 oa_realname 最小集 + vendor_name；PRD 未锁定中间人/合同等扩展字段，禁止推断。
-- 状态复用 dict_realname_status；证件类型复用 dict_id_type。

CREATE TABLE IF NOT EXISTS oa_outsourced_realname (
    id                  BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '外包实名ID',
    tenant_id           BIGINT       NOT NULL COMMENT '租户ID',
    company_id          BIGINT       NULL COMMENT '所属公司ID',
    vendor_name         VARCHAR(128) NULL COMMENT '外包/代理机构名称（PRD 未细化，ADR-094 最小增量）',
    real_name           VARCHAR(64)  NOT NULL COMMENT '真实姓名',
    id_type             VARCHAR(32)  NOT NULL DEFAULT 'ID_CARD' COMMENT '证件类型',
    id_card_encrypted   VARCHAR(128) NOT NULL COMMENT '证件号（AES-256）',
    phone_encrypted     VARCHAR(128) NOT NULL COMMENT '手机号（AES-256）',
    status              VARCHAR(32)  NOT NULL DEFAULT 'ENABLED' COMMENT '状态 dict_realname_status',
    account_bound_count INT          NOT NULL DEFAULT 0 COMMENT '已绑定账号数量',
    creator             VARCHAR(64)  DEFAULT 'system' COMMENT '创建人',
    create_time         TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updater             VARCHAR(64)  DEFAULT 'system' COMMENT '更新人',
    update_time         TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted             SMALLINT     NOT NULL DEFAULT 0 COMMENT '逻辑删除',
    KEY idx_oa_outsourced_realname_tenant (tenant_id),
    KEY idx_oa_outsourced_realname_company (tenant_id, company_id),
    KEY idx_oa_outsourced_realname_vendor (tenant_id, vendor_name),
    KEY idx_oa_outsourced_realname_name (tenant_id, real_name)
) COMMENT='外包实名人信息表';


-- ============================================================================
-- V223 — ops device
-- ============================================================================

-- P1-② 设备管理（ADR-094 / PRD §3.2）；手机 Option A：可选 phone_id，不改 oa_phone
-- 字典 seed 限定库 `shenyu-sys`（本地/联调 overlay）；`system_menu` 段仍 `shenyu-system`（本地手工同 V227 替换）。

-- P1-② 设备管理（ADR-094 / PRD §3.2）；手机 Option A：可选 phone_id，不改 oa_phone
-- 字典 seed 限定库 `shenyu-sys`（本地/联调 overlay）；`system_menu` 段仍 `shenyu-system`（本地手工同 V227 替换）。

CREATE TABLE IF NOT EXISTS oa_device (
    id                  BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '设备ID',
    tenant_id           BIGINT       NOT NULL COMMENT '租户ID',
    company_id          BIGINT       NULL COMMENT '所属公司',
    ip_group_id         BIGINT       NULL COMMENT '所属IP组',
    device_type         VARCHAR(32)  NOT NULL COMMENT '设备类型 dict_device_type',
    name                VARCHAR(128) NOT NULL COMMENT '设备名称',
    asset_no            VARCHAR(64)  NULL COMMENT '资产编号',
    brand_model         VARCHAR(128) NULL COMMENT '品牌型号',
    sn                  VARCHAR(128) NULL COMMENT '序列号',
    status              VARCHAR(32)  NOT NULL DEFAULT 'IN_STOCK' COMMENT '状态 dict_device_status',
    assignee_user_id    BIGINT       NULL COMMENT '领用人（内部用户 ADR-056）',
    phone_id            BIGINT       NULL COMMENT '关联手机（可选，oa_phone）',
    purchase_date       DATE         NULL COMMENT '采购日期',
    remark              VARCHAR(512) NULL COMMENT '备注',
    creator             VARCHAR(64)  DEFAULT 'system' COMMENT '创建人',
    create_time         TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updater             VARCHAR(64)  DEFAULT 'system' COMMENT '更新人',
    update_time         TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted             SMALLINT     NOT NULL DEFAULT 0 COMMENT '逻辑删除',
    KEY idx_oa_device_tenant (tenant_id),
    KEY idx_oa_device_company (tenant_id, company_id),
    KEY idx_oa_device_ip_group (tenant_id, ip_group_id),
    KEY idx_oa_device_assignee (tenant_id, assignee_user_id),
    KEY idx_oa_device_phone (tenant_id, phone_id),
    UNIQUE KEY uk_oa_device_asset_no (tenant_id, asset_no, deleted)
) COMMENT='非手机类硬件设备';

CREATE TABLE IF NOT EXISTS oa_device_assignment_log (
    id                      BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '记录ID',
    tenant_id               BIGINT       NOT NULL COMMENT '租户ID',
    device_id               BIGINT       NOT NULL COMMENT '设备ID',
    from_assignee_user_id   BIGINT       NULL COMMENT '原领用人',
    to_assignee_user_id     BIGINT       NULL COMMENT '新领用人',
    creator                 VARCHAR(64)  DEFAULT 'system' COMMENT '操作人',
    create_time             TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
    deleted                 SMALLINT     NOT NULL DEFAULT 0 COMMENT '逻辑删除',
    KEY idx_oa_device_assign_log_device (tenant_id, device_id)
) COMMENT='设备领用人变更记录';


-- ============================================================================
-- V224 — ops server
-- ============================================================================

-- P1-④ 服务器管理（ADR-094 / PRD §4.2）
-- 字典 seed 限定库 `shenyu-sys`（本地/联调 overlay）；`system_menu` 段仍 `shenyu-system`（本地手工同 V227 替换）。

-- P1-④ 服务器管理（ADR-094 / PRD §4.2）
-- 字典 seed 限定库 `shenyu-sys`（本地/联调 overlay）；`system_menu` 段仍 `shenyu-system`（本地手工同 V227 替换）。

CREATE TABLE IF NOT EXISTS oa_server (
    id                BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '服务器ID',
    tenant_id         BIGINT       NOT NULL COMMENT '租户ID',
    company_id        BIGINT       NULL COMMENT '所属公司',
    name              VARCHAR(128) NOT NULL COMMENT '服务器名称',
    provider          VARCHAR(128) NULL COMMENT '云厂商/供应商',
    region            VARCHAR(128) NULL COMMENT '地域',
    host_identifier   VARCHAR(256) NULL COMMENT '主机标识（IP/实例ID等）',
    status            VARCHAR(32)  NOT NULL DEFAULT 'IDLE' COMMENT '状态 dict_server_status',
    expire_date       DATE         NULL COMMENT '到期日',
    remark            VARCHAR(512) NULL COMMENT '备注',
    creator           VARCHAR(64)  DEFAULT 'system' COMMENT '创建人',
    create_time       TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updater           VARCHAR(64)  DEFAULT 'system' COMMENT '更新人',
    update_time       TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted           SMALLINT     NOT NULL DEFAULT 0 COMMENT '逻辑删除',
    KEY idx_oa_server_tenant (tenant_id),
    KEY idx_oa_server_company (tenant_id, company_id)
) COMMENT='公司服务器资产';


-- ============================================================================
-- V225 — ops website
-- ============================================================================

-- P1-⑤ 网站管理（ADR-094 / PRD §3.5）
-- 字典 seed 限定库 `shenyu-sys`（本地/联调 overlay）；`system_menu` 段仍 `shenyu-system`（本地手工同 V227 替换）。

-- P1-⑤ 网站管理（ADR-094 / PRD §3.5）
-- 字典 seed 限定库 `shenyu-sys`（本地/联调 overlay）；`system_menu` 段仍 `shenyu-system`（本地手工同 V227 替换）。

CREATE TABLE IF NOT EXISTS oa_website (
    id              BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '网站ID',
    tenant_id       BIGINT       NOT NULL COMMENT '租户ID',
    company_id      BIGINT       NULL COMMENT '所属公司',
    server_id       BIGINT       NULL COMMENT '关联服务器',
    ops_domain_id   BIGINT       NULL COMMENT '关联运营域名',
    name            VARCHAR(128) NOT NULL COMMENT '网站名称',
    access_url      VARCHAR(512) NULL COMMENT '访问地址',
    env             VARCHAR(32)  NULL COMMENT '环境 dict_website_env',
    status          VARCHAR(32)  NOT NULL DEFAULT 'IN_USE' COMMENT '状态 dict_website_status',
    remark          VARCHAR(512) NULL COMMENT '备注',
    creator         VARCHAR(64)  DEFAULT 'system' COMMENT '创建人',
    create_time     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updater         VARCHAR(64)  DEFAULT 'system' COMMENT '更新人',
    update_time     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted         SMALLINT     NOT NULL DEFAULT 0 COMMENT '逻辑删除',
    KEY idx_oa_website_tenant (tenant_id),
    KEY idx_oa_website_company (tenant_id, company_id),
    KEY idx_oa_website_server (tenant_id, server_id),
    KEY idx_oa_website_ops_domain (tenant_id, ops_domain_id)
) COMMENT='公司网站资产';


-- ============================================================================
-- V226 — ops domain server exit line
-- ============================================================================

-- P3-③ 运营域名直挂服务器与出口线路（ADR-095）
-- 不修改 oa_exit_line / oa_server 表结构

-- P3-③ 运营域名直挂服务器与出口线路（ADR-095）
-- 不修改 oa_exit_line / oa_server 表结构

ALTER TABLE oa_ops_domain
    ADD COLUMN server_id BIGINT NULL COMMENT '关联服务器 oa_server.id' AFTER domain_name,
    ADD COLUMN exit_line_id BIGINT NULL COMMENT '关联出口线路 oa_exit_line.id（UI：IP 地址）' AFTER server_id;

ALTER TABLE oa_ops_domain
    ADD KEY idx_oa_ops_domain_server (tenant_id, server_id),
    ADD KEY idx_oa_ops_domain_exit_line (tenant_id, exit_line_id);


-- ============================================================================
-- V227 — ops company asset menu groups
-- No shenyu-ops DDL (system-only or DML-only in system DB)
-- ============================================================================


-- ============================================================================
-- V228 — ops asset ip group
-- ============================================================================

-- P0 资产盘点：手机 / 个微 / 企微员工 挂接所属 IP 组（nullable；对齐 oa_device.ip_group_id 语义）

-- P0 资产盘点：手机 / 个微 / 企微员工 挂接所属 IP 组（nullable；对齐 oa_device.ip_group_id 语义）

ALTER TABLE oa_phone
    ADD COLUMN ip_group_id BIGINT NULL COMMENT '所属IP组' AFTER keeper_id;

ALTER TABLE oa_personal_wechat_account
    ADD COLUMN ip_group_id BIGINT NULL COMMENT '所属IP组';

ALTER TABLE oa_wework_employee
    ADD COLUMN ip_group_id BIGINT NULL COMMENT '所属IP组';

CREATE INDEX idx_oa_phone_ip_group ON oa_phone (tenant_id, ip_group_id);

CREATE INDEX idx_oa_personal_wechat_ip_group ON oa_personal_wechat_account (tenant_id, ip_group_id);

CREATE INDEX idx_oa_wework_employee_ip_group ON oa_wework_employee (tenant_id, ip_group_id);


-- ============================================================================
-- V229 — ops personal wechat ledger fields
-- ============================================================================

-- FR-M4-006 个微台账：好友数（手动）+ 账号情况（对齐 Excel「账号情况」列）；字典 seed 限定 shenyu-sys

-- FR-M4-006 个微台账：好友数（手动）+ 账号情况（对齐 Excel「账号情况」列）；字典 seed 限定 shenyu-sys

ALTER TABLE oa_personal_wechat_account
    ADD COLUMN friend_count INT NULL COMMENT '好友数（手动台账，非奥创同步展示）' AFTER ip_group_id;

ALTER TABLE oa_personal_wechat_account
    ADD COLUMN account_situation VARCHAR(32) NULL COMMENT '账号情况 dict_account_risk_status' AFTER friend_count;


-- ============================================================================
-- V230 — ops personal wechat password enc
-- ============================================================================

-- ADR-097 假设 A：个微登录密码 / 支付密码 AES-256 存储（明文仅经 create/update 写入）

-- ADR-097 假设 A：个微登录密码 / 支付密码 AES-256 存储（明文仅经 create/update 写入）

ALTER TABLE oa_personal_wechat_account
    ADD COLUMN login_password_encrypted VARCHAR(512) NULL COMMENT '登录密码 AES-256' AFTER account_situation;

ALTER TABLE oa_personal_wechat_account
    ADD COLUMN pay_password_encrypted VARCHAR(512) NULL COMMENT '支付密码 AES-256' AFTER login_password_encrypted;


-- ============================================================================
-- V231 — ops asset account fk unify
-- ============================================================================

-- ADR-098：个微 / 企微员工 统一主数据 FK；个微 contact_phone 废弃

-- ADR-098：个微 / 企微员工 统一主数据 FK；个微 contact_phone 废弃

ALTER TABLE oa_personal_wechat_account
    ADD COLUMN company_id BIGINT NULL COMMENT '所属公司' AFTER phone_id,
    ADD COLUMN realname_id BIGINT NULL COMMENT '实名人' AFTER company_id,
    ADD COLUMN manager_user_id BIGINT NULL COMMENT '管理人' AFTER realname_id;

ALTER TABLE oa_personal_wechat_account
    MODIFY COLUMN contact_phone VARCHAR(20) NULL COMMENT '已废弃(ADR-098)，仅存量只读';

CREATE INDEX idx_oa_pwa_company ON oa_personal_wechat_account (tenant_id, company_id);

CREATE INDEX idx_oa_pwa_realname ON oa_personal_wechat_account (tenant_id, realname_id);

CREATE INDEX idx_oa_pwa_manager ON oa_personal_wechat_account (tenant_id, manager_user_id);

UPDATE oa_personal_wechat_account p
    INNER JOIN oa_phone ph
        ON ph.tenant_id = p.tenant_id
        AND ph.deleted = 0
        AND ph.phone_number_hash = LOWER(SHA2(p.contact_phone, 256))
SET p.phone_id = ph.id
WHERE p.phone_id IS NULL
  AND p.contact_phone IS NOT NULL
  AND p.contact_phone REGEXP '^1[3-9][0-9]{9}$';

ALTER TABLE oa_wework_employee
    ADD COLUMN phone_id BIGINT NULL COMMENT '绑定手机' AFTER wework_user_id,
    ADD COLUMN company_id BIGINT NULL COMMENT '所属公司' AFTER phone_id,
    ADD COLUMN realname_id BIGINT NULL COMMENT '实名人' AFTER company_id,
    ADD COLUMN manager_user_id BIGINT NULL COMMENT '管理人' AFTER realname_id;

ALTER TABLE oa_wework_employee
    MODIFY COLUMN phone VARCHAR(20) NULL COMMENT '已废弃(ADR-098)，仅存量只读';

CREATE INDEX idx_oa_wework_emp_phone ON oa_wework_employee (tenant_id, phone_id);

CREATE INDEX idx_oa_wework_emp_company ON oa_wework_employee (tenant_id, company_id);

CREATE INDEX idx_oa_wework_emp_realname ON oa_wework_employee (tenant_id, realname_id);

CREATE INDEX idx_oa_wework_emp_manager ON oa_wework_employee (tenant_id, manager_user_id);

UPDATE oa_wework_employee e
    INNER JOIN oa_phone ph
        ON ph.tenant_id = e.tenant_id
        AND ph.deleted = 0
        AND ph.phone_number_hash = LOWER(SHA2(e.phone, 256))
SET e.phone_id = ph.id
WHERE e.phone_id IS NULL
  AND e.phone IS NOT NULL
  AND e.phone REGEXP '^1[3-9][0-9]{9}$';


-- ============================================================================
-- V232 — ops exit line ip literal and asset fk
-- ============================================================================

-- ADR-099：IP 地址页增加字面量 ip_address + dict_ip_version；服务器/网站可关联 exit_line_id
-- 运营域名 exit_line_id 已存在（V226）

-- ADR-099：IP 地址页增加字面量 ip_address + dict_ip_version；服务器/网站可关联 exit_line_id
-- 运营域名 exit_line_id 已存在（V226）

ALTER TABLE oa_exit_line
    ADD COLUMN ip_address VARCHAR(45) NULL COMMENT 'IP 地址字面量' AFTER line_name,
    ADD COLUMN ip_version VARCHAR(8) NULL COMMENT 'dict_ip_version IPv4/IPv6' AFTER ip_address;

ALTER TABLE oa_server
    ADD COLUMN exit_line_id BIGINT NULL COMMENT '关联 oa_exit_line.id（UI：IP 地址）' AFTER company_id,
    ADD KEY idx_oa_server_exit_line (tenant_id, exit_line_id);

ALTER TABLE oa_website
    ADD COLUMN exit_line_id BIGINT NULL COMMENT '关联 oa_exit_line.id（UI：IP 地址）' AFTER server_id,
    ADD KEY idx_oa_website_exit_line (tenant_id, exit_line_id);


-- ============================================================================
-- V233 — ops slot device
-- ============================================================================

-- ADR-100 P0-S2：设备槽位台账 oa_slot_device + oa_phone_platform_slot；字典 seed 限定 `shenyu-sys`
-- 菜单与权限见 V234

-- ADR-100 P0-S2：设备槽位台账 oa_slot_device + oa_phone_platform_slot；字典 seed 限定 `shenyu-sys`
-- 菜单与权限见 V234

CREATE TABLE IF NOT EXISTS oa_slot_device (
    id                  BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '整机台账ID',
    tenant_id           BIGINT       NOT NULL COMMENT '租户ID',
    device_code         VARCHAR(32)  NOT NULL COMMENT '设备编号 dict_slot_device',
    shelf_code          VARCHAR(32)  NOT NULL COMMENT '货位，租户内唯一',
    phone_id            BIGINT       NULL COMMENT '关联手机 oa_phone.id',
    primary_platform    VARCHAR(32)  NULL COMMENT '主用平台 dict_slot_primary_platform',
    device_status       VARCHAR(32)  NOT NULL DEFAULT 'PENDING_VERIFY' COMMENT 'dict_slot_device_status',
    online_status       VARCHAR(32)  NULL DEFAULT 'UNKNOWN' COMMENT 'dict_slot_online_status',
    keeper_user_id      BIGINT       NULL COMMENT '责任人',
    ip_group_id         BIGINT       NULL COMMENT '整机归属IP组',
    remark              VARCHAR(512) NULL COMMENT '备注',
    creator             VARCHAR(64)  DEFAULT 'system' COMMENT '创建人',
    create_time         TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updater             VARCHAR(64)  DEFAULT 'system' COMMENT '更新人',
    update_time         TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted             SMALLINT     NOT NULL DEFAULT 0 COMMENT '逻辑删除',
    KEY idx_oa_slot_device_tenant (tenant_id),
    KEY idx_oa_slot_device_phone (tenant_id, phone_id),
    KEY idx_oa_slot_device_status (tenant_id, device_status),
  UNIQUE KEY uk_oa_slot_device_code (tenant_id, device_code, deleted),
    UNIQUE KEY uk_oa_slot_device_shelf (tenant_id, shelf_code, deleted),
    UNIQUE KEY uk_oa_slot_device_phone (tenant_id, phone_id, deleted)
) COMMENT='设备槽位台账整机';

CREATE TABLE IF NOT EXISTS oa_phone_platform_slot (
    id                      BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '平台槽位ID',
    tenant_id               BIGINT       NOT NULL COMMENT '租户ID',
    slot_device_id          BIGINT       NOT NULL COMMENT '整机ID',
    platform_type           VARCHAR(32)  NOT NULL COMMENT 'dict_platform_slot_type',
    slot_status             VARCHAR(32)  NOT NULL DEFAULT 'NOT_OPENED' COMMENT 'dict_platform_slot_status',
    internal_account_id     BIGINT       NULL COMMENT '平台账号 oa_account',
    personal_wechat_id      BIGINT       NULL COMMENT '个微 oa_personal_wechat_account',
    wework_employee_id      BIGINT       NULL COMMENT '企微 oa_wework_employee',
    ip_group_id             BIGINT       NULL COMMENT '槽位使用部门IP组',
    assignee_user_id        BIGINT       NULL COMMENT '槽位使用人',
    rebind_count            INT          NOT NULL DEFAULT 0 COMMENT '企微换号次数',
    cooldown_until          DATETIME     NULL COMMENT '冷却到期',
    remark                  VARCHAR(512) NULL COMMENT '备注',
    creator                 VARCHAR(64)  DEFAULT 'system' COMMENT '创建人',
    create_time             TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updater                 VARCHAR(64)  DEFAULT 'system' COMMENT '更新人',
    update_time             TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted                 SMALLINT     NOT NULL DEFAULT 0 COMMENT '逻辑删除',
    KEY idx_oa_platform_slot_device (tenant_id, slot_device_id),
    UNIQUE KEY uk_slot_device_platform (tenant_id, slot_device_id, platform_type, deleted)
) COMMENT='手机平台槽位';


-- ============================================================================
-- V234 — ops slot device menu
-- No shenyu-ops DDL (system-only migration)
-- ============================================================================


-- ============================================================================
-- V235 — ops dict cloud vendor
-- ============================================================================

-- 服务器云厂商字典（PRD 公司资产 P1-④）
-- 字典 seed 限定库 `shenyu-sys`（本地/联调 overlay；与 V224/V232 一致）

-- 服务器云厂商字典（PRD 公司资产 P1-④）
-- 字典 seed 限定库 `shenyu-sys`（本地/联调 overlay；与 V224/V232 一致）

ALTER TABLE oa_server
    MODIFY COLUMN provider VARCHAR(128) NULL COMMENT '云厂商 dict_cloud_vendor';


-- ============================================================================
-- V236 — oa account claim log
-- ============================================================================

-- ADR-104：平台账号领用记录；同一账号仅一条 ACTIVE（生成列唯一约束）

-- ADR-104：平台账号领用记录；同一账号仅一条 ACTIVE（生成列唯一约束）

CREATE TABLE IF NOT EXISTS oa_account_claim_log (
    id                      BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '记录ID',
    tenant_id               BIGINT       NOT NULL COMMENT '租户ID',
    account_id              BIGINT       NOT NULL COMMENT '平台账号 oa_account.id',
    claimant_user_id        BIGINT       NOT NULL COMMENT '领用人 Football system_users.id ADR-056',
    from_holder_user_id     BIGINT       NULL COMMENT '领用前持有人',
    status                  VARCHAR(16)  NOT NULL COMMENT 'ACTIVE|RETURNED',
    claimed_at              TIMESTAMP    NOT NULL COMMENT '领用时间',
    returned_at             TIMESTAMP    NULL COMMENT '归还时间',
    remark                  VARCHAR(512) NULL COMMENT '备注',
    creator                 VARCHAR(64)  DEFAULT 'system' COMMENT '操作人',
    create_time             TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updater                 VARCHAR(64)  DEFAULT 'system',
    update_time             TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted                 SMALLINT     NOT NULL DEFAULT 0,
    active_unique_account_id BIGINT GENERATED ALWAYS AS (
        CASE WHEN status = 'ACTIVE' AND deleted = 0 THEN account_id ELSE NULL END
    ) STORED COMMENT '进行中领用唯一槽位',
    UNIQUE KEY uk_oa_account_claim_active (tenant_id, active_unique_account_id),
    KEY idx_oa_account_claim_account (tenant_id, account_id, create_time),
    KEY idx_oa_account_claim_claimant (tenant_id, claimant_user_id)
) COMMENT='平台账号领用记录';


-- ============================================================================
-- V237 — oa phone recharge log
-- ============================================================================

-- ADR-105：手机号话费充值/扣费流水；余额 = 租户+手机维度 SUM(充值-扣费)

-- ADR-105：手机号话费充值/扣费流水；余额 = 租户+手机维度 SUM(充值-扣费)

CREATE TABLE IF NOT EXISTS oa_phone_recharge_log (
    id           BIGINT        NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '流水ID',
    tenant_id    BIGINT        NOT NULL COMMENT '租户ID',
    phone_id     BIGINT        NOT NULL COMMENT '手机 oa_phone.id',
    entry_type   VARCHAR(16)   NOT NULL COMMENT 'RECHARGE|DEDUCT · dict_phone_recharge_type',
    amount       DECIMAL(12,2) NOT NULL COMMENT '金额(元)，恒为正',
    occurred_at  TIMESTAMP     NOT NULL COMMENT '业务发生时间',
    remark       VARCHAR(512)  NULL COMMENT '备注',
    creator      VARCHAR(64)   DEFAULT 'system' COMMENT '操作人',
    create_time  TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updater      VARCHAR(64)   DEFAULT 'system',
    update_time  TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted      SMALLINT      NOT NULL DEFAULT 0,
    KEY idx_oa_phone_recharge_phone (tenant_id, phone_id, occurred_at),
    KEY idx_oa_phone_recharge_tenant (tenant_id, phone_id)
) COMMENT='手机话费充值/扣费流水';


-- ============================================================================
-- V238 — asset trace analysis menu
-- No shenyu-ops DDL (system-only migration)
-- ============================================================================


-- ============================================================================
-- V239 — phone platform slot on phone
-- ============================================================================

-- ADR-107：平台槽位挂 oa_phone；货位 shelf_code；绑定日志；企微换绑上限参数

-- ADR-107：平台槽位挂 oa_phone；货位 shelf_code；绑定日志；企微换绑上限参数

ALTER TABLE oa_phone
    ADD COLUMN shelf_code VARCHAR(32) NULL COMMENT '货位，租户内唯一' AFTER device_number;

CREATE UNIQUE INDEX uk_oa_phone_shelf ON oa_phone (tenant_id, shelf_code, deleted);

-- 从 legacy 整机台账回填货位
UPDATE oa_phone p
    INNER JOIN oa_slot_device sd ON sd.phone_id = p.id AND sd.tenant_id = p.tenant_id AND sd.deleted = 0
SET p.shelf_code = sd.shelf_code
WHERE p.shelf_code IS NULL AND p.deleted = 0;

ALTER TABLE oa_phone_platform_slot
    ADD COLUMN phone_id BIGINT NULL COMMENT '手机 oa_phone.id' AFTER tenant_id;

UPDATE oa_phone_platform_slot s
    INNER JOIN oa_slot_device sd ON sd.id = s.slot_device_id AND sd.tenant_id = s.tenant_id AND sd.deleted = 0
SET s.phone_id = sd.phone_id
WHERE s.phone_id IS NULL AND sd.phone_id IS NOT NULL;

ALTER TABLE oa_phone_platform_slot
    MODIFY COLUMN slot_device_id BIGINT NULL COMMENT '已废弃，见 ADR-107';

ALTER TABLE oa_phone_platform_slot DROP INDEX uk_slot_device_platform;

CREATE UNIQUE INDEX uk_oa_phone_platform_slot_phone
    ON oa_phone_platform_slot (tenant_id, phone_id, platform_type, deleted);

UPDATE oa_phone_platform_slot SET deleted = 1, updater = 'flyway-v239'
WHERE phone_id IS NULL AND deleted = 0;

ALTER TABLE oa_phone_platform_slot
    MODIFY COLUMN phone_id BIGINT NOT NULL COMMENT '手机 oa_phone.id';

CREATE TABLE IF NOT EXISTS oa_phone_slot_bind_log (
    id                      BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '绑定日志ID',
    tenant_id               BIGINT       NOT NULL COMMENT '租户ID',
    phone_id                BIGINT       NOT NULL COMMENT '手机ID',
    platform_type           VARCHAR(32)  NOT NULL COMMENT 'dict_platform_slot_type',
    action                  VARCHAR(16)  NOT NULL COMMENT 'BIND/UNBIND/REBIND',
    old_internal_account_id BIGINT       NULL,
    old_personal_wechat_id  BIGINT       NULL,
    old_wework_employee_id  BIGINT       NULL,
    new_internal_account_id BIGINT       NULL,
    new_personal_wechat_id  BIGINT       NULL,
    new_wework_employee_id  BIGINT       NULL,
    operator_user_id        BIGINT       NULL COMMENT '操作人 system_users.id',
    reason                  VARCHAR(512) NULL,
    creator                 VARCHAR(64)  DEFAULT 'system',
    create_time             TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updater                 VARCHAR(64)  DEFAULT 'system',
    update_time             TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted                 SMALLINT     NOT NULL DEFAULT 0,
    KEY idx_phone_slot_bind_log_phone (tenant_id, phone_id, create_time),
    KEY idx_phone_slot_bind_log_platform (tenant_id, platform_type, create_time)
) COMMENT='手机平台槽位绑定日志';

INSERT INTO sys_param (tenant_id, param_name, param_key, param_value, param_type, category, remark, creator, updater)
SELECT 1, '企微槽位换绑上限', 'ops.phone.slot.wework_rebind_max', '3', 'NUMBER', 'OPS',
       'ADR-107 企微槽位换绑次数上限（含换号）；达到上限后禁止再绑定/换绑', 'flyway-v239', 'flyway-v239'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM sys_param WHERE tenant_id = 1 AND param_key = 'ops.phone.slot.wework_rebind_max' AND deleted = 0
);


-- ============================================================================
-- V240 — personal asset cost claim
-- ============================================================================

-- 个微/企微：成本主体类型 + 领用流水（对齐 ADR-103/104 平台账号模式）

-- 个微/企微：成本主体类型 + 领用流水（对齐 ADR-103/104 平台账号模式）

ALTER TABLE oa_account_cost
    ADD COLUMN cost_subject_type VARCHAR(32) NOT NULL DEFAULT 'PLATFORM_ACCOUNT'
        COMMENT 'PLATFORM_ACCOUNT|PERSONAL_WECHAT|WEWORK_EMPLOYEE' AFTER account_id;

CREATE INDEX idx_oa_account_cost_subject ON oa_account_cost (tenant_id, cost_subject_type, account_id);

CREATE TABLE IF NOT EXISTS oa_personal_asset_claim_log (
    id                      BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '记录ID',
    tenant_id               BIGINT       NOT NULL COMMENT '租户ID',
    subject_type            VARCHAR(32)  NOT NULL COMMENT 'PERSONAL_WECHAT|WEWORK_EMPLOYEE',
    subject_id              BIGINT       NOT NULL COMMENT '个微/企微员工主键',
    claimant_user_id        BIGINT       NOT NULL COMMENT '领用人 Football system_users.id',
    from_manager_user_id    BIGINT       NULL COMMENT '领用前管理人',
    status                  VARCHAR(16)  NOT NULL COMMENT 'ACTIVE|RETURNED',
    claimed_at              TIMESTAMP    NOT NULL COMMENT '领用时间',
    returned_at             TIMESTAMP    NULL COMMENT '归还时间',
    remark                  VARCHAR(512) NULL COMMENT '备注',
    creator                 VARCHAR(64)  DEFAULT 'system' COMMENT '操作人',
    create_time             TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updater                 VARCHAR(64)  DEFAULT 'system',
    update_time             TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted                 SMALLINT     NOT NULL DEFAULT 0,
    active_unique_key       VARCHAR(96) GENERATED ALWAYS AS (
        CASE WHEN status = 'ACTIVE' AND deleted = 0 THEN CONCAT(subject_type, ':', subject_id) ELSE NULL END
    ) STORED COMMENT '进行中领用唯一槽位',
    UNIQUE KEY uk_personal_asset_claim_active (tenant_id, active_unique_key),
    KEY idx_personal_asset_claim_subject (tenant_id, subject_type, subject_id, create_time),
    KEY idx_personal_asset_claim_claimant (tenant_id, claimant_user_id)
) COMMENT='个微/企微领用记录';


-- ============================================================================
-- V241 — oa account seller wechat name
-- ============================================================================

-- ADR-108：抖音/快手收号台账 — 卖家微信名称（手动填写）；采购价 SSOT 仍为 oa_account_cost(PURCHASE)

-- ADR-108：抖音/快手收号台账 — 卖家微信名称（手动填写）；采购价 SSOT 仍为 oa_account_cost(PURCHASE)

ALTER TABLE oa_account
    ADD COLUMN seller_wechat_name VARCHAR(128) NULL COMMENT '卖家微信名称（抖快收号台账手动填写）' AFTER live_status;


-- ============================================================================
-- V242 — dict platform slot official account
-- No shenyu-ops DDL (system-only migration)
-- ============================================================================


-- ============================================================================
-- V243 — oa account blue phone purchase screenshot
-- ============================================================================

-- ADR-108：抖快收号台账 — 接蓝改号手机 + 采购截图 key

-- ADR-108：抖快收号台账 — 接蓝改号手机 + 采购截图 key

ALTER TABLE oa_account
    ADD COLUMN blue_change_phone_id BIGINT NULL COMMENT '接蓝改号关联手机 oa_phone.id' AFTER seller_wechat_name,
    ADD COLUMN purchase_screenshot_key VARCHAR(512) NULL COMMENT '收号采购截图 infra file key' AFTER blue_change_phone_id;


-- ============================================================================
-- V244 — dict cost type follow up nurturing
-- ============================================================================

-- dict_cost_type：过程成本新增 后续费用、养号成本（采购 PURCHASE 仍在字典中供采购区/回显）

-- dict_cost_type：过程成本新增 后续费用、养号成本（采购 PURCHASE 仍在字典中供采购区/回显）

SET @next_data_id = (SELECT COALESCE(MAX(id), 0) FROM sys_dict_data);

INSERT INTO sys_dict_data (id, dict_type, label, dict_value, sort, status) VALUES
(@next_data_id + 1, 'dict_cost_type', '后续费用', 'FOLLOW_UP', 4, 'ENABLED'),
(@next_data_id + 2, 'dict_cost_type', '养号成本', 'ACCOUNT_NURTURING', 5, 'ENABLED')
ON DUPLICATE KEY UPDATE label = VALUES(label), sort = VALUES(sort), status = VALUES(status);


-- ============================================================================
-- V245 — dict account status platform values
-- ============================================================================

-- ADR-109：dict_account_status 平台账号运营状态（oa_account.status；非 shortVideoStatus/liveStatus 原文）
-- 策略：软增新值；保留历史项并写 remark 映射，不物理删除
-- ----- shenyu-sys（与 V242 同源 · 联调 Flyway） -----

-- ----- ops 本地 sys_dict（H2 / V7 镜像） -----
INSERT INTO sys_dict_data (dict_type, label, dict_value, sort, status) VALUES
('dict_account_status', '限流', 'RATE_LIMIT', 2, 'ENABLED'),
('dict_account_status', '冷却', 'COOLING', 3, 'ENABLED'),
('dict_account_status', '已弃用', 'DEPRECATED', 4, 'ENABLED'),
('dict_account_status', '封1天', 'BAN_1D', 5, 'ENABLED'),
('dict_account_status', '封3天', 'BAN_3D', 6, 'ENABLED'),
('dict_account_status', '封7天', 'BAN_7D', 7, 'ENABLED'),
('dict_account_status', '封15天', 'BAN_15D', 8, 'ENABLED'),
('dict_account_status', '封30天', 'BAN_30D', 9, 'ENABLED'),
('dict_account_status', '封3年', 'BAN_3Y', 10, 'ENABLED'),
('dict_account_status', '永封', 'BAN_FOREVER', 11, 'ENABLED')
ON DUPLICATE KEY UPDATE label = VALUES(label), sort = VALUES(sort), status = VALUES(status);

UPDATE sys_dict_data SET sort = 98
WHERE dict_type = 'dict_account_status' AND dict_value = 'DISABLED';


-- ============================================================================
-- V246 — asset trace analysis menu sort last
-- No shenyu-ops DDL (system-only migration)
-- ============================================================================


-- ============================================================================
-- V247 — oa miniprogram
-- ============================================================================

-- ADR-110：微信小程序管理台账（仅 shenyu-ops；状态/环境复用 dict_website_*，字典不重复 seed）

-- ADR-110：微信小程序管理台账（仅 shenyu-ops；状态/环境复用 dict_website_*，字典不重复 seed）

CREATE TABLE IF NOT EXISTS oa_miniprogram (
    id              BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '小程序台账ID',
    tenant_id       BIGINT       NOT NULL COMMENT '租户ID',
    company_id      BIGINT       NOT NULL COMMENT '所属公司 oa_company.id',
    realname_id     BIGINT       NULL COMMENT '管理员实名人 oa_realname.id',
    phone_id        BIGINT       NULL COMMENT '管理员手机 oa_phone.id',
    account_id      BIGINT       NULL COMMENT '可选绑定平台账号 oa_account.id',
    name            VARCHAR(128) NOT NULL COMMENT '小程序名称',
    app_id          VARCHAR(32)  NOT NULL COMMENT '微信 AppID',
    env             VARCHAR(32)  NULL COMMENT '环境 dict_website_env',
    status          VARCHAR(32)  NOT NULL DEFAULT 'IN_USE' COMMENT '状态 dict_website_status',
    remark          VARCHAR(512) NULL COMMENT '备注',
    creator         VARCHAR(64)  DEFAULT 'system' COMMENT '创建人',
    create_time     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updater         VARCHAR(64)  DEFAULT 'system' COMMENT '更新人',
    update_time     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted         SMALLINT     NOT NULL DEFAULT 0 COMMENT '逻辑删除',
    UNIQUE KEY uk_oa_miniprogram_tenant_app (tenant_id, app_id),
    KEY idx_oa_miniprogram_tenant (tenant_id),
    KEY idx_oa_miniprogram_company (tenant_id, company_id),
    KEY idx_oa_miniprogram_account (tenant_id, account_id)
) COMMENT='微信小程序资产台账';


-- ============================================================================
-- V248 — ops miniprogram menu
-- No shenyu-ops DDL (system-only migration)
-- ============================================================================


-- ============================================================================
-- V249 — ops menu icons
-- No shenyu-ops DDL (system-only migration)
-- ============================================================================
