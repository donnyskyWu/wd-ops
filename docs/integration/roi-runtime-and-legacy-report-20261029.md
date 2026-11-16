# 作者/运营 ROI：承载边界与旧报表修复

适用源码基线：`c007e98e652c2453ea47b899217a90c489e7c561`，本轮工作分支上的 ROI 增量。本文为源码核对结果；没有访问或修改 SaaS 生产数据库，没有据此证明生产已可用。

## 1. 本次旧 member 报表最小修复

涉及 `football-module-member/football-module-member-server`：

- `service/report/ROIReportServiceImpl.java`：分页和合计共用单作者、其粉丝集合的收入请求。空粉丝集合直接零值，不调用“空集合代表无用户限制”的支付接口；空作者页不调用公众号汇总。支付 SQL 无匹配时的空金额统一零值。
- `resources/mapper/report/ROIReportMapper.xml`：合计成本补齐 `author_cost.status=0`，与列表/分页相同，删除成本不再进入合计。
- 原合计把作者集合、所有作者粉丝并集同时传给支付接口，会把“用户只关注 A、但购买 B”的 B 收入计入总计，分页 B 却不计。现逐作者查询后累加，保留旧报表粉丝群体口径和请求/响应结构。
- 隔离用例 `src/test/java/football/module/member/service/report/ROIReportServiceImplTest.java` 覆盖空粉丝、作者用户配对、合计空粉丝、空 SQL SUM、空作者分页；不启动真实支付、审批和数据库写入。

此次仅改查询与服务代码，**本项无需 SQL**。构建和用例结果由整批交付记录填写，本文不把未运行验证标为通过。

### 保留并明确的旧口径

旧 member ROI 是“作者当前粉丝群体消费”，不能代替本次“作者全部有效订单＋责任历史＋统一费用”新报表。

- 支付 `AllOrderMapper.getAllOrderInCost` 日期过滤仍使用 `pay_all_order.create_time`；本次新增作者 ROI 必须直接按有效订单 `pay_time` 聚合，不能调用此旧接口当交易时点统计。该 mapper 不属于这份 member 修复范围。
- 旧 `AuthorTotalRespVO.getRate()` 的分母是收入，分页的 `inOutRatio` 分母是成本；零成本/零收入边界也有历史差异。本次不偷偷改旧响应公式，新报表应明确显示“收入/成本”“收支差额”等独立字段。
- 旧 `getFollowUserIds` 日期筛选的是关注时间，不是注册时间。新报表的平台新客以会员首次注册时间，作者首购/复购以完整订单历史，不能沿用此字段标签当注册口径。
- 合计为维持旧语义逐作者调用支付 API，作者较多时远程调用变多。新作者/运营报告应使用数据库集合聚合，不复制旧接口的 N 次远程查询实现。

## 2. 为什么仅发布旧微服务 JAR 不会出现新 ROI

现有新 ROI/OA 桥接类位于 `football-server/src/main/java/football/server/selfhost/roi`，控制器/服务均使用 `@Profile("football-selfhost")`，不是 `football-module-ops-server` 中的类。

- `football-server/pom.xml` 的 Maven `football-selfhost` profile 引入 member/pay/ops/mp/live/wecom 服务依赖，并选 `FootballSelfhostApplication` 为主类。
- `FootballSelfhostApplication` 只扫描 selfhost 及业务模块，并设置 `spring.config.name=application-selfhost`、活动 profile 为 `football-selfhost`。Maven 构建 profile 和 Spring 运行 profile 是两个条件。
- 正常 SaaS 网关的 `/admin-api/ops/**` 路由到 `grayLb://ops-server`；现有 ops-server 包不包含上述 ROI 类。
- `RoiService` 使用选定 master 数据源和本地事务，SQL 涉及 `shenyu-ops` 的 `roi_*`/`oa_*`，并跨库读取 `shenyu-system`、`shenyu-member`、`shenyu-pay` 等。不能假设生产各服务库同主机、同库名或已有跨库权限。
- 权限依赖 OPS `LoginUserContext` 与租户上下文。selfhost 通过真实后台 token、管理员状态、角色、IP 范围桥接；微服务通过网关身份和 OPS AuthProvider 装配。只复制控制器而不接正确上下文会异常或产生数据范围风险。

## 3. 不可直接复制到 SaaS 的独立环境配置

`SelfhostConfiguration` 面向单进程聚合，修改本地 API/Feign 优先级、OPS Filter/SecurityFilterChain，并提供拒绝真实消息发送的 RocketMQTemplate。`SelfhostBusinessConfiguration` 合并线程池；分库代理负责路由不同业务模块。独立环境的域名、数据库地址、缓存、限流、MQ 和支付密钥都不是生产配置。

因此不得通过给生产 ops-server 设置 `football-selfhost`，或直接整体替换 SaaS 服务为独立 JAR 来声称生产适配完成；也不能为避免报错关闭身份/租户校验。

## 4. 生产落地可选路径

### 推荐：把新 ROI 领域服务抽成 OPS 可复用模块

1. 提取 ROI 计算、费用、责任历史和对应控制器到常规构建可依赖的模块，消除对 selfhost 启动器的依赖；独立测试和 ops-server 共用。
2. 把订单、作者、用户、账号主数据、财务审批访问拆成可替换仓储/接口，明确哪些在本地事务内、哪些跨服务读取。若选择 SQL 跨库，逐项核对同主机拓扑、字符集、租户键、索引与最小权限；不能默认有权限。
3. 沿用现有 `/admin-api/ops/**` 网关路由，使用真实微服务身份与权限装配；校验同租户、作者范围、运营范围、附件与导出一致。
4. 保持独立 xht 兼容，通过两种启动配置下相同接口和同口径对账后，再发布生产。

### 备选：独立 ROI 服务挂 SaaS 网关

1. 单独提供只包含所需 ROI/OPS 业务的启动器，不把测试聚合启动器原封不动当生产服务。
2. 对 ROI/OA 具体前缀建立更精确的网关路由，保留其余 OPS 路由；真实鉴权、跨服务访问、回调及同步作业只运行一个实例责任范围，防止重复拉取/处理。
3. 明确数据库归属、只读访问、写事务、版本和回滚；依然需要独立验证。

以上两种均为生产适配选项，本轮先交付 xht 独立测试；生产方式需由生产负责人结合现网拓扑确定后实施，不能仅凭编译成功认定完成。

## 5. 交给生产负责人必须具备的交付资料

- 前后端仓库、分支、完整 SHA，SQL 顺序、校验和与回退；新 SQL 放 `sql/mysql/updates/`，不含凭据或备份。
- 实际产物的主类/依赖、启动 profile、环境变量清单（值另行私密管理）、Java/数据库版本、数据源拓扑及最小权限要求。
- 新增接口和网关路径、菜单/API 权限、租户/作者/运营范围、匿名拒绝与越权拒绝的验证结果。
- 责任历史和统一费用迁移：保留测试改动；历史未知列待核对；不按当前归属覆盖过去，不自动合并同金额。
- 交易时间/费用时点、金额枚举、退款和虚拟币边界、数据完整性说明，作者/运营/未归属合计及明细导出对账。
- 使用隔离测试数据验证交接、审批候选、成本来源去重；不以真实付款、审批决定、入账或客户发送验证。
- 发布前后真实启动命令、运行产物 SHA、身份登录、关键报告/费用/明细接口、索引执行计划、回滚包及兼容性验证。

通知按 `docs/development-delivery-rules.md` 的 2026-10-29 规则：默认不发送三方钉钉；代码推送、测试环境、生产合并/发布和 SQL 执行分别记录。
