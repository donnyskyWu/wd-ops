# 2026-10-25 钉钉登录 F-DD-CONFIG 恢复

## 原因与处理
- H5 前端请求 /admin-api/system/auth/dingtalk-h5/config，但完整后端构建中缺少服务器工作区原有 H5 免登源代码；匿名配置请求因此返回业务401，页面显示 F-DD-CONFIG。
- 从足球服务器工作区恢复原有 Controller、DTO、服务、身份策略和认证服务接入方法，保留日志脱敏，纳入仓库构建。
- 基于线上 0d659dd2ef2c8c9a8e8fe9d7ba0bf72385b4162a 合并，保留公众号/直播/企微模块、分库路由及 ROI 审批权限功能；不回滚前端。
- 启动关键路由检查增加钉钉 config/login 两个入口，防止下次完整打包遗漏。

## 身份与权限
- 复用独立测试机现有钉钉企业、应用和租户登记，凭据仍在私密环境和原有配置中。
- 仅允许官方钉钉身份与唯一、启用、同租户的既有足球账号匹配；不自动建号、绑定、开权限或设为管理员。
- config 使用短时 challenge 与 Secure/HttpOnly/SameSite Cookie，登录校验同源且原子消费 challenge；缺少/伪造 challenge 不调用真实钉钉换码。
- 朱峰账号只读核验为租户1、启用、有钉钉绑定；未修改账号、密码、角色或数据范围。

## 发布与回退
- 先在备用端口验证匿名配置code=0、config字段及安全Cookie、无有效challenge的登录被拒绝，回查原17项业务列表与ROI权限接口。
- 按 football-server/scripts/publish-selfhost.sh 切换真实 current.jar；旧 jar 与 systemd 配置保留。
- 前端无需重建或发布。数据库无记录/结构修改，本次无需执行 SQL。
- 真人钉钉免登需由朱峰本人重新打开或点击重新验证完成，不以配置成功冒充真人登录已验收。
