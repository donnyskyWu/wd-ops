# STATE-VA — 虚拟资产维护管理状态机

> **版本**：v1.0 | 2026-08-28  
> **关联 PRD**：[`PRD-VA-MAINT-维护管理.md`](../product/PRD-VA-MAINT-维护管理.md)

---

## 1. 资产领用单 `oa_asset_custody`

### 1.1 状态（dict_custody_status）

| 状态 | value | 含义 |
|------|-------|------|
| 草稿 | DRAFT | 可编辑，未生效 |
| 生效中 | ACTIVE | 当前责任绑定 |
| 已归还 | RETURNED | 历史归档 |
| 已作废 | CANCELLED | 草稿作废 |

### 1.2 状态机

```mermaid
stateDiagram-v2
    [*] --> DRAFT: create
    DRAFT --> ACTIVE: activate
    DRAFT --> CANCELLED: cancel
    ACTIVE --> RETURNED: return / handover_close
    RETURNED --> [*]
    CANCELLED --> [*]
```

### 1.3 转移表

| From | To | 动作 | 副作用 |
|------|-----|------|--------|
| DRAFT | ACTIVE | POST activate | 写资产 custodian 快照；同资产其他 ACTIVE→RETURNED |
| DRAFT | CANCELLED | POST cancel | 无 |
| ACTIVE | RETURNED | POST return 或 HANDOVER 新单 activate | 清空/更新 custodian |
| ACTIVE | ACTIVE | HANDOVER | 旧单 RETURNED，新单 ACTIVE |

### 1.4 非法转移 → 1511

- RETURNED/CANCELLED 任意写操作
- DRAFT 以外 update assetId/toUserId

---

## 2. 风险事件 `oa_account_risk_event`

| From | To | 条件 |
|------|-----|------|
| OPEN | CLOSED | 手动关闭 |
| CLOSED | OPEN | 管理员重新打开 |

删除：仅 OPEN 或 admin 角色。

---

## 3. 资产预警日志 `oa_asset_alert_log`

| 状态 | 说明 |
|------|------|
| PENDING | 待处理 |
| HANDLED | 已处理 |
| IGNORED | 已忽略 |

PENDING → HANDLED | IGNORED（不可逆）

---

## 4. 与账号 status 联动（可选 P1）

账号 status→BANNED 时：

- **建议**自动创建 OPEN 的 risk_event(type=BAN)，不强制（Spec P1 可选 AC）

---

## 5. SIM 实名人一致性（ADR-074）

| 场景 | 行为 |
|------|------|
| SIM.realname ≠ account.realname | Warning REALNAME_MISMATCH |
| SSOT | account.realname_id |
| 报表穿透 | 展示两者 + 不一致标记 |
