# 虚拟资产中枢 — Spec 文档包

> **版本**：v1.0 | 2026-08-28  
> **状态**：Draft · 待产品/研发 Gate 评审  
> **方法论 SSOT**：[`AI驱动产品开发方法论-产品经理指南.md`](../../AI驱动产品开发方法论-产品经理指南.md)  
> **父 PRD**：[`docs/product/PRD-业务版-v9.1.md`](../product/PRD-业务版-v9.1.md) · [`docs/product/PRD-M4-账号管理.md`](../product/PRD-M4-账号管理.md)

---

## 1. 文档包说明

本目录为**客户虚拟资产需求**的独立 Spec 包，拆为两条交付线：

| 交付线 | 代号 | 说明 |
|--------|------|------|
| **维护管理** | `VA-MAINT` | 档案补全、领用交接、风险台账、证件存档、OCR、资产预警 |
| **查询报表** | `VA-REPORT` | 正向穿透（按账号/手机/执照查）、反向穿透（按实名人查）— **只读聚合，不写主数据** |

**本期 Out of Scope**（已决策）：

- 个微/企微/三方关联 API 实装（维持 ADR-060 stub）
- 领用审批流 / 离职 HR 强制拦截（Phase 2）
- 员工合同/主播合同 OCR（仅存档，不识别）

---

## 2. 目录索引

### L0 业务

| 文档 | 路径 |
|------|------|
| 业务简报 | [`product/BRD-虚拟资产中枢.md`](product/BRD-虚拟资产中枢.md) |

### L1 产品需求

| 文档 | 路径 |
|------|------|
| PRD 维护管理 | [`product/PRD-VA-MAINT-维护管理.md`](product/PRD-VA-MAINT-维护管理.md) |
| PRD 查询报表 | [`product/PRD-VA-REPORT-查询报表.md`](product/PRD-VA-REPORT-查询报表.md) |

### L2 交互

| 文档 | 路径 |
|------|------|
| UX 维护管理 | [`product/UX-VA-MAINT-维护管理.md`](product/UX-VA-MAINT-维护管理.md) |
| UX 查询报表 | [`product/UX-VA-REPORT-查询报表.md`](product/UX-VA-REPORT-查询报表.md) |

### L3 技术

| 文档 | 路径 |
|------|------|
| API 维护管理 | [`engineering/API-VA-MAINT-维护管理.md`](engineering/API-VA-MAINT-维护管理.md) |
| API 查询报表 | [`engineering/API-VA-REPORT-查询报表.md`](engineering/API-VA-REPORT-查询报表.md) |
| 数据模型扩展 | [`engineering/DATA-VA-虚拟资产扩展.md`](engineering/DATA-VA-虚拟资产扩展.md) |
| 状态机 | [`engineering/STATE-VA-维护管理.md`](engineering/STATE-VA-维护管理.md) |

### L4 交付

| 文档 | 路径 |
|------|------|
| 切片 — 维护 | [`delivery/SLICES-VA-MAINT-维护管理.md`](delivery/SLICES-VA-MAINT-维护管理.md) |
| 切片 — 报表 | [`delivery/SLICES-VA-REPORT-查询报表.md`](delivery/SLICES-VA-REPORT-查询报表.md) |
| Checklist — 维护 | [`delivery/CHECKLIST-VA-MAINT-维护管理.md`](delivery/CHECKLIST-VA-MAINT-维护管理.md) |
| Checklist — 报表 | [`delivery/CHECKLIST-VA-REPORT-查询报表.md`](delivery/CHECKLIST-VA-REPORT-查询报表.md) |
| 测试用例 — 维护 | [`delivery/TESTCASES-VA-MAINT-维护管理.md`](delivery/TESTCASES-VA-MAINT-维护管理.md) |
| 测试用例 — 报表 | [`delivery/TESTCASES-VA-REPORT-查询报表.md`](delivery/TESTCASES-VA-REPORT-查询报表.md) |

### 决策记录

| ADR | 路径 |
|-----|------|
| ADR-074 卡级实名人冗余 | [`adr/ADR-074-卡级实名人冗余.md`](adr/ADR-074-卡级实名人冗余.md) |
| ADR-075 资产领用状态机 | [`adr/ADR-075-资产领用状态机.md`](adr/ADR-075-资产领用状态机.md) |
| ADR-076 资产预警路由 | [`adr/ADR-076-资产预警路由.md`](adr/ADR-076-资产预警路由.md) |
| ADR-077 采购 SSOT 与 OCR | [`adr/ADR-077-采购SSOT与OCR.md`](adr/ADR-077-采购SSOT与OCR.md) |

---

## 3. 已锁定产品决策（2026-08-28）

| # | 决策 |
|---|------|
| D1 | `oa_sim_card.realname_id` 允许冗余；`oa_phone` 仍不挂实名人（ADR-011 不变） |
| D2 | 采购价 SSOT = `oa_account_cost`（`cost_type=PURCHASE`），账号表不冗余 |
| D3 | 领用一期仅单据留存，无审批流 |
| D4 | 本期做阿里云 OCR（身份证 + 营业执照） |
| D5 | 个微/企微本期不做 |
| D6 | 预警推送：保管人 + 领用人 + IP 组长 + 固定管理员 |

---

## 4. 开发顺序（Gate 建议）

```
Spec 评审 ✅
  → S-VA-M-01 档案字段
  → S-VA-M-02 采购 SSOT（M5）∥ S-VA-M-03 风险事件
  → S-VA-M-04 领用交接
  → S-VA-M-05 证件存档 → S-VA-M-06 OCR
  → S-VA-M-07 资产预警
  → S-VA-R-01~04 查询报表（依赖 M-01 字段落库）
```

**预估工时**：维护 ~43.5 人日 + 报表 ~12 人日 + Spec ~4 人日 ≈ **60 人日**。

---

## 5. AI 实现引用方式

每 Slice 开发时使用五段式 Prompt（见 `docs/engineering/AI-IMPL-GUIDE.md`），示例：

```
@docs/virtual-asset-hub/product/PRD-VA-MAINT-维护管理.md
@docs/virtual-asset-hub/engineering/API-VA-MAINT-维护管理.md
@docs/virtual-asset-hub/delivery/SLICES-VA-MAINT-维护管理.md §S-VA-M-04
实现 Slice S-VA-M-04，禁止推断 Spec 未写明字段。
```
