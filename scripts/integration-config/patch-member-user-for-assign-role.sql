-- shenyu-member.member_user columns required by MemberUserDO / assign-user-role sync path.
-- Idempotent: skips when column already exists (MySQL 8+ uses IF NOT EXISTS on ADD COLUMN where supported;
-- here we use procedure-style checks for compatibility).

USE `shenyu-member`;

SET @db = DATABASE();

-- article_tags
SET @sql = IF(
  (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=@db AND table_name='member_user' AND column_name='article_tags') = 0,
  'ALTER TABLE member_user ADD COLUMN article_tags varchar(512) DEFAULT NULL COMMENT ''支付成功的方案标签（逗号分隔）'' AFTER status',
  'SELECT ''article_tags exists'' AS info'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = IF(
  (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=@db AND table_name='member_user' AND column_name='login_device_type') = 0,
  'ALTER TABLE member_user ADD COLUMN login_device_type varchar(32) DEFAULT NULL COMMENT ''登录设备类型'' AFTER last_login_time',
  'SELECT ''login_device_type exists'' AS info'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = IF(
  (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=@db AND table_name='member_user' AND column_name='im_login_time') = 0,
  'ALTER TABLE member_user ADD COLUMN im_login_time datetime DEFAULT NULL COMMENT ''IM登录时间'' AFTER im_online',
  'SELECT ''im_login_time exists'' AS info'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = IF(
  (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=@db AND table_name='member_user' AND column_name='im_logout_time') = 0,
  'ALTER TABLE member_user ADD COLUMN im_logout_time datetime DEFAULT NULL COMMENT ''IM登出时间'' AFTER im_login_time',
  'SELECT ''im_logout_time exists'' AS info'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = IF(
  (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=@db AND table_name='member_user' AND column_name='lead_user_id') = 0,
  'ALTER TABLE member_user ADD COLUMN lead_user_id bigint DEFAULT NULL COMMENT ''引流用户ID'' AFTER referrer_type',
  'SELECT ''lead_user_id exists'' AS info'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = IF(
  (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=@db AND table_name='member_user' AND column_name='lead_user_type') = 0,
  'ALTER TABLE member_user ADD COLUMN lead_user_type int DEFAULT NULL COMMENT ''引流用户类型'' AFTER lead_user_id',
  'SELECT ''lead_user_type exists'' AS info'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = IF(
  (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=@db AND table_name='member_user' AND column_name='wecom_link_id') = 0,
  'ALTER TABLE member_user ADD COLUMN wecom_link_id bigint DEFAULT NULL COMMENT ''企微获客链接Id'' AFTER lead_user_type',
  'SELECT ''wecom_link_id exists'' AS info'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = IF(
  (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=@db AND table_name='member_user' AND column_name='app_promoter_type') = 0,
  'ALTER TABLE member_user ADD COLUMN app_promoter_type int DEFAULT NULL COMMENT ''APP推广人类型'' AFTER wecom_link_id',
  'SELECT ''app_promoter_type exists'' AS info'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = IF(
  (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=@db AND table_name='member_user' AND column_name='app_promoter_id') = 0,
  'ALTER TABLE member_user ADD COLUMN app_promoter_id bigint DEFAULT NULL COMMENT ''APP推广人ID'' AFTER app_promoter_type',
  'SELECT ''app_promoter_id exists'' AS info'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = IF(
  (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=@db AND table_name='member_user' AND column_name='register_device_type') = 0,
  'ALTER TABLE member_user ADD COLUMN register_device_type varchar(32) DEFAULT NULL COMMENT ''注册设备类型'' AFTER risk_score',
  'SELECT ''register_device_type exists'' AS info'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;