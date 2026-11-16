# TESTCASES-VA-REPORT — 虚拟资产查询报表

> **版本**：v1.0 | 2026-08-28

---

## 1. 账号穿透（FR-VA-R-001）

### TC-VA-R-001-01 全景非空

- **Given** seed 账号绑实名人+SIM+PURCHASE+custody
- **When** GET account/{id}/panorama
- **Then** purchase/custody/risk 块非 null

### TC-VA-R-001-02 性能

- **When** 500 账号租户 panorama
- **Then** P95 &lt; 2s

### TC-VA-R-001-03 IP 组权限

- **Given** 组长仅本组
- **When** 查他组 accountId
- **Then** 403 或空

### TC-VA-R-001-04 只读

- **When** POST panorama
- **Then** 405

---

## 2. SIM 穿透（FR-VA-R-002）

### TC-VA-R-002-01 多平台账号

- **Given** 1 SIM 绑 3 account
- **Then** linkedAccounts.size=3

### TC-VA-R-002-02 欠费摘要

- **Given** nextPaymentDate=T+5
- **Then** alerts.pendingCount≥1

---

## 3. 执照穿透（FR-VA-R-003）

### TC-VA-R-003-01 公司账号清单

- **Given** company 下 5 公众号
- **Then** linkedAccounts.size=5

---

## 4. 实名人反向（FR-VA-R-004）

### TC-VA-R-004-01 姓名模糊

- **When** realName=张
- **Then** candidates≤10 或单条 panorama

### TC-VA-R-004-02 身份证精确

- **When** idCard=完整18位
- **Then** 命中 1 人 + 五段列表

### TC-VA-R-004-03 脱敏

- **Given** 数据分析师
- **Then** idCardMasked 中间****

### TC-VA-R-004-04 空结果

- **When** 不存在姓名
- **Then** 空态 code=0 data=null

---

## 5. 导出

### TC-VA-R-005-01 CSV

- **When** export account
- **Then** Content-Type text/csv

---

## 6. P0 合计：14 条
