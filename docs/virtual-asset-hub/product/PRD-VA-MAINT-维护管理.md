# PRD-VA-MAINT — 虚拟资产维护管理

> **业务域**：M4 扩展 + M5 扩展 + M8 扩展  
> **版本**：v1.0 | 2026-08-28  
> **状态**：Draft  
> **全局规范**：[`docs/engineering/GLOBAL-CONVENTIONS.md`](../../engineering/GLOBAL-CONVENTIONS.md)  
> **关联 BRD**：[`BRD-虚拟资产中枢.md`](./BRD-虚拟资产中枢.md)

---

## 0. 元信息

| 字段 | 值 |
|------|---|
| 模块代号 | VA-MAINT |
| 父模块 | M4 账号管理 · M5 财务管理 · M8 配置管理 |
| 关联 UX | [`UX-VA-MAINT-维护管理.md`](./UX-VA-MAINT-维护管理.md) |
| 关联 API | [`API-VA-MAINT-维护管理.md`](../engineering/API-VA-MAINT-维护管理.md) |
| 关联 STATE | [`STATE-VA-维护管理.md`](../engineering/STATE-VA-维护管理.md) |

---

## 1. 概述

### 1.1 一句话

在现有 M4 主数据之上，补全虚拟资产档案字段、建立领用交接与风险台账、证件云存档 + 阿里云 OCR，并通过 M8/M9 实现资产级自动预警。

### 1.2 术语

| 术语 | 定义 |
|------|------|
| **领用** | 将 PHONE/SIM/ACCOUNT 责任绑定到具体系统用户 |
| **交接** | 领用人变更，产生新 custody 单据，旧单归档 |
| **采购 SSOT** | 账号购入价唯一写入 `oa_account_cost(PURCHASE)` |
| **冗余实名人** | SIM 卡可选 `realname_id`，SSOT 仍在账号 |

---

## 2. 用户与权限

| 能力 \ 角色 | 系统管理员 | 运营管理者 | 运营组长 | 财务 | 数据分析师 |
|------------|-----------|-----------|---------|------|-----------|
| 档案字段维护 | ✅ | ✅ | ❌ | ❌ | ❌ |
| 风险事件 CRUD | ✅ | ✅ | 本组只读 | ❌ | 只读 |
| 领用/交接单据 | ✅ | ✅ | 本组 | ❌ | ❌ |
| 证件存档上传 | ✅ | ✅ | ❌ | ✅（采购凭证） | ❌ |
| OCR 识别 | ✅ | ✅ | ❌ | ❌ | ❌ |
| 资产预警规则 | ✅ | ✅ | ❌ | ❌ | ❌ |
| 预警处理 | ✅ | ✅ | 本组 | ❌ | ❌ |

---

## 3. 范围

### 3.1 In Scope — FR 列表

| FR 编号 | 名称 | 优先级 |
|---------|------|--------|
| FR-VA-M-001 | 档案字段补全（SIM/公司/账号） | P0 |
| FR-VA-M-002 | M5 采购 SSOT 增强 | P0 |
| FR-VA-M-003 | 账号风险事件台账 | P0 |
| FR-VA-M-004 | 资产领用/交接管理 | P0 |
| FR-VA-M-005 | 证件/凭证云存档 | P0 |
| FR-VA-M-006 | 阿里云 OCR（身份证/营业执照） | P0 |
| FR-VA-M-007 | 资产预警引擎 | P0 |

### 3.2 Out of Scope

1. ❌ 个微/企微/三方关联（ADR-060）
2. ❌ 领用审批流、多级审批
3. ❌ 离职 HR 强制拦截
4. ❌ 员工/主播合同 OCR
5. ❌ 正向/反向穿透查询（见 [`PRD-VA-REPORT`](./PRD-VA-REPORT-查询报表.md)）

---

## 4. 功能需求

### FR-VA-M-001 档案字段补全

#### 4.1.1 SIM 卡 `oa_sim_card` 扩展

| 字段 | 控件 | 字典 | 说明 |
|------|------|------|------|
| `realname_id` | `<RealNameSelect />` | 实名人 | **可选冗余**（ADR-074） |
| `activated_at` | `<DatePicker />` | - | 开卡时间 |
| `monthly_rent` | `<InputNumber />` | - | 月租（元） |
| `payment_cycle` | `<DictSelect dict-type="dict_payment_cycle" />` | 字典 | 缴费周期 |
| `next_payment_date` | `<DatePicker />` | - | 下次缴费日 |

**BR-VA-M-001**：若 SIM 绑定账号且 `realname_id` 与账号不一致 → 保存成功 + 返回 `warnings[]`（code=`REALNAME_MISMATCH`），**不 1502**。

#### 4.1.2 公司 `oa_company` 扩展

