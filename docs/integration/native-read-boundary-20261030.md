# 足球原生行级读取边界（2026-10-30）

## 当前交付状态

- 本批实现原生身份、当前岗位、作者范围、真实客服客户/料码归属与业务线的统一只读边界。
- 已完成源码和独立合成 fixture；未配置真实员工、客户服务关系或团队，未执行真实授权、付款、退款、审批、财务入账。
- 未替生产 owner 合并 master、执行生产 SQL 或生产发布。本批宽范围旧接口封口**不可先直接替换既有人员环境**；必须先审核原生身份/显式配置，再把入口接到本批只读模型，并做 TEST 验收。
- 岗位权限表中的建议、旧客服全作者范围、部分导出建议与拒绝导出单元格冲突，不视为授权。导出默认禁止。

## 实际架构和已确认业务字段

1. 既有 DeptDataPermission 只注册 system_users/system_dept，不能保护 member/pay 记录。
2. 作者绑定为 system_user_author；0=ALL 只是历史业务哨兵，不是原生超级管理员。业务级哨兵不再扩大范围。
3. pay_all_order 有 tenant_id/author_id/user_id/live_code_id/match_type。方案订单 generateSchemeOrder 将 article.matchType 原样保存到 order.matchType；article 注释确认为 1=竞足、2=传足、3=北单、4=足球、5=临场。
4. 套餐、无 match_type、混合/未知业务线记录不补猜业务线，SERVICE 范围不返回这些记录。既有退款/全站衍生统计尚不按本批合同返回，受限员工旧接口封口。
5. channel_live_code 有 author_id/referrer_type/referrer，无可靠业务线字段。本批仅返回获准料码最小元信息，不返回其全局注册、成交、金额等原始累计字段；订单必须再次匹配实际 match_type。
6. kf_manage.user_id 是 App 用户 ID，不是 system_users ID。aoc_user 的客服/绑定会员关系不自带业务线，不按手机号、同名、follow、注册来源、备注或 Hub 共享组自动映射实际客服授权。

## 原生身份和范围求值

- 当前请求必须原生管理员类型、正 system_users.id、同 tenant；拒绝跨 tenant visit。
- 每次请求直接读取 system_users/system_user_role/system_role 的有效记录，不信 token 的 isAdmin、不依赖旧角色缓存。当前有效 code=super_admin 保留严格原生超级管理员例外；已有 OPS 权威白名单中的 OA_ADMIN/TENANT_ADMIN 在唯一绑定后标为 nativeTenantAdmin（非旧 ROI OWNER），保留当前 tenant 的已有原生管理读取范围；仍不授予新的财务写操作。
- 其他员工必须同 tenant 启用且有唯一非空 dingtalk_user_id；重复绑定、未绑定、停用默认拒绝。绑定比较为精确二进制，支持 1..256 字符，不按昵称推人。
- system_native_read_boundary 必须显式引用本人当前有效 role_id、有证据、有生效区间并 enabled=1。
- AUTHOR 限制与 SERVICE 限制同时存在时取 AND。作者集合只有 system_user_author 的正 ID，没有自动追加同手机号作者。
- SERVICE 的每一条 `(match_type, CUSTOMER/user_id)` 或 `(match_type, LIVE_CODE/live_code_id)` 是不可拆散的授权对；避免用两个 IN 列表形成笛卡尔扩大。公共服务跨 IP 不等于跨业务线。
- 直接服务本人、客户/料码、业务线必须有明确证据。实际服务人须同 tenant、启用、唯一 Ding 绑定。
- IP 本组列表/详情由独立 OPS/native IP 合同负责，不把作者列表伪称组列表；作者详情与其订单链本批可用，不从用户名桥接组成员。
- 团队跨本人还必须 system_native_service_team_member 精确匹配 tenant/team/leader/member/business、有效期间、证据和 enabled；同一 team+business 多个当前 leader 视为冲突。仅 team_authorization_ref 文本不能授权。
- 每次动作还从当前有效 native role_menu/menu 直接读取操作标识，再对具体只读 controller 动作逐一检查，避免 @ss 缓存掩盖菜单撤权。原生 scope 不给退款/付款/审批/结算写权限。
- exportAllowed 默认 false；所有当前显式边界的 allow_export 必须同时为 1，并且原生 pay:order:export 当前仍有效，才允许导出。super_admin 的真核例外不改变普通岗位默认拒绝导出。
- nativeTenantAdmin 不等于 exportAllowed。仍须显式当前 allow_export 和当前 export action；旧未审计导出拒绝，即便其 URL 是 GET。
- 请求内 scope 保存在服务器 HttpServletRequest attribute，客户端不能提交 scope/user identity。下一请求重新读取角色、边界、团队及来源关系，撤权无需等 token 过期。

