-- ADR-107：手机槽位 UI 仅三态；扩展槽位态标记 deprecated（不删行、不改 value）
-- 用法：mysql -h 127.0.0.1 -u root -proot < scripts/integration-config/patch-dict-platform-slot-status-deprecate-legacy-shenyu-system.sql

USE `shenyu-system`;

UPDATE system_dict_data sd
SET sd.remark = TRIM(CONCAT(IFNULL(sd.remark, ''), ' [deprecated-ADR-107-phone-slot-UI]')),
    sd.updater = 'patch-slot-3state',
    sd.update_time = NOW()
WHERE sd.dict_type = 'dict_platform_slot_status'
  AND sd.deleted = b'0'
  AND sd.value IN ('THROTTLED', 'COOLDOWN', 'BANNED', 'DEPRECATED')
  AND (sd.remark IS NULL OR sd.remark NOT LIKE '%deprecated-ADR-107-phone-slot-UI%');