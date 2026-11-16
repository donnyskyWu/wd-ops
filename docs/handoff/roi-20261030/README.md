# 足球后台投产比交接文档

更新日期：2026-10-30。产品、运营、财务、开发和测试从本页进入。Markdown 可直接在 Gitee 阅读和比较差异，Word 用于批注与交接讨论；两种格式内容对应同一版本。

| 文档 | 在线源稿 | 可编辑 Word | 主要用途 |
| --- | --- | --- | --- |
| 产品 PRD | [阅读](01-产品PRD.md) | [下载](01-产品PRD.docx) | 业务主线、范围、指标、异常流程及 18 个验收场景 |
| 技术逻辑开发方案 | [阅读](02-技术逻辑开发方案.md) | [下载](02-技术逻辑开发方案.docx) | 事实来源、核算、真实接口、事务、权限、SQL、部署和回退 |
| 页面 UI UX 规范 | [阅读](03-页面UIUX规范.md) | [下载](03-页面UIUX规范.docx) | 页面地图、点击链、状态、字段格式、适配及交互验收 |

## 版本与使用边界

- 原作者/运营 ROI 分支为两仓 `codex/author-operator-roi-20261029`，xht 独立测试版本元信息为 `20261030-author-operator-roi-fbac93e7`。
- 本轮权限和直播费用修复在两仓 `codex/role-scope-boundary-20261030`。文档核对代码为后端 `888966a9aa699e3ddf4b48b145f09448203068cb`、前端 `061ea1991d750c1dea34c593bc5f00556168280d`，后续文档提交不代表运行代码已部署。
- 新权限补丁尚未部署 xht，三组新 SQL 未执行，真实人员 ACL 未配置，生产 master 未合并/发布。新接口必须与配套结构、合法原生身份及准确范围一起验收。
- 本轮 Word 已完成中文字体修正及全部 18 页渲染检查（PRD 6 页、技术 7 页、UI UX 5 页）。这是文档排版检查，不是产品浏览器/移动端验收。
- 既有代码构建和隔离验证证据、测试部署限制详见 [发布就绪说明](../../integration/permission-boundary-release-readiness-20261030.md)。旧接口的逐项适配范围见 [旧路由清单](../../integration/native-read-legacy-route-inventory-20261030.md)。

先阅读 PRD 确认业务口径，再按技术方案核对运行承载与 SQL，最后用 UI UX 规范及 PRD 验收表逐项验证。本文不触发人员授权、真实金融操作、生产部署或钉钉消息。

## 文档层级与 SSOT 索引

| 层级 | 文档 | 用途 |
| --- | --- | --- |
| 交接 SSOT | 本目录 [01-产品PRD.md](01-产品PRD.md) · [02-技术逻辑开发方案.md](02-技术逻辑开发方案.md) · [03-页面UIUX规范.md](03-页面UIUX规范.md) | 指标、API/表、交互验收；**禁止**在 Spec 未写明处推断实现 |
| 模块 PRD v1 | [docs/product/PRD-M-Live-抖音投产管理.md](../../product/PRD-M-Live-抖音投产管理.md) · [UX-M-Live-抖音投产管理.md](../../product/UX-M-Live-抖音投产管理.md) | 对齐已交付 `/ops/roi` 与 FR-M-Live-* |
| 信息架构 v2（重设计） | [PRD-M-Live-抖音投产管理-v2-信息架构.md](../../product/PRD-M-Live-抖音投产管理-v2-信息架构.md) · [UX-M-Live-抖音投产管理-v2-页面设计.md](../../product/UX-M-Live-抖音投产管理-v2-页面设计.md) | 四域拆分、路由族与页面树；**不**替代交接 PRD 口径与接口合同 |
| 集成/发布 | [permission-boundary-release-readiness-20261030.md](../../integration/permission-boundary-release-readiness-20261030.md) 等 | 部署边界、旧路由 inventory |

阅读顺序建议：**交接 01 → 02 → 03** 确认逻辑完整性与缺口 → 需要改导航/页面结构时再看 **product v2**。

文档校验清单见 `文件清单.sha256`。不包含凭据、数据库备份、真实审批原文或人员身份清单。
