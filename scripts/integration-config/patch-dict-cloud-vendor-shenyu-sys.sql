-- 服务器云厂商字典 dict_cloud_vendor（idempotent）
-- 目标库：shenyu-system（与 V235 Flyway 段一致；本地未跑 Flyway 时手工执行）
-- 用法：mysql -h 127.0.0.1 -u root -proot < patch-dict-cloud-vendor-shenyu-sys.sql

SET NAMES utf8mb4;

INSERT INTO `shenyu-system`.system_dict_type (name, type, status, remark, creator, create_time, updater, update_time, deleted)
SELECT '云厂商', 'dict_cloud_vendor', 0, '服务器/云主机供应商', 'patch-v235-dict', NOW(), 'patch-v235-dict', NOW(), b'0'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_type st
    WHERE st.type = 'dict_cloud_vendor' AND st.deleted = b'0'
);

INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 1, '阿里云', 'ALIYUN', 'dict_cloud_vendor', 0, 'default', '', NULL, 'patch-v235-dict', NOW(), 'patch-v235-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_cloud_vendor' AND sd.value = 'ALIYUN' AND sd.deleted = b'0'
);
INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 2, '腾讯云', 'TENCENT', 'dict_cloud_vendor', 0, 'default', '', NULL, 'patch-v235-dict', NOW(), 'patch-v235-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_cloud_vendor' AND sd.value = 'TENCENT' AND sd.deleted = b'0'
);
INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 3, '华为云', 'HUAWEI', 'dict_cloud_vendor', 0, 'default', '', NULL, 'patch-v235-dict', NOW(), 'patch-v235-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_cloud_vendor' AND sd.value = 'HUAWEI' AND sd.deleted = b'0'
);
INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 4, 'AWS', 'AWS', 'dict_cloud_vendor', 0, 'default', '', NULL, 'patch-v235-dict', NOW(), 'patch-v235-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_cloud_vendor' AND sd.value = 'AWS' AND sd.deleted = b'0'
);
INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 5, '微软 Azure', 'AZURE', 'dict_cloud_vendor', 0, 'default', '', NULL, 'patch-v235-dict', NOW(), 'patch-v235-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_cloud_vendor' AND sd.value = 'AZURE' AND sd.deleted = b'0'
);
INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 6, '百度云', 'BAIDU', 'dict_cloud_vendor', 0, 'default', '', NULL, 'patch-v235-dict', NOW(), 'patch-v235-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_cloud_vendor' AND sd.value = 'BAIDU' AND sd.deleted = b'0'
);
INSERT INTO `shenyu-system`.system_dict_data (sort, label, value, dict_type, status, color_type, css_class, remark, creator, create_time, updater, update_time, deleted)
SELECT 99, '其他', 'OTHER', 'dict_cloud_vendor', 0, 'default', '', NULL, 'patch-v235-dict', NOW(), 'patch-v235-dict', NOW(), b'0'
FROM DUAL WHERE NOT EXISTS (
    SELECT 1 FROM `shenyu-system`.system_dict_data sd
    WHERE sd.dict_type = 'dict_cloud_vendor' AND sd.value = 'OTHER' AND sd.deleted = b'0'
);