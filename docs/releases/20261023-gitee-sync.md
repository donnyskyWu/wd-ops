# 2026-10-23 足球后台合并交接

开发分支：`codex/football-gitee-sync-20261023`。基于本次拉取的 Gitee master `550f18932`，纳入本机战绩、穿透查询、独立登录和直播投产扩展；前端同名分支基于 `21aa4bd8`。生产由阳怡进审核合并 master 后发布，不将测试环境发布回执当作生产发布成功。

## SQL 执行顺序

先备份涉及数据库并核对数据库名，再执行：

1. `sql/mysql/updates/20261023_01_local_feature_schema.sql`：战绩海报字段、访问记录表、直播投产与OA读镜像结构。只创建必要结构，不含历史数据、账号授权或凭据。已有同名表但字段不一致时先核对，不要删表重建。
2. `sql/mysql/updates/20261023_02_haonan_product_defaults.sql`：只给作者107156补齐公推、直播总结、实战；存在则跳过，其他作者保持原状。

`20261023_03_source_schema_reference.sql` 如存在，是本次源库到独立测试库的新增结构记录，供核对新代码字段；源库生产环境通常已经具备这些结构，不要据此覆盖现有表或业务数据。源库历史记录同步及冲突清单保存在本次私密迁移目录，不提交完整数据备份。

旧文件 `author_product_defaults_20261008*.sql` 为早期方案，不在本次执行范围；独立站点文件存储脚本、测试环境.env和application-selfhost配置不在本分支提交范围。

## 合并与发布注意

- 保留现有产品关联、海报配置、用户与订单下钻，及单体独立部署的钉钉/直播投产扩展。
- 当前源码提供独立单体启动器 `football-server` 的 `football-selfhost` profile；生产SaaS按现有模块部署方式集成。不要把独立测试站点凭据、域名、服务配置或单体启动命令直接覆盖到生产微服务。
- 为避免依赖模块fat jar被当作普通依赖，独立构建先执行 `mvn -Pfootball-selfhost -pl football-server -am -Dspring-boot.repackage.skip=true -Dassembly.skipAssembly=true install -DskipTests`，再单独执行 `mvn -Pfootball-selfhost -pl football-server package -DskipTests`。依赖已有fat jar时先clean。
- 本轮已通过前端生产构建、67项战绩测试、后端完整依赖编译与打包、2项推荐查询测试及15项权限断言。真实员工钉钉免登和生产业务流程仍需在对应环境验收。
- 数据同步采用保留测试现有记录、仅补新增方式；同主键内容差异只列清单。赛事只同步表结构，不导入历史赛事数据。

生产发布前复核菜单/岗位/IP范围、32套模板、筛选和上传、作者首单与水印显示、已有订单关联、钉钉登录和投产入口。SQL执行成功、Java服务启动成功和实际业务通过分别记录。
