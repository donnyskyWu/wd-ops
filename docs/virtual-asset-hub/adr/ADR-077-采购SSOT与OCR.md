# ADR-077：采购 SSOT 与阿里云 OCR

| 字段 | 值 |
|------|---|
| 状态 | ✅ Accepted |
| 日期 | 2026-08-28 |

## 背景

客户要求购入价格/采购记录；采购价 SSOT 放 M5 成本表。客户要求身份证/营业执照 OCR。

## 决策 — 采购

1. **唯一写入**：`oa_account_cost` where `cost_type=PURCHASE`
2. **`oa_account` 禁止** purchase_price/purchased_at 等冗余列
3. 每账号 **至多 1 条** PURCHASE → 1510
4. 扩展 `handler_user_id`（采购提交人，UserSelect）
5. 采购凭证 → `oa_document_archive`(PURCHASE_VOUCHER) + `attachment_id` 关联
6. 账号详情 **只读** `GET /finance/cost/purchase-summary`；编辑跳转 M5

## 决策 — OCR

1. **提供商**：阿里云 OCR API（身份证 RecognizeIdcard、营业执照 RecognizeBusinessLicense）
2. **配置**：`sys_param` 前缀 `ocr.aliyun.*`，禁止写进 application.yaml 明文
3. **流程**：上传 → recognize → **用户确认** → 写表单 + 归档 document_archive
4. **失败**：1513/1514，允许手工录入
5. **Out of Scope**：员工/主播合同 OCR

## 安全

- OCR 请求仅传 fileKey，由 OPS 文件服务读 OSS/本地流
- 日志禁止打印 idCard 明文

## 依赖

- M5 AccountCostController 扩展
- 新 OcrController + AliyunOcrClient
