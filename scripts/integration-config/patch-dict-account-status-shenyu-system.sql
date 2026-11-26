-- ADR-109：dict_account_status 平台账号运营状态（oa_account.status）
-- 非抖快 shortVideoStatus/liveStatus 原文字段。幂等软增；不删旧值。
-- 用法：mysql -h <host> -u <user> -p < scripts/integration-config/patch-dict-account-status-shenyu-system.sql
-- 执行后重新登录以刷新字典缓存；ops-server 字典校验走 shenyu-system Feign。

SET NAMES utf8mb4;

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '限流', 'RATE_LIMIT', 'dict_account_status', 0, 'warning', '', NULL, 'patch-v245-system', NOW(), 'patch-v245-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_account_status' AND sd.value = 'RATE_LIMIT' AND sd.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '冷却', 'COOLING', 'dict_account_status', 0, 'warning', '', NULL, 'patch-v245-system', NOW(), 'patch-v245-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_account_status' AND sd.value = 'COOLING' AND sd.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 4, '已弃用', 'DEPRECATED', 'dict_account_status', 0, 'info', '', NULL, 'patch-v245-system', NOW(), 'patch-v245-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_account_status' AND sd.value = 'DEPRECATED' AND sd.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 5, '封1天', 'BAN_1D', 'dict_account_status', 0, 'danger', '', NULL, 'patch-v245-system', NOW(), 'patch-v245-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_account_status' AND sd.value = 'BAN_1D' AND sd.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 6, '封3天', 'BAN_3D', 'dict_account_status', 0, 'danger', '', NULL, 'patch-v245-system', NOW(), 'patch-v245-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_account_status' AND sd.value = 'BAN_3D' AND sd.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 7, '封7天', 'BAN_7D', 'dict_account_status', 0, 'danger', '', NULL, 'patch-v245-system', NOW(), 'patch-v245-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_account_status' AND sd.value = 'BAN_7D' AND sd.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 8, '封15天', 'BAN_15D', 'dict_account_status', 0, 'danger', '', NULL, 'patch-v245-system', NOW(), 'patch-v245-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_account_status' AND sd.value = 'BAN_15D' AND sd.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 9, '封30天', 'BAN_30D', 'dict_account_status', 0, 'danger', '', NULL, 'patch-v245-system', NOW(), 'patch-v245-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_account_status' AND sd.value = 'BAN_30D' AND sd.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 10, '封3年', 'BAN_3Y', 'dict_account_status', 0, 'danger', '', NULL, 'patch-v245-system', NOW(), 'patch-v245-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_account_status' AND sd.value = 'BAN_3Y' AND sd.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 11, '永封', 'BAN_FOREVER', 'dict_account_status', 0, 'danger', '', NULL, 'patch-v245-system', NOW(), 'patch-v245-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_account_status' AND sd.value = 'BAN_FOREVER' AND sd.deleted = b'0'
);

UPDATE `shenyu-system`.system_dict_data
SET remark = 'legacy-map:DISABLED→DEPRECATED', sort = 98, updater = 'patch-v245-system', update_time = NOW()
WHERE dict_type = 'dict_account_status' AND value = 'DISABLED' AND deleted = b'0';

UPDATE `shenyu-system`.system_dict_data
SET remark = 'legacy-map:ABNORMAL→RATE_LIMIT', updater = 'patch-v245-system', update_time = NOW()
WHERE dict_type = 'dict_account_status' AND value = 'ABNORMAL' AND deleted = b'0'
  AND (remark IS NULL OR remark = '');

UPDATE `shenyu-system`.system_dict_data
SET remark = 'legacy-map:BANNED→BAN_FOREVER', updater = 'patch-v245-system', update_time = NOW()
WHERE dict_type = 'dict_account_status' AND value = 'BANNED' AND deleted = b'0'
  AND (remark IS NULL OR remark = '');

UPDATE `shenyu-system`.system_dict_data
SET remark = 'legacy-map:CANCELLED→DEPRECATED', updater = 'patch-v245-system', update_time = NOW()
WHERE dict_type = 'dict_account_status' AND value = 'CANCELLED' AND deleted = b'0'
  AND (remark IS NULL OR remark = '');