# 足球岗位数据边界与直播成本权限

日期：2026-10-30。开发分支：`codex/role-scope-boundary-20261030`。

## 本次依据与冲突

岗位表仅作需求证据，不执行表内建议、人员开通或财务动作。核对原件 SHA256 为 `faf4a265923c1c7564cd98add983e0b53f247b418182f5fa8c75d6f30a56a8e1`；只读 XML 确认真实范围为权限总览 A1:J107、权限规则与建议 A1:B25，文件内 dimension=A1 是错误元数据，原件未保存或更改。

| 原表/现有代码 | 本次明确规则 | 实现/条件 |
| --- | --- | --- |
| G39 客服负责人全部主播业务数据 | 前端客服仅本人实际服务客户、获准负责人团队及对应业务线 | 客户/料码主体与业务类型成对校验；不能用关注作者推断服务 |
| G65 北单销售仅按作者，公共客服跨 IP | 可跨 IP 服务，但仍须服务主体 AND 北单业务 | 订单真实 match_type=3；同客户的竞彩订单不在范围内 |
| G20 IP 负责人、本组数据 | 明确分配作者/IP，无归属拒绝 | 原生授权与 ROI 作者范围再相交；不再以 MANAGER 自动全量 |
| G30 流量运营仅本人计划与流量数据 | 已分配直播/流量范围的必要成本和指标 | MEDIA 多岗不合并为全局，未分类/未归属成本不可见 |
| 原代码 ROI OWNER/VIEW_ALL/ACCOUNT 等全量例外 | 业务岗位不等于原生全量管理员 | 原生实时角色复核；仅实时核验的原生 super_admin 或唯一绑定的 OA_ADMIN/TENANT_ADMIN 保留既有全量能力 |
| I 列多岗位不可导出，建议页又写分级导出 | 不因只读范围、菜单或建议自动开放导出 | 显式 allow_export 默认关闭，多边界取 AND；MEDIA 不导出 ROI |
| 退款/审批/结算等建议 | 没有本次真实写入授权 | 新原生数据入口只读，不能办理金融动作 |

“全南客服组”按用户澄清统一为“前端客服组”，不建额外组，不从显示名称推定身份/岗位/IP。

## 已实现的原生读取链

`native admin 身份 -> 当前有效角色与动作 -> 显式边界 -> 作者约束 AND 服务主体/业务 -> 列表、搜索、详情、汇总、导出`。

合同及实际字段见同批 native scope 说明。原生 PermissionApi.getNativeReadScope 返回 NativeReadScopeDTO：nativeTenantAdmin（实时原生 OA_ADMIN/TENANT_ADMIN，不是旧 ROI OWNER）、本人 userId/tenantId、原生角色真实性、configured、authorRestricted/authorIds、serviceRestricted/serviceGrants、readPermissionKeys、exportAllowed、reason。缺绑定、重复绑定、停用、角色或边界失效均不能提升为 ALL。团队服务使用精确的负责人/成员/业务/期间关系，非空备注不能替代团队成员资格。

新入口 `/ops/authorized-data` 使用 `/admin-api/system/permission/native-read-scope`、`/admin-api/pay/native-read` 和 `/admin-api/member/native-read`。订单与详情、汇总、导出复用同一参数化条件；客户身份仅返回脱敏字段，料码仅元数据。不会跳入旧全量会员详情。

尚未接入精确行约束的旧 member/pay 后台接口对非原生管理员失败关闭（原生租户管理员仍须该动作的实时权限），包括旧写入口，APP/public 不在本轮拦截范围。旧页面返回拒绝不等于业务已可用；逐页接入新数据接口仍需后续验收。成本/财务 OA 复合原文不能拆分时同样拒绝窄范围读取，不把本人参与某审批当整份公司财务原文的授权。

## 直播成本与只读委派

成本结构 businessType=PENDING/DOUYIN_LIVE/OTHER，保留真实成本字典；作者、账号/抖音号、真实场次、计划参考编号、期间、归属依据均有独立字段。备注关键字不参与自动归类。DOUYIN_LIVE 必须核对真实场次、账号、平台和同作者，期间包含场次日期；当前不存在可独立验证的推广计划主表，单独计划编号不能替代场次关系。混合费用须在原台账有据拆行，不能本轮猜分摊或改原付款/审批状态。

MEDIA 每次读取重新验证分类与当前范围。作者订单收入仍是作者口径，成本仅是获准的已分类直播成本，因此 MEDIA 不计算全成本余额/回收倍数，不能将局部成本分母包装成作者完整 ROI。

委派是单跳 MEDIA_READ，仅作者子集，只读，无财务动作或继续转授；接收者另须有管理员明确核准的下级关系，不能任选公司员工。委派负责人须由真实原生管理员另行确认；没有按姓名、岗位名称或目录新增自动配置。每次读取同时核验上级原生角色、有效 AUTHOR 边界、原有 ROI 作者范围、委派管理开关、有效期和双方唯一原生身份。上级撤权、缩范围或委派撤销后，下级下一请求失效。已有业务写入也只接受原始范围，不接受收到的只读委派范围。

## 与 Hub 的边界

Hub 入口/菜单或字段白名单不提供足球行权限。Hub 必须以足球原生认证的本人请求上述 scope/records 接口，不可传另一个人的 userId 冒充，不可将 Hub 人员 ID 直接当原生 admin ID。

必要适配字段：nativeTenantId、nativeAdminUserId、verifiedDingtalkBinding、definitionVersion、各资源 action、authorIds、成对 subjectType/subjectId/matchType、有效团队关系、cost businessType/account/session/period、exportAllowed。服务端决定实际值，客户端筛选仅进一步收窄。

Hub 本轮报告目录为 56 人、21 部门且同步完成，并只新增 2 名目录人员；这不是足球原生人员绑定/权限完成的证明。目录新增不自动继承流量负责人或任何作者范围。原私密人员表、完整身份 ID 与回执不进入 Git 或交付 ZIP。

## 启用与交付边界

本分支不自动配置任何真实员工、团队、作者、MEDIA 委派负责人或导出权。历史 ROI 角色/作者关系保留；须与 fresh 原生合法本人管理员核验后的准确 manifest 对齐，配置有效原生边界后才能启用。缺配置不是全局回退条件。

本轮 SQL 是新增结构/审计，不含人员权限 INSERT、金融业务变更或历史回填。生产由既有 owner 审核合 master、执行必要 SQL 与发布，开发分支不自行代办。默认不发送三方钉钉通知。构建、隔离用例、当前测试站启用、真实人员验收分别记录，不以代码构建成功代替权限生效验收。
