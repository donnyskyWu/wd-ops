-- ADR-107：隐藏「设备槽位台账」菜单（日常入口改为手机管理·平台槽位）
UPDATE system_menu
SET visible = b'0', updater = 'patch-v239', update_time = NOW()
WHERE id = 6464 AND deleted = b'0';