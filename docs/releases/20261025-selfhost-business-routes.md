# 2026-10-25 独立后台缺失业务接口修复

## 原因
- football-selfhost 打包依赖、组件扫描、分库路由遗漏 mp/live/wecom 模块；页面已经有菜单和数据，但接口返回 404。
- systemd 真实 ExecStart 使用 /srv/football/backend/current.jar；上轮仅更新 deploy-current.jar，因此重启未运行新包。以 systemctl show 的实际启动命令和运行 jar 为准。

## 改动
- 只在 football-selfhost profile 引入公众号、直播、企微模块，连接现有独立 shenyu-mp/live/wecom 库。
- 独立环境共用受限线程池，避免同名 taskExecutor 相互覆盖、多个大线程池占用资源。
- 公众号缓存延迟到跨库代理就绪后加载，微服务默认启动行为保留。
- 启动阶段检查 7 个关键列表接口；缺少接口时启动失败，不能作为可发布版本。
- 新增 football-selfhost-business.properties 使用环境变量，不包含凭据；现有独立配置需随私密环境配置保留。

- MyBatis 在独立模式使用完整 Mapper 名，避免 OPS/MP 同名类冲突；常规微服务保持原短名。赛事服务改为按类型注入 DataCompanyMapper。
- 直播安全配置使用独立 bean 名，保留会员安全配置。
- 粉丝统计默认按日查询且校验日期维度；新增支付应用配置使用私密环境变量，未接通支付不影响只读订单列表。

## 发布
1. 构建依赖为普通 jar：mvn -Pfootball-selfhost -pl football-server -am -DskipTests -Dspring-boot.repackage.skip=true -Dassembly.skipAssembly=true install。
2. 单独打可执行包：mvn -Pfootball-selfhost -pl football-server -DskipTests package。
3. 上传到独立 release 路径；先用 127.0.0.1:48081 运行候选包，核对启动检查及携带有效登录身份的只读分页接口。匿名 401 不能证明接口存在。
4. 备份实际 current.jar 指向和服务配置；更新服务真正使用的 current.jar 后重启，核验 /proc/<pid>/cmdline、健康检查和真实接口响应；失败恢复旧指向与配置。
5. 16GB 独立测试机应用附带的 selfhost-business-memory.conf：受限 512MB Java 堆、320MB Metaspace、1400MB 进程上限、2 CPU 上限；旧 1.7GB 机器的参数不适用本次完整模块。保留原配置和回滚路径。
6. 本次仅修复代码及独立运行配置，没有业务数据和表结构修改，本次无需执行 SQL。不要重新导入或覆盖数据库。

## 边界
- 不将独立环境接回旧 Beta 数据库；不导入赛事历史数据。
- 不改本轮已发布前端，不回滚服务号工作区和战绩图模板。
- 未配置第三方接入时不发送真实公众号消息、企微欢迎语或直播推流；本次验证使用只读查询。
- Gitee 开发分支交接由阳怡进合并 master、发布生产；独立站修复不等于 SaaS 生产已发布。
