# MASTER - 主数据 API 契约（OPS 并入）

> `/admin-api/ims/master` ｜ 选择器接口供全系统复用

| # | 方法 | 路径 | 说明 |
|---|------|------|------|
| 1 | GET/POST/PUT | `/master/company/page` `/company` | 公司 |
| 2 | GET/POST/PUT | `/master/person/page` `/person` | 实名人 |
| 3 | GET/POST/PUT | `/master/phone/page` `/phone` | 手机 |
| 4 | GET/POST/PUT | `/master/sim/page` `/sim` | 手机卡 |
| 5 | GET/POST/PUT | `/master/platform-account/page` `/platform-account` | 平台账号 |
| 6 | GET/POST/PUT | `/master/personal-account/page` `/personal-account` | 个人账号 |
| 7 | GET | `/master/selector/company` | 下拉 |
| 8 | GET | `/master/selector/person` | 下拉 |
| 9 | GET | `/master/selector/ip-group` | 下拉 |

写账号须校验绑定实体同租户（1504）。错误码 1221 选择器空；1222 公众号容量超限。
