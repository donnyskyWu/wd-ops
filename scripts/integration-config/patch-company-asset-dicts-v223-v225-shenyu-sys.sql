-- P1 公司资产：V223–V225 字典补齐（idempotent）
-- 目标库：shenyu-system（本地/联调 overlay 与 football-integration-overlay.yml 一致）
-- 背景：Flyway V223–V225 字典段已对齐 shenyu-system；已手工落迁移且当时未进字典的环境用本脚本补。
-- 业务表仍在 shenyu-ops；字典仅在 Football system 库（shenyu-system，非 ops 库）。
-- 用法：mysql -h 127.0.0.1 -u root -proot < patch-company-asset-dicts-v223-v225-shenyu-sys.sql

SET NAMES utf8mb4;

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