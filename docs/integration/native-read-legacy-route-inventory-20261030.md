# Member/Pay 旧原生后台路由清单（2026-10-30）

## 范围与实际结果

本清单只覆盖 **NativeBoundaryHttpGuard 管辖的 member/pay `controller.admin`**，用于定位剩余旧页面/API适配；不表示全系统、OPS 或 selfhost 已验收。生成时 HEAD：`75c8e917860face3c3c7840bc5cb77cfcee93e1d`；时间：2026-10-30T22:10:14+08:00。

| 项目 | 数量 |
|---|---:|
| Controller 类 | 100 |
| Spring 合并后的声明映射/handler | 622 |
| 其中旧声明映射 | 613 |
| 新 ScopedRead 声明映射 | 9 |
| 精确公共回调/静态枚举声明例外 | 19 |
| 窄员工被 guard 阻断的旧声明映射 | 594 |
| nativeTenantAdmin 可条件保留的旧查询映射 | 136 |
| GET 隐式 HEAD 单列行 | 358 |
| CSV 总端点行（含隐式 HEAD） | 980 |
| 反射解析失败 | 0 |
| 编译 Controller 对应源码缺失 | 0 |

CSV：`native-read-legacy-route-inventory-20261030.csv`。每行保留 class、Java 方法及参数签名、HTTP、完整路径、原 controller 路径、动作/PreAuthorize、params/headers/consumes/produces、ScopedRead、TenantIgnore、访问日志操作类型、PermitAll、回调例外及五种 guard 结果。`pre_authorize_json` 是原表达式的 JSON 字符串，防止表格软件把以 `@` 开头的表达式作为公式。

## 判断口径

- `narrow_employee_guard`：使用满足原生身份/显式边界的合成窄范围，动作集合预先给足；旧接口仍被阻断。不是对真实员工配置或授权的执行。
- `native_tenant_admin_guard`：模拟当前合法 `OA_ADMIN/TENANT_ADMIN` 与当前动作；只保留能识别的旧 GET 查询。导出、下载、访问日志声明非读取、TenantIgnore、写操作、无可识别动作均拒绝。
- `native_tenant_admin_export_true_guard`：即使导出位为 true，旧导出也不借读取例外开放。
- `native_tenant_admin_missing_action_guard`：撤销当前动作后的结果；只供核查动作与菜单显示不能互相代替。
- `native_super_admin_guard`：仅本拦截器不阻断；原有方法安全、业务检查仍有效，不能据此声称有付款/退款/审批写授权。
- `PASS_GUARD_ONLY` 只表示 preHandle 通过。新 read model 仍需执行同一行谓词；新订单导出还需 controller 的 exportAllowed、当前 export action 和最大五万条检查。没有调用业务方法来验证这些行。
- 公共例外精确来源为 guard 当前 allowlist：Wx 八个付款/退款 POST、FB 三个支付/退款 POST、Ease 六个支付/退款/提现/分账/入网 POST、IM userAction POST，以及静态套餐比赛类型 GET。任意 PermitAll 或测试发消息入口不因此豁免。

## 常见旧业务 API（完整列表以 CSV 为准）

以下只按实际后端映射列 API，不推测数据库动态菜单或浏览器页面地址。

| 旧 API | 动作 | 窄员工 | nativeTenantAdmin |
|---|---|---|---|
| GET `/admin-api/member/user/page` | `member:user:query` | 阻断 | 当前原生管理员＋此查询动作可通过guard |
| GET `/admin-api/member/user/get` | `未声明单一可识别动作` | 阻断 | 阻断 |
| GET `/admin-api/member/user/getUserList` | `未声明单一可识别动作` | 阻断 | 阻断 |
| GET `/admin-api/member/user/follow-page` | `author:user:query` | 阻断 | 当前原生管理员＋此查询动作可通过guard |
| GET `/admin-api/member/author/page` | `author:user:page` | 阻断 | 当前原生管理员＋此查询动作可通过guard |
| GET `/admin-api/member/live-code/page` | `channel:live-code:query` | 阻断 | 当前原生管理员＋此查询动作可通过guard |
| GET `/admin-api/member/live-code/get` | `channel:live-code:query` | 阻断 | 当前原生管理员＋此查询动作可通过guard |
| GET `/admin-api/member/live-code/data-page` | `channel:data:query` | 阻断 | 当前原生管理员＋此查询动作可通过guard |
| GET `/admin-api/member/live-code-data/pageLiveScan` | `未声明单一可识别动作` | 阻断 | 阻断 |
| GET `/admin-api/member/live-code-data/pageLiveScanUser` | `未声明单一可识别动作` | 阻断 | 阻断 |
| GET `/admin-api/member/live-code/export-excel` | `channel:live-code:export` | 阻断 | 阻断 |
| GET `/admin-api/member/author-sale-report/page` | `未声明单一可识别动作` | 阻断 | 阻断 |
| GET `/admin-api/member/author-sale-report/statistics` | `未声明单一可识别动作` | 阻断 | 阻断 |
| GET `/admin-api/member/privateReport/page` | `未声明单一可识别动作` | 阻断 | 阻断 |
| GET `/admin-api/member/rOIReport/authorInOutReportPage` | `未声明单一可识别动作` | 阻断 | 阻断 |
| GET `/admin-api/member/rOIReport/authorTotalInOut` | `未声明单一可识别动作` | 阻断 | 阻断 |
| GET `/admin-api/pay/order/page` | `pay:order:query` | 阻断 | 当前原生管理员＋此查询动作可通过guard |
| GET `/admin-api/pay/order/get` | `pay:order:query` | 阻断 | 当前原生管理员＋此查询动作可通过guard |
| GET `/admin-api/pay/order/pageTotal` | `pay:order:query` | 阻断 | 当前原生管理员＋此查询动作可通过guard |
| GET `/admin-api/pay/order/export-excel` | `pay:order:export` | 阻断 | 阻断 |

## 生成与限制

脚本：`scripts/audit/generate_native_read_legacy_route_inventory.py`，辅助 Java：`scripts/audit/NativeReadLegacyRouteInventory.java`。

```sh
python3 scripts/audit/generate_native_read_legacy_route_inventory.py --java-home /path/to/jdk17
```

先已有当前构建的 target/classes 与 Native Surefire 报告；脚本复用其依赖 classpath，不运行 Maven。它用 Spring 合并映射和已编译 guard，注册纯元信息 bean 定义但不创建实例，不启动 Spring、不调用 handler/数据库/网络。此次 controller 实例数 0，业务方法调用数 0。

路径使用 WebProperties 源码默认 `/admin-api`；若实际运行配置覆盖前缀，须通过 `--admin-prefix` 重新生成。未启动上下文，未验证 Profile/ConditionalOn*、部署 Bean 激活、网关转发或服务器真实响应；自动 OPTIONS 不是原 controller 数据 handler，未列为业务端点。GET 的隐式 HEAD 独立列出，不能把 GET 保留规则直接套到 HEAD。

源码 guard SHA256：`eb59f56c9f3fa6b6ef6ddba8ce7f2b790670f7885ce95bd4f6c383d5f213e373`。编译 guard SHA256：`83d34c6cce9e5d12bd7e91c0cfcefb589544bcc998fb682ce9af28ad107a802f`。CSV SHA256：`24b92773b5cf08fea438e21b21e0c4d656f36012519afee99c8ac4f416a88c48`。

无人员/客户/财务数据、凭据或私密附件进入清单。CSV/说明受仓库 docs/ ignore 规则影响，交付须仅对这两个明确文件 force-add，不应强制加入整个私密或验证目录。
