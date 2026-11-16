# 足球权限与直播成本修复交付状态

日期：2026-10-30。后端/前端开发分支均为 `codex/role-scope-boundary-20261030`。

## 代码状态

本轮基于已部署的作者/运营 ROI 版本继续开发。原 ROI 业务分支为 `codex/author-operator-roi-20261029`，后端基线 `ba579837d7fc748e63b679bba06761165aea0323`，前端基线 `fbac93e7e3d06e9219edd804e23653531197423a`。

新开发分支已合入当时最新 `origin/master`：后端 `7c6ddf32c596d9e3ad998d67004c491eb9a11251`、前端 `ee887469eec528dd41e698acc75698aecca88cfa`。方向是 master 进入开发分支，没有将本轮功能合入 master。上游方案标签/支付等变更保留；AGENTS 冲突保留本项目当前开发约定。

完整实现和限制见 `role-scope-boundary-20261030.md`、`native-read-boundary-20261030.md`。旧 member/pay 接口的精确清单另列于本目录 route inventory，不能把旧页面返回拒绝当作业务适配完成。

## 本轮可验收的核心链路

| 链路 | 实际实现 | 限制 |
| --- | --- | --- |
| 客服服务客户 | 客户检索、脱敏详情、实际授权业务线订单与汇总 | 客户/料码服务主体与业务线同时成立；跨 IP 不等于全量 |
| IP/作者数据 | 真实获准 IP 组及详情、作者详情与授权订单 | 显式原生范围与原有归属再相交；空范围拒绝 |
| 直播费用 | 已分类抖音费用读取、真实场次关联、本人草稿保存/编辑及真实单号回执 | 没有财务确认/付款权；只读委派不能新增费用 |
| 直播 ROI | 获准作者收入、已分类直播成本与分项指标 | 局部直播成本不计算作者全成本余额/回收倍数 |
| 下级只读委派 | 管理员核准的负责人及下级、原作者范围子集、到期/撤销即时重验 | 无继续转授、公司财务或额外作者范围 |

所有新授权表默认为空；没有给真实员工创建/修改角色、服务团队、作者、导出或委派配置。

## 旧页面适配定位

以下由前端实际导入/调用与后端映射交叉确认；完整端点判定见 route inventory CSV。表内路径以 `football-front/apps/web-ele/src/` 为前缀，不把动态菜单名称或路径猜成已部署页面。

| 旧页面代码 | 旧接口（均有 `/admin-api` 前缀） | 当前窄范围人员状态 |
| --- | --- | --- |
| `views/member/user/index.vue` | `api/member/user` 的 `/member/user/page` | 旧接口阻断；本轮工作台提供受限客户搜索 |
| `views/member/user/detail/index.vue` | `/member/user/get`、`/member/user/getUserAccount` | 旧全量用户及账户详情阻断；新客户脱敏详情不含钱包/账户全量数据 |
| `views/pay/order/index.vue`、`views/pay/order/modules/detail.vue` | `api/pay/order` 的 `/pay/order/page`、`/pay/order/pageTotal`、`/pay/order/get` | 旧接口阻断；本轮新订单列表/详情/汇总使用统一服务与业务线条件 |
| `views/author/info/index.vue` | `api/author/author` 的 `/member/author/page` | 旧入口阻断；新工作台提供授权作者安全列表/详情 |
| `views/marketing/channel/modules/list.vue` | `api/marketing/channel` 的 `/member/live-code/page` | 旧复合页面待逐项适配；新入口仅有授权料码元数据，不能宣称旧统计/导出已可用 |

原生合法租户管理员在旧接口是否保留读取由 CSV 每行实时动作、GET、TenantIgnore、访问日志等条件决定；不能将表中“窄范围人员”结果套用为超级管理员或普通运营具有同样能力。

## 已完成的验证

仅合成数据或隔离 H2；没有真实费用、付款、审批、回调、客户消息或人员 ACL 写入。

- 后端合并后 49 模块编译成功；普通模块 package 成功（跳过 boot repackage，不等于已生成目标生产部署包）。
- 94 个原生权限 JUnit 用例、5 个既有 ROI 用例全部通过。
- 成本规则 20、原生关系/金融边界 27、草稿保存管线 14、委派 37 个断言、IP 关系 11 个检查通过。断言数量不是独立用户验收场景数。
- 前端完整生产构建成功；新权限 UI 87 个断言与原有流程 43 个断言通过。
- 本地 5777 根页面、新页面以及 Vite 转换后的工作台组件 HTTP 200。未完成浏览器实际点击/视觉及真实人员验收。

## SQL 与启用次序

先核对并备份独立测试库，再依次处理：

1. 既有 ROI 成本基础及操作审计依赖（含 `roi_author_cost_foundation_20261029.sql`），不得重复覆盖测试数据。
2. `sql/mysql/updates/native_read_boundary_20261030.sql`：`shenyu-system`，MySQL 至少 8.0.29；新增 3 张空权限/服务关系表。
3. `sql/mysql/updates/roi_cost_business_classification_20261030.sql`：`shenyu-ops`，新增 1 张分类表及 3 个脱敏审计触发器。
4. `sql/mysql/updates/20261030_roi_media_read_delegation.sql`：`shenyu-ops`，新增 3 张空委派配置表。
5. 对照最新 master 的额外方案标签/支付等 SQL 与目标库现状进行差异核对；不可假设旧独立库已具备全部上游字段。
6. 同步完整匹配的模块和前端，经足球原生合法管理员核对准确 manifest 后另行启用。Hub 目录同步不替代足球原生身份/权限确认。

逐项前置、验证和回退以每份 SQL 的配套说明为准。不导入赛事记录，不带出源库备份/凭据，不自动回填历史费用分类或猜测人员授权。新表和审计证据应保留，回退应用前先关闭本轮边界启用，不能删审计记录伪造回退。

## 实际环境状态

本轮只读核验 `https://xht.shenyu.com/version.json` 仍为 `20261030-author-operator-roi-fbac93e7`，前后端对应上述原 ROI 基线。此版本元信息来自网站，不替代进程/数据库/真实功能验收。

本轮没有替换 xht 程序，也没有执行新 SQL。对现测试主机的 SSH 预检返回认证失败 `Permission denied (publickey,password)`，并非网站不可访问；需要恢复已授权的发布认证通道后才能继续测试部署。本轮没有合 master、生产发布或生产 SQL 执行。

本地入口：`http://127.0.0.1:5777/ops/authorized-data`。本地只加载新前端，仍使用既有后端代理；新原生接口尚未部署，因此不能宣布真实员工已能使用新权限链。

## 交付结果独立核对

源代码/SQL 提交、Gitee 推送、独立测试部署、新 SQL 执行、准确原生人员配置、真实功能验收和生产发布分别记录。默认不发送钉钉通知。本文件与输出清单不包含凭据、原始岗位文件或真实人员身份明细。