| 字段 | 控件 | 说明 |
|------|------|------|
| `contact_name` | `<Input />` | 联系人 |
| `contact_phone_encrypted` | `<Input />` | 联系电话 AES-256 |
| `annual_review_cycle` | `<DictSelect dict-type="dict_annual_review_cycle" />` | 年审周期 |
| `next_annual_review_date` | `<DatePicker />` | 下次年审日 |
| `custodian_user_id` | `<UserSelect />` | 保管责任人 |

#### 4.1.3 平台账号 `oa_account` 扩展

| 字段 | 控件 | 说明 |
|------|------|------|
| `registered_at` | `<DatePicker />` | 平台注册时间 |
| `operator_user_id` | `<UserSelect />` | 运营人员 |
| `auth_expiry_time` | `<DateTimePicker />` | 授权到期（通用） |
| `annual_review_date` | `<DatePicker />` | 年审到期 |
| `custodian_user_id` | `<UserSelect />` | 当前领用人快照（与 custody 同步） |

**禁止**：在 `oa_account` 增加 `purchase_price` 等采购字段（ADR-077）。

#### 4.1.4 验收标准

**AC-VA-M-001-1**：SIM 新增 `next_payment_date`，列表可筛选 30 天内到期。  
**AC-VA-M-001-2**：SIM 选实名人与账号实名人冲突 → 保存成功 + 前端 Warning。  
**AC-VA-M-001-3**：公司 `custodian_user_id` 必填（新建时）。  
**AC-VA-M-001-4**：账号 `operator_user_id` 使用 UserSelect，禁止手输 ID。

---

### FR-VA-M-002 M5 采购 SSOT 增强

#### 4.2.1 描述

账号购入价、采购时间、采购提交人、采购凭证 **唯一维护入口** 为 M5 账号成本。

#### 4.2.2 规则

- **BR-VA-M-002-1**：每账号至多 **1 条** `cost_type=PURCHASE`；第二条 create → **1502**
- **BR-VA-M-002-2**：PURCHASE 扩展 `handler_user_id`（采购提交人，UserSelect 强关联）
- **BR-VA-M-002-3**：`attachment_id` 关联 `oa_document_archive`（doc_type=PURCHASE_VOUCHER）
- **BR-VA-M-002-4**：平台账号详情 Tab「采购信息」**只读**调用 `/finance/cost/summary?accountId=`；编辑跳转 M5 成本弹窗

#### 4.2.3 验收标准

**AC-VA-M-002-1**：创建 PURCHASE 5000 元 → 账号详情展示 5000。  
**AC-VA-M-002-2**：同账号第二条 PURCHASE → 1502。  
**AC-VA-M-002-3**：`handler_user_id` 跨租户 → 1504。

---

### FR-VA-M-003 账号风险事件台账

#### 4.3.1 数据项 `oa_account_risk_event`

| 字段 | 控件 | 字典 |
|------|------|------|
| `account_id` | 上下文 | AccountSelect |
| `event_type` | `<DictSelect dict-type="dict_risk_event_type" />` | BAN/VIOLATION/RISK_TAG |
| `event_time` | `<DateTimePicker />` | - |
| `description` | `<Input type="textarea" />` | - |
| `platform_ref` | `<Input />` | 平台单号/链接 |
| `handler_user_id` | `<UserSelect />` | 处理人 |
| `status` | `<DictSelect dict-type="dict_risk_event_status" />` | OPEN/CLOSED |
| `attachment_keys` | `<ImageUpload multiple />` | - |

#### 4.3.2 验收标准

**AC-VA-M-003-1**：账号详情 Tab「风险记录」CRUD。  
**AC-VA-M-003-2**：`event_type` 非法 → 1503。  
**AC-VA-M-003-3**：删除已 CLOSED 事件需管理员权限。

---

### FR-VA-M-004 资产领用/交接管理

#### 4.4.1 描述

平台账号、手机、SIM 必须通过 **领用单** 绑定责任人；支持交接与归还；**一期无审批**（ADR-075）。

#### 4.4.2 数据项 `oa_asset_custody`

| 字段 | 说明 |
|------|------|
| `asset_type` | PHONE / SIM / ACCOUNT（`dict_asset_type`） |
| `asset_id` | 资产主键 |
| `custody_action` | ASSIGN / HANDOVER / RETURN（`dict_custody_action`） |
| `status` | DRAFT / ACTIVE / RETURNED / CANCELLED |
| `from_user_id` | 交出方 UserSelect |
| `to_user_id` | 领用方 UserSelect（必填） |
| `start_time` | 生效时间 |
| `expected_return_time` | 预计归还 |
| `actual_return_time` | 实际归还 |
| `reason` | 事由 |
| `attachment_keys` | 交接单据附件 |

#### 4.4.3 主流程

1. 新建领用单 → 选资产 + 领用人 + 上传附件 → **确认生效**
2. 生效：写 `oa_*.{custodian_user_id|keeper_id|assigned_user_id}` 快照；status=ACTIVE
3. 交接：基于 ACTIVE 单创建 HANDOVER 新单 → 旧单 RETURNED
4. 归还：RETURN 动作 → 清空快照领用人

