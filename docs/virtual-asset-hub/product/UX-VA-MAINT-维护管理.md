# UX-VA-MAINT — 虚拟资产维护管理

> **版本**：v1.0 | 2026-08-28  
> **关联 PRD**：[`PRD-VA-MAINT-维护管理.md`](./PRD-VA-MAINT-维护管理.md)  
> **技术栈**：Vue 3 + Element Plus · [`TECH-CONSTRAINTS.md`](../../engineering/TECH-CONSTRAINTS.md)

---

## 1. 页面清单

| 页面 ID | 名称 | 路由 | FR |
|---------|------|------|-----|
| P-VA-M-001 | 手机卡管理（扩展） | `/ops/internal/simcard` | FR-VA-M-001 |
| P-VA-M-002 | 公司管理（扩展） | `/ops/internal/company` | FR-VA-M-001 |
| P-VA-M-003 | 平台账号（扩展） | `/ops/internal/internal-account` | FR-VA-M-001/002 |
| P-VA-M-004 | 账号成本（扩展） | `/ops/finance/account-cost` | FR-VA-M-002 |
| P-VA-M-005 | 风险记录 Tab | 账号详情内 Tab | FR-VA-M-003 |
| P-VA-M-006 | 资产领用管理 | `/ops/internal/asset-custody` | FR-VA-M-004 |
| P-VA-M-007 | 领用单详情/编辑 | `/ops/internal/asset-custody/:id` | FR-VA-M-004 |
| P-VA-M-008 | 证件档案 Tab | 实名人/公司/领用单详情 | FR-VA-M-005 |
| P-VA-M-009 | OCR 确认弹窗 | 全局组件 | FR-VA-M-006 |
| P-VA-M-010 | 资产预警规则 | `/ops/config/asset-alert` | FR-VA-M-007 |
| P-VA-M-011 | 资产预警处理 | `/ops/config/asset-alert/log` | FR-VA-M-007 |

---

## 2. 通用约定

- 强关联字段：**UserSelect / RealNameSelect / AccountSelect** 等，禁止手输 ID
- 字典：`@InDict` 对应 `dict_*`（见 DATA 文档）
- 脱敏：身份证/电话按 M4 规则
- 导出：领用列表、预警日志支持 CSV

---

## 3. P-VA-M-001 手机卡表单扩展

在现有 SimcardManage 弹窗增加 **「资费与实名人」** 分区：

| 控件 ID | 类型 | 字段 |
|---------|------|------|
| F-REALNAME | RealNameSelect | realnameId（可选） |
| F-ACTIVATED | DatePicker | activatedAt |
| F-RENT | InputNumber | monthlyRent |
| F-CYCLE | DictSelect | paymentCycle |
| F-NEXT-PAY | DatePicker | nextPaymentDate |

**Warning 态**：保存后若 `warnings` 含 REALNAME_MISMATCH → `ElMessage.warning` 展示文案，不阻断关闭。

---

## 4. P-VA-M-002 公司表单扩展

| 控件 ID | 字段 |
|---------|------|
| F-CONTACT | contactName |
| F-CONTACT-PHONE | contactPhone |
| F-REVIEW-CYCLE | annualReviewCycle |
| F-NEXT-REVIEW | nextAnnualReviewDate |
| F-CUSTODIAN | UserSelect custodianUserId |

详情页新增 Tab：**证件档案**、**年审预警**（只读 badge）。

**OCR 入口**：营业执照区「上传并识别」→ P-VA-M-009。

---

## 5. P-VA-M-003 平台账号扩展

表单新增分区 **「运营与授权」**：

| 控件 | 字段 |
|------|------|
| DatePicker | registeredAt |
| UserSelect | operatorUserId |
| DateTimePicker | authExpiryTime |
| DatePicker | annualReviewDate |
| 只读 | custodianUserId（来自领用） |

详情 Tab 顺序：

1. 基本信息（原有）
2. **采购信息**（只读，跳转 M5）
3. **风险记录** P-VA-M-005
4. **领用记录**（custody 时间线）
5. **证件附件** P-VA-M-008
6. 公众号扩展（原有）

行内操作：**发起领用** → 跳转 P-VA-M-007 预填 asset。

---

## 6. P-VA-M-004 账号成本扩展

采购成本表单增加：

| 控件 | 字段 |
|------|------|
| UserSelect | handlerUserId（采购提交人） |
| Upload | 采购凭证 → document_archive |

---

## 7. P-VA-M-005 风险记录 Tab

| 控件 | 说明 |
|------|------|
| BTN-ADD | 新增风险事件 |
| TBL-RISK | 表格：类型、时间、描述、状态、处理人 |
| BTN-CLOSE | 行内关闭事件 |

弹窗字段见 PRD FR-VA-M-003。

---

## 8. P-VA-M-006 资产领用管理列表

| 控件 | 说明 |
|------|------|
| F-ASSET-TYPE | DictSelect 资产类型 |
| F-STATUS | 单据状态 |
| F-TO-USER | UserSelect 领用人 |
| TBL-CUSTODY | 单号、资产、动作、领用人、状态、预计归还 |
| BTN-CREATE | 新建领用 |

### P-VA-M-007 领用单表单

| 步骤 | 内容 |
|------|------|
| 1 | 选 assetType → 对应 Select（Account/Phone/Sim） |
| 2 | 选 toUserId、expectedReturnTime |
| 3 | 上传 attachmentKeys（交接单扫描件） |
| 4 | 保存草稿 / **确认生效** |

**HANDOVER**：从 ACTIVE 单点「交接」→ 预填 fromUserId=当前领用人。

状态 Tag 颜色：DRAFT=info, ACTIVE=success, RETURNED=default, CANCELLED=danger。

---

## 9. P-VA-M-009 OCR 确认弹窗

组件：`OcrConfirmDialog.vue`

| 区域 | 内容 |
|------|------|
| 左 | 上传预览图 |
| 右 | 识别字段表格（字段名 / 原值 / 识别值 / 置信度） |
| 底 | 取消 / **确认填入** |

置信度 &lt; 0.8 字段标黄，默认不勾选覆盖。

---

## 10. P-VA-M-010/011 资产预警

### 规则配置 Tab（M8 配置页新增）

| 列 | 说明 |
|----|------|
| 规则类型 | SIM_PAYMENT_DUE 等 |
| 提前天数 | 30,7,1 |
| 推送对象 | 复选：保管人/领用人/IP组长/固定管理员 |
| 启用 | switch |

### 预警日志页

| 列 | 说明 |
|----|------|
| 资产 | 类型+名称 |
| 规则 | 类型 |
| 触发日 | - |
| 接收人 | 逗号分隔 |
| 状态 | PENDING/HANDLED/IGNORED |
| 操作 | 标记处理 |

---

## 11. 页面状态矩阵（领用单）

| 状态 | 条件 | 界面 |
|------|------|------|
| 空 | 无单据 | 插图 + 新建 |
| 加载 | - | Skeleton |
| 错误 | 500 | Banner + 重试 |
| 无权限 | 403 | 整页提示 |

---

## 12. 菜单 Seed 建议

| menu_id | 名称 | path | permission |
|---------|------|------|------------|
| 6160 | 资产领用管理 | `/ops/internal/asset-custody` | `oa:asset-custody:list` |
| 6161 | 资产预警规则 | `/ops/config/asset-alert` | `oa:asset-alert:config` |
| 6162 | 资产预警日志 | `/ops/config/asset-alert/log` | `oa:asset-alert:log` |