## Schema 与上线前条件

SQL：`sql/mysql/updates/native_read_boundary_20261030.sql`；目标 `shenyu-system`，MySQL >=8.0.29。只建立三个**空表**：

- system_native_read_boundary：native user+role 的作者/服务边界，allow_export 默认 0、enabled 默认 0。
- system_native_service_subject：真实服务客户/料码证据、实际服务人、可选明确 team_id。
- system_native_service_team_member：真实原生负责人/团队成员/业务线的有效关系。

执行顺序：核对 system_users/system_role/system_user_role/system_role_menu/system_menu/system_user_author 当前结构 → 执行空表脚本 → SHOW CREATE TABLE 验证及首次零行核对 → 部署 system API → 部署 member/pay guard+read model → 独立 TEST 的显式 fixture/批准配置 → 验收旧接口拒绝与新入口 → 生产 owner 决定生产合并/发布。

脚本 CREATE IF NOT EXISTS 可重复；同名表已有不同结构时停止人工核查，不 DROP/重建。脚本没有 INSERT/UPDATE 员工、角色、客户、团队或订单；不能把原 approved=false 人员清单直接执行。

真实配置前必须有：当前合法本人原生管理员、fresh 准确人员 manifest、唯一原生身份、岗位授权、IP/作者明确绑定、客服业务线、实际服务客户/料码证据及负责人团队关系。无证据留待配置，不建新 App/后台账号、不用 Hub 维护身份或造 token。

回退先退应用发布，保留增量表和未来证据；自动回退不 DROP 表，不覆盖既有用户/历史记录。

## HTTP 入口与拒绝覆盖

`NativeBoundaryHttpGuard` 覆盖实际 handler 类包名：

- `football.module.member.controller.admin..`：会员列表/详情/搜索、作者/父作者/统计、料码列表/分组/数据/推广员、AOC/客服、报表、各类导出及旧写操作。
- `football.module.pay.controller.admin..`：订单列表/详情/搜索/订单金额、方案/套餐穿透、各类交易报表/财务/退款及旧导出/写操作。

真 native super_admin 继续走既有权限框架；其他员工只有显式 `@NativeScopedRead` 且逐动作 `@NativeReadPermission` 的新只读 controller 可进入。nativeTenantAdmin 可保留当前原生 menu action 明确为查询的旧 GET；对路径/权限/访问日志标明的导出、下载、修改、@TenantIgnore 旧财务查询及未知动作仍拒绝，不能借 GET 放行。其他旧路径返回业务错误 403；不是一个菜单可见就代表老详情/导出能绕过。本批没有把旧页全部改为新数据模型，不能称全站业务体验验收完毕。

APP controller 未被此 interceptor 拦截；对旧 admin 包内支付提供商公共回调，仅精确 WxController 的 wx/zz/xc/syun 付款/退款八个 POST、FB 的 notify/goldNotify/refundNotify、Ease 的 notify/gold/refund/withdraw/splitOrder/declare 六个 POST，以及 IM userAction POST 保持既有验签/原处理，不调用业务 scope；不豁免任意 @PermitAll（例如 FB 的真实发消息 testImMesssage 不豁免）。套餐比赛类型静态 enum GET 保持公开。本批未改手机号 App 入口的业务约定。RPC 为服务间接口，不是 Hub 对外资源。生产网关仍须禁止外部直达 `/rpc-api/**`，本批没有完成外网网络边界验收；Hub 只能按下列原生合同对接，不可代理旧 raw RPC 记录接口。

额外修复：旧 OrderOwner/Referrer scope 无映射不再省略条件，ALL 哨兵不当管理员；订单作者搜索与获准作者取交集；会员/作者/视频/销售报表/私域报表空作者不再省略 author 条件。

