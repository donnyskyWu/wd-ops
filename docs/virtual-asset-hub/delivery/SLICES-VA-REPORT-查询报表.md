# SLICES-VA-REPORT — 虚拟资产查询报表

> **版本**：v1.0 | 2026-08-28  
> **总切片**：4 片 | **预估**：12 人日  
> **前置**：S-VA-M-01 字段落库（报表列依赖）

---

## 1. 切片总览

| Slice | 目标 | FR | 依赖 | 人日 |
|-------|------|-----|------|------|
| S-VA-R-01 | 账号穿透 | FR-VA-R-001 | S-VA-M-01~04 | 4.0 |
| S-VA-R-02 | SIM 穿透 | FR-VA-R-002 | S-VA-M-01 | 2.5 |
| S-VA-R-03 | 执照穿透 | FR-VA-R-003 | S-VA-M-01 | 2.5 |
| S-VA-R-04 | 实名人反向全景 | FR-VA-R-004 | S-VA-M-01,04 + id_card_hash | 3.0 |

---

## 2. S-VA-R-01 账号穿透

**后端**：`AssetReportController.accountPanorama` 聚合服务  
**前端**：P-VA-R-001/002 + Collapse 区块  
**Seed**：`seed-asset-report` 可选  
**IT**：`VaReportS01AccountIT` — P95 &lt; 2s H2  
**菜单**：6170–6171

---

## 3. S-VA-R-02 SIM 穿透

**后端**：扩 linked-accounts + panorama  
**前端**：P-VA-R-003/004  
**IT**：`VaReportS02SimIT`

---

## 4. S-VA-R-03 执照穿透

**后端**：company panorama  
**前端**：P-VA-R-005/006  
**IT**：`VaReportS03CompanyIT`

---

## 5. S-VA-R-04 实名人反向

**Flyway**：V186e id_card_hash（若 M-01 未含则本 Slice 补）  
**后端**：realname panorama + candidates  
**前端**：P-VA-R-007  
**IT**：`VaReportS04RealnameIT` — 姓名/身份证/脱敏

---

## 6. 依赖

```mermaid
graph LR
    M01[S-VA-M-01] --> R01[S-VA-R-01]
    M01 --> R02[S-VA-R-02]
    M01 --> R03[S-VA-R-03]
    M01 --> R04[S-VA-R-04]
    M04[S-VA-M-04] --> R01
    M04 --> R04
```

**建议**：维护线 S-VA-M-07 完成后启动报表线，或 R-02/R-03 与 M-04 并行。