#### 4.4.4 验收标准

**AC-VA-M-004-1**：账号领用生效后 `custodian_user_id=to_user_id`。  
**AC-VA-M-004-2**：历任记录按时间倒序，不可删除。  
**AC-VA-M-004-3**：DRAFT 可编辑；ACTIVE 不可改 asset_id。  
**AC-VA-M-004-4**：无审批节点，确认生效即 ACTIVE。

---

### FR-VA-M-005 证件/凭证云存档

#### 4.5.1 数据项 `oa_document_archive`

| 字段 | 字典 |
|------|------|
| `doc_type` | `dict_doc_type`：ID_CARD_FRONT/BACK/BUSINESS_LICENSE/PURCHASE_VOUCHER/CUSTODY_RECEIPT/EMPLOYEE_CONTRACT/ANCHOR_CONTRACT/OTHER |
| `owner_type` | REALNAME/COMPANY/ACCOUNT/CUSTODY/COST |
| `owner_id` | 所属实体 ID |
| `file_key` | 文件服务 key |
| `tags` | JSON 数组 |
| `remark` | 备注 |

#### 4.5.2 挂接点

- 实名人详情 → 身份证图
- 公司详情 → 营业执照
- 领用单 → 交接凭证
- M5 PURCHASE → 采购凭证

#### 4.5.3 验收标准

**AC-VA-M-005-1**：按 doc_type + owner 筛选列表。  
**AC-VA-M-005-2**：合同类 doc 仅管理员/运营管理者可下载原图。

---

### FR-VA-M-006 阿里云 OCR

#### 4.6.1 范围

| 场景 | OCR 类型 | 回填字段 |
|------|----------|----------|
| 实名人 | 身份证正/反 | `real_name`, `id_card`, `gender`, 地址（可选） |
| 公司 | 营业执照 | `company_name`, `credit_code`, `legal_name`, `address` |

#### 4.6.2 流程

1. 用户上传图片 → `POST /ocr/recognize`
2. 返回 `OcrRecognizeResp`（字段 + confidence）
3. 前端 **确认弹窗** 展示 diff → 用户确认 → 写入表单
4. 原图自动写入 `oa_document_archive`

**BR-VA-M-006-1**：OCR 失败不阻断，提示手工录入。  
**BR-VA-M-006-2**：识别结果须用户确认后才覆盖已有字段。

#### 4.6.3 配置

`sys_param` 前缀 `ocr.aliyun.*`（access-key-id/secret/endpoint）。

#### 4.6.4 验收标准

**AC-VA-M-006-1**：身份证 OCR 回填姓名/证号，用户确认后保存。  
**AC-VA-M-006-2**：密钥未配置 → 业务码 503 + 提示配置 M9 参数。

---

### FR-VA-M-007 资产预警引擎

#### 4.7.1 规则类型 `dict_asset_alert_type`

| 类型 | 扫描字段 |
|------|----------|
| SIM_PAYMENT_DUE | `sim.next_payment_date` |
| ACCOUNT_AUTH_EXPIRY | `account.auth_expiry_time` ∪ `cert_expiry_time` |
| COMPANY_ANNUAL_REVIEW | `company.next_annual_review_date` |
| CUSTODY_RETURN_DUE | `custody.expected_return_time` where ACTIVE |

#### 4.7.2 推送对象（ADR-076）

规则可勾选（多选）：

- **KEEPER**：资产保管人（phone.keeper / sim.assigned / account.custodian）
- **CUSTODY_HOLDER**：当前领用单 to_user_id
- **IP_LEADER**：account.ip_group_id → leader_user_id
- **FIXED_ADMIN**：sys_param `asset.alert.fixed-admin-user-ids`

#### 4.7.3 提前天数

默认 30/7/1 天；规则表 `advance_days` 可配。

#### 4.7.4 验收标准

**AC-VA-M-007-1**：SIM 下次缴费日=T+7 → Job 触发通知。  
**AC-VA-M-007-2**：同资产同规则同日去重（ADR-026）。  
**AC-VA-M-007-3**：预警列表可标记 HANDLED/IGNORED。

---

## 5. 非功能需求

| 项 | 要求 |
|----|------|
| 加密 | 身份证/电话 AES-256；OCR 密钥不入库明文日志 |
| 租户 | 全表 tenant_id |
| 审计 | custody/risk 写操作进 audit log |
| 性能 | OCR 单次 ≤ 5s；预警 Job 租户级 ≤ 10min |

---

## 6. Open Questions（已关闭）

| # | 问题 | 决策 |
|---|------|------|
| Q1 | SIM 实名人 | 允许冗余 ADR-074 |
| Q2 | 采购价 | M5 SSOT ADR-077 |
| Q3 | 审批 | 一期无 |
| Q4 | OCR | 本期阿里云 |
| Q5 | 个微企微 | 不做 |
| Q6 | 预警对象 | 四类均可 |
