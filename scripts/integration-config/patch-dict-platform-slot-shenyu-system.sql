-- V233 字典写入 shenyu-sys；前端登录后读 shenyu-system.system_dict_*（simple-list）
-- 槽位状态/类型未镜像时 DictSelect 无选项。幂等补录 ADR-107 七平台 + 槽位状态七值。
-- 用法：mysql -h 127.0.0.1 -u root -proot < scripts/integration-config/patch-dict-platform-slot-shenyu-system.sql
-- 执行后请重新登录以刷新字典缓存。

SET NAMES utf8mb4;

-- dict_platform_slot_type（七平台，含公众号 OFFICIAL_ACCOUNT）
INSERT INTO `shenyu-system`.system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '平台槽位类型', 'dict_platform_slot_type', 0, 'ADR-107 七平台', 'patch-v233-system', NOW(), 'patch-v233-system', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_type st WHERE st.type = 'dict_platform_slot_type' AND st.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '企微', 'WEWORK', 'dict_platform_slot_type', 0, 'default', '', NULL, 'patch-v233-system', NOW(), 'patch-v233-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_platform_slot_type' AND sd.value = 'WEWORK' AND sd.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '个微', 'PERSONAL_WECHAT', 'dict_platform_slot_type', 0, 'default', '', NULL, 'patch-v233-system', NOW(), 'patch-v233-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_platform_slot_type' AND sd.value = 'PERSONAL_WECHAT' AND sd.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '抖音', 'DOUYIN', 'dict_platform_slot_type', 0, 'default', '', NULL, 'patch-v233-system', NOW(), 'patch-v233-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_platform_slot_type' AND sd.value = 'DOUYIN' AND sd.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 4, '快手', 'KUAISHOU', 'dict_platform_slot_type', 0, 'default', '', NULL, 'patch-v233-system', NOW(), 'patch-v233-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_platform_slot_type' AND sd.value = 'KUAISHOU' AND sd.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 5, '公众号', 'OFFICIAL_ACCOUNT', 'dict_platform_slot_type', 0, 'default', '', NULL, 'patch-v233-system', NOW(), 'patch-v233-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_platform_slot_type' AND sd.value = 'OFFICIAL_ACCOUNT' AND sd.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 6, '服务号', 'SERVICE_ACCOUNT', 'dict_platform_slot_type', 0, 'default', '', NULL, 'patch-v233-system', NOW(), 'patch-v233-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_platform_slot_type' AND sd.value = 'SERVICE_ACCOUNT' AND sd.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 7, '视频号', 'CHANNEL', 'dict_platform_slot_type', 0, 'default', '', NULL, 'patch-v233-system', NOW(), 'patch-v233-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_platform_slot_type' AND sd.value = 'CHANNEL' AND sd.deleted = b'0'
);

-- dict_platform_slot_status
INSERT INTO `shenyu-system`.system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '平台槽位状态', 'dict_platform_slot_status', 0, 'ADR-100', 'patch-v233-system', NOW(), 'patch-v233-system', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_type st WHERE st.type = 'dict_platform_slot_status' AND st.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '未开通', 'NOT_OPENED', 'dict_platform_slot_status', 0, 'default', '', NULL, 'patch-v233-system', NOW(), 'patch-v233-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_platform_slot_status' AND sd.value = 'NOT_OPENED' AND sd.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '空闲', 'IDLE', 'dict_platform_slot_status', 0, 'default', '', NULL, 'patch-v233-system', NOW(), 'patch-v233-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_platform_slot_status' AND sd.value = 'IDLE' AND sd.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '使用中', 'IN_USE', 'dict_platform_slot_status', 0, 'default', '', NULL, 'patch-v233-system', NOW(), 'patch-v233-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_platform_slot_status' AND sd.value = 'IN_USE' AND sd.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 4, '限流', 'THROTTLED', 'dict_platform_slot_status', 0, 'default', '', NULL, 'patch-v233-system', NOW(), 'patch-v233-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_platform_slot_status' AND sd.value = 'THROTTLED' AND sd.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 5, '冷却', 'COOLDOWN', 'dict_platform_slot_status', 0, 'default', '', NULL, 'patch-v233-system', NOW(), 'patch-v233-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_platform_slot_status' AND sd.value = 'COOLDOWN' AND sd.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 6, '已封', 'BANNED', 'dict_platform_slot_status', 0, 'default', '', NULL, 'patch-v233-system', NOW(), 'patch-v233-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_platform_slot_status' AND sd.value = 'BANNED' AND sd.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 7, '已弃用', 'DEPRECATED', 'dict_platform_slot_status', 0, 'default', '', NULL, 'patch-v233-system', NOW(), 'patch-v233-system', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_platform_slot_status' AND sd.value = 'DEPRECATED' AND sd.deleted = b'0'
);