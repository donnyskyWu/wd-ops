# SLICES-VA-MAINT — 虚拟资产维护管理

> **版本**：v1.0 | 2026-08-28  
> **总切片**：7 片 | **预估**：43.5 人日

---

## 1. 切片总览

| Slice | 目标 | FR | 依赖 | 人日 |
|-------|------|-----|------|------|
| S-VA-M-01 | 档案字段补全 | FR-VA-M-001 | - | 8.0 |
| S-VA-M-02 | M5 采购 SSOT | FR-VA-M-002 | S-VA-M-01 | 2.5 |
| S-VA-M-03 | 风险事件 | FR-VA-M-003 | S-VA-M-01 | 4.0 |
| S-VA-M-04 | 领用交接 | FR-VA-M-004 | S-VA-M-01 | 7.0 |
| S-VA-M-05 | 证件存档 | FR-VA-M-005 | S-VA-M-02 | 5.0 |
| S-VA-M-06 | 阿里云 OCR | FR-VA-M-006 | S-VA-M-05 | 6.0 |
| S-VA-M-07 | 资产预警 | FR-VA-M-007 | S-VA-M-01,04 | 7.0 |

---

## 2. S-VA-M-01 档案字段

**Flyway**：V186a–e  
**后端**：扩展 SimCard/Company/Account DO+Service+校验 warnings  
**前端**：三页表单扩展  
**IT**：`VaMaintS01FieldsIT` — AC-VA-M-001-1~4  
**DoD**：CHECKLIST §2.1 100%

---

## 3. S-VA-M-02 采购 SSOT

**Flyway**：V186d handler_user_id  
**后端**：PURCHASE 唯一校验 1510；purchase-summary API  
**前端**：成本弹窗 + 账号详情只读 Tab  
**IT**：`VaMaintS02PurchaseIT` — AC-VA-M-002-1~3

---

## 4. S-VA-M-03 风险事件

**Flyway**：V187 + dict  
**后端**：AccountRiskEventController  
**前端**：账号详情 Tab  
**IT**：`VaMaintS03RiskIT`

---

## 5. S-VA-M-04 领用交接

**Flyway**：V188 + dict + menu 6160  
**后端**：AssetCustodyController + activate 副作用  
**前端**：列表 + 表单 + 历史 Tab  
**IT**：`VaMaintS04CustodyIT` — 状态机全路径

---

## 6. S-VA-M-05 证件存档

**Flyway**：V189 + dict  
**后端**：DocumentArchiveController  
**前端**：各详情 Tab 附件  
**IT**：`VaMaintS05ArchiveIT`

---

## 7. S-VA-M-06 OCR

**Flyway**：V193 sys_param  
**后端**：OcrController + AliyunClient  
**前端**：OcrConfirmDialog + 实名人/公司入口  
**IT**：`VaMaintS06OcrIT`（Mock OCR + 真密钥可选）

---

## 8. S-VA-M-07 资产预警

**Flyway**：V190–191 + menu 6161–6162  
**后端**：Rule/Log Controller + AssetAlertScanJob  
**前端**：规则页 + 日志页  
**集成**：NotificationService 钉钉  
**IT**：`VaMaintS07AlertIT`

---

## 9. 依赖图

```mermaid
graph TD
    M01[S-VA-M-01] --> M02[S-VA-M-02]
    M01 --> M03[S-VA-M-03]
    M01 --> M04[S-VA-M-04]
    M02 --> M05[S-VA-M-05]
    M05 --> M06[S-VA-M-06]
    M01 --> M07[S-VA-M-07]
    M04 --> M07
```
