# CHECKLIST-VA-MAINT — 虚拟资产维护管理

> **版本**：v1.0 | 2026-08-28  
> **关联**：[`SLICES-VA-MAINT-维护管理.md`](./SLICES-VA-MAINT-维护管理.md)

---

## 1. 范围与 FR

- [ ] 7 个 Slice 全部完成
- [ ] FR-VA-M-001 ~ FR-VA-M-007 全部实现
- [ ] ADR-074 ~ ADR-077 已归档
- [ ] Flyway V186–V193 迁移通过

## 2. FR-VA-M-001 档案字段

- [ ] SIM 五字段 + realname_id 冗余
- [ ] SIM 实名人冲突 Warning（不 1502）
- [ ] 公司联系人/年审/保管人
- [ ] 账号 registered/operator/auth/annual/custodian 只读同步
- [ ] 新字典 dict_payment_cycle / dict_annual_review_cycle seed

## 3. FR-VA-M-002 采购 SSOT

- [ ] PURCHASE 唯一 1510
- [ ] handler_user_id UserSelect
- [ ] purchase-summary API
- [ ] 账号详情采购 Tab 只读
- [ ] 账号表无 purchase 冗余字段

## 4. FR-VA-M-003 风险事件

- [ ] CRUD API 完整
- [ ] dict_risk_event_type/status
- [ ] 账号详情 Tab
- [ ] CLOSED 删除权限

## 5. FR-VA-M-004 领用交接

- [ ] custody CRUD + activate/return/cancel
- [ ] 状态机 DRAFT→ACTIVE→RETURNED
- [ ] 无审批节点
- [ ] 历任 history API
- [ ] 菜单 6160 + 权限 seed
- [ ] attachment 单据上传

## 6. FR-VA-M-005 证件存档

- [ ] document_archive CRUD
- [ ] 实名人/公司/领用/M5 挂接
- [ ] dict_doc_type seed

## 7. FR-VA-M-006 OCR

- [ ] Aliyun OCR 身份证/执照
- [ ] OcrConfirmDialog 人工确认
- [ ] sys_param ocr.aliyun.*
- [ ] 失败降级 1513/1514
- [ ] 识别图自动归档

## 8. FR-VA-M-007 资产预警

- [ ] rule CRUD
- [ ] AssetAlertScanJob 日扫
- [ ] 四类推送对象可配
- [ ] 钉钉 + 站内去重
- [ ] 日志 HANDLED/IGNORED
- [ ] 菜单 6161–6162

## 9. 全局规范

- [ ] tenant_id 全表
- [ ] UserSelect/RealNameSelect 强关联
- [ ] @InDict 枚举
- [ ] 敏感字段 AES-256
- [ ] JSON ID 字符串

## 10. 测试

- [ ] TESTCASES-VA-MAINT P0 100%
- [ ] mvn verify 相关 IT 绿
- [ ] 人工抽检 OCR + 钉钉各 1 次