## Hub/前端可接原生合同（统一 CommonResult）

| 路径（含 /admin-api 前缀） | 参数 | data |
|---|---|---|
| GET /system/permission/native-read-scope | 无本人外身份参数 | authenticatedAdmin,superAdmin,nativeTenantAdmin,configured,exportAllowed,readPermissionKeys,userId,tenantId,authorRestricted,authorIds,serviceRestricted,serviceGrants,reason,definitionVersion |
| GET /pay/native-read/orders | page=1,pageSize=20(1..100),query(订单号),authorId?,userId? | list,total,page,pageSize |
| GET /pay/native-read/orders/summary | 同 query/authorId/userId | orderCount,validCashOrderCount,validCashIncome |
| GET /pay/native-read/orders/{id} | 正订单 ID | 同范围最小订单，未找到/无权限统一 404 |
| GET /pay/native-read/orders/export | 同 query/authorId/userId | fileName,contentType,content CSV；超过五万拒绝要求缩小范围，无静默截断 |
| GET /member/native-read/customers | page,pageSize,query(昵称),id?,authorId? | 最小身份 list,total,page,pageSize；mobileMasked，无全站消费/登录 IP |
| GET /member/native-read/customers/{id} | 客户 ID | 同范围最小身份；无权统一 404 |
| GET /member/native-read/live-codes | page,pageSize,query(名称),id? | ID/名称/作者/推荐人最小 metadata，无全局计数 |
| GET /member/native-read/authors | page,pageSize,query(昵称),id?,authorId? | 显式正作者 ID/昵称/头像/状态 |

订单 list/summary/detail/export 的 tenant+author+business+subject WHERE 完全共用 NativeReadPredicates.orders；请求筛选只追加 AND。有效现金收入为 status=1,is_refund=0,pay_type in(1,2),pay_amount>0,pay_time 非空；不把全部订单金额或虚拟币当现金。ID 用字符串保证 JS 不丢精度；CSV 对 ID/公式开头进行文本保护。

客户身份即使有 follow/同料码注册也不自动返回；只有明确 CUSTOMER 服务证据可返回。AUTHOR 或 code-only 范围通过新 typed PayOrderApi.getNativeCustomerEvidenceIds(authorId?,customerId?) 获取实际匹配订单的客户 ID，再 AND 到 member 最小身份；pay 端重新读取本人当前原生 scope、动作和相同订单 WHERE，不收客户端 scope/员工身份。AUTHOR+SERVICE 同样用实际订单交集，禁止 follow 推定。证据超过二十万客户明确要求选择具体作者，不截断；按 ID 查询仅核该客户。SERVICE-only 不展示全作者目录或全作者指标，业务归属以授权订单行显示，不推断作者。

禁止把 Hub 的菜单、四 bool 委派、共享组、负责人等同这些行条件；Hub 必须透传当前合法原生身份（不能伪造）、消费服务器返回的 predicate 结果，并以 native 拒绝为准，不做全站列表后客户端过滤。

## 验证与未验项

基线已完成：49 模块编译；75 个定向 fixture 测试（纯 predicate10、HTTP guard6、原生角色/导出19、真实 mapper SQL H2 16、订单关系H2 9、会员controller6、订单controller9）。均为合成内存库/合成身份，无真实授权/支付/审批/成本确认。本轮续加 nativeTenantAdmin 保留/旧导出与旧写拒绝、pay 证据 RPC、作者客户身份/作者详情等用例，最终统一构建结果由根交付报告记录，不把新增未跑用例计入已通过。

覆盖：同客户双业务、公共服务跨 IP 但仅业务线、本人/明确团队/错误负责人/团队撤销/期间失效/多负责人冲突、原生启停/空绑定/重复绑定、作者+服务交集、0 ALL、多岗位导出 AND、当前动作撤权、列表搜索详情汇总导出同口径、手机号脱敏/料码无全局指标。

未完成：MySQL 真实独立 TEST 联调、批准人员/团队 manifest 执行、浏览器点击验收、旧功能页全部数据模型迁移、生产 owner 合并/生产 SQL/发布、外网 RPC 入口隔离验收。不能把 fixture 或源码编译说成这些已完成。
