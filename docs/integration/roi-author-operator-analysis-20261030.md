# 作者与运营ROI：核算与接口（2026-10-30）

## 实现范围

复用现有直播投产 `/ops/roi`，增加“作者/运营ROI”横向入口；旧17列报表保留。
作者是订单核算主体，运营由支付时唯一有效责任区间承接，同作者多个账号不重复收入。

### 接口

- GET `/admin-api/ops/roi/analysis`：dimension=author/operator，authorIds逗号串、operatorUserId、revenueStart/End、costStart/End、可选registerStart/End、customerType、dormantDays、costType、sourceType、granularity=day/week/month、sortBy、sortOrder、page/pageSize。
- GET 同前缀 `/details`：kind=orders/costs/customers，dimensionId、metric及原查询条件；同一作者/运营范围与分类精确下钻。
- GET 同前缀 `/export`：kind=summary/orders/costs/customers，返回fileName/content/contentType JSON，UTF8 CSV；服务端完整范围，最大10万明细，超限拒绝不截断。长ID和Excel公式输入防护。
- 责任及费用来源接口见 `roi-author-responsibility-cost-foundation-20261029.md`。

### 口径

1. 收入取当前租户、有效未删除、支付成功、未退款、pay_type=1/2且现金实付>0订单。使用pay_time，不用下单create_time。会员删除/缺失不丢现金。
2. 作者首购/复购基于完整已保留有效现金订单，先按作者用户支付时间及订单ID排序后筛期间。已退款订单沿原规则排除；不是首次访问，历史起点不证明源库完整。
3. 平台新客=平台注册在营收期间；老客=已有注册且不在此期间；缺资料单列未知。高级注册周期是可选收入队列，不改变新客参照期。
4. 回流=作者用户相邻有效支付间隔至少dormantDays，默认30可配置。首购、复购、回流可能重叠，人数不可直接相加。
5. 新注册客户=指定注册周期（默认营收周期）注册、营收期末前曾有作者关注记录的用户；不宣称唯一获客来源或历史期末仍关注。客户分类开启时与该现金客户队列相交。
6. 唯一成本读取oa_account_cost和已确认roi_record费用，原账不复制，来源凭据显式关联。采购一次，不逐场或平均摊销；付款流水不再次记成本。旧author_cost、无真实费用依据的归因成本不自动入账。
7. 成本日期只有天且同日交接/空档，运营待核对，不编午夜；作者原成本保留，运营进入未分配。费用来源核心字段变化冻结一组规范费用，待核对不显示虚假的回收倍数。
8. 比值为有效现金收入/已确认唯一成本；成本0或待核对时为null/—。费用后余额不称公司净利润。无成本记录的0仅为已登记合计。
9. 运营历史缺失为__unassigned__；权限范围与经营责任是不同关系，不以当前持有人补历史。
10. 金额为十进制字符串、ID为字符串；汇总人数当前范围用户去重，与作者行人数相加不同；订单、金额按同一事实无账号乘法。
11. 注册/客户筛选只影响收入与客户；费用类别/来源只影响成本，界面保留条件摘要。账号/责任作者数按收入成本期间并集核验，高级注册期间独立时不能误称全生命周期数量。

## 数据与运行

- 增量SQL `sql/mysql/updates/roi_author_cost_foundation_20261029.sql`，适用shenyu-ops，四张空关联表和八个新表审计触发器；既有ROI/OA与20261026审计表为前置；MySQL>=8.0.29。
- 不回填真实业务责任、不自动成本确认、付款、审批或发送；历史由有凭据的业务操作补齐。
- 身份、租户、作者范围在服务端校验；明细/导出沿用同范围，财务/领用写入口有独立角色与版本检查。
- 该实现以已运行football-selfhost为落点；SaaS ops微服务生产适配见 `roi-runtime-and-legacy-report-20261029.md`，不能仅发布旧ops JAR或打开selfhost profile。
- 独立测试实际部署结果、源码SHA及回退以本轮交付记录为准，不能把编译当上线。

## 构建

先使用JDK17执行 `mvn -Pfootball-selfhost -pl football-server -am -DskipTests compile`。
应用依赖默认boot repackage及assembly（appendAssemblyId=false）会令reactor package阶段的依赖不再是普通类JAR；可用 `-Dmaven.jar.forceCreation=true -Dspring-boot.repackage.skip=true -Dassembly.skipAssembly=true package` 验证模块普通产物。独立增量发布保留当前经过验证的fat JAR及MP/Tag覆盖，只叠加本轮明确类与member报表Mapper，记录基线与最终产物SHA；不替换无关模块。
生产应按已确认微服务承载方式构建，不复用测试接入配置。

独立库有效现金数据的最早/最新支付时间随查询返回；选择未来/超出数据覆盖期时明确提示，不能把缺少新数据说成生产无交易。
