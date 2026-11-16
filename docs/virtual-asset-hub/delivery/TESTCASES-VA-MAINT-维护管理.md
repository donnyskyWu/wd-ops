# TESTCASES-VA-MAINT — 虚拟资产维护管理

> **版本**：v1.0 | 2026-08-28  
> **P0 必须 100% 通过**

---

## 1. 档案字段（FR-VA-M-001）

### TC-VA-M-001-01 SIM 缴费字段

- **Given** 运营有 simcard:create
- **When** 创建 SIM monthlyRent=59, nextPaymentDate=+30d
- **Then** 列表可筛 30 天内到期

### TC-VA-M-001-02 实名人冗余 Warning

- **Given** 账号 A realname=X，SIM 绑 A
- **When** SIM realname=Y≠X 保存
- **Then** code=0 + warnings REALNAME_MISMATCH

### TC-VA-M-001-03 公司保管人

- **When** 新建公司无 custodianUserId
- **Then** 400 校验失败

---

## 2. 采购 SSOT（FR-VA-M-002）

### TC-VA-M-002-01 唯一 PURCHASE

- **Given** 账号已有 PURCHASE
- **When** 再 create PURCHASE
- **Then** 1510

### TC-VA-M-002-02 详情只读

- **When** GET purchase-summary
- **Then** 与 M5 录入一致

### TC-VA-M-002-03 handler 跨租户

- **When** handlerUserId 他租户
- **Then** 1504

---

## 3. 风险事件（FR-VA-M-003）

### TC-VA-M-003-01 CRUD

- **When** 创建 BAN 事件
- **Then** 账号详情 Tab 可见

### TC-VA-M-003-02 非法 eventType

- **Then** 1503

---

## 4. 领用交接（FR-VA-M-004）

### TC-VA-M-004-01 生效写快照

- **When** activate ASSIGN account→用户 U
- **Then** account.custodianUserId=U

### TC-VA-M-004-02 交接

- **Given** ACTIVE 领用人 U1
- **When** HANDOVER→U2 activate
- **Then** 旧单 RETURNED，新单 ACTIVE，custodian=U2

### TC-VA-M-004-03 非法状态

- **When** RETURNED 单 activate
- **Then** 1511

### TC-VA-M-004-04 无审批

- **When** create→activate
- **Then** 无中间 pending 态

---

## 5. 证件存档（FR-VA-M-005）

### TC-VA-M-005-01 挂接实名人

- **When** upload ID_CARD_FRONT owner=realname
- **Then** 详情 Tab 可见

---

## 6. OCR（FR-VA-M-006）

### TC-VA-M-006-01 身份证识别

- **When** OCR ID_CARD_FRONT + confirm
- **Then** 表单姓名/证号已填

### TC-VA-M-006-02 未配置密钥

- **When** ocr.aliyun 空
- **Then** 1513

### TC-VA-M-006-03 低置信度

- **Given** confidence&lt;0.8
- **Then** 默认不勾选覆盖

---

## 7. 资产预警（FR-VA-M-007）

### TC-VA-M-007-01 触发

- **Given** nextPaymentDate=T+7，规则 advance=7
- **When** Job run
- **Then** alert_log PENDING + 通知

### TC-VA-M-007-02 去重

- **When** 同日重复 Job
- **Then** 不重复通知

### TC-VA-M-007-03 四类对象

- **Given** 规则全开 + fixed-admin 配置
- **Then** recipient 含 keeper+custody+leader+admin

---

## 8. 权限

### TC-VA-M-P01 运营组长

- **When** 非本组 custody create
- **Then** 403 或 1504

---

## 9. P0 计数

| 组 | P0 数 |
|----|-------|
| 001 | 3 |
| 002 | 3 |
| 003 | 2 |
| 004 | 4 |
| 005 | 1 |
| 006 | 3 |
| 007 | 3 |
| 权限 | 1 |
| **合计** | **20** |
