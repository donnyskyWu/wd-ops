# 神鱼体育钉钉登录域名修复

工作台“神鱼体育”登记 `https://saas.shenyu.com`，旧脚本却固定测试域名 `https://xht.shenyu.com`，正式站会在请求登录接口前报 `F-DD-ENV`。本次基于已核实前端 master `74c1525c1cd5e5e4e5b0171a49f489371989776a` 做最小补丁，与未发布的岗位权限组合包分开。

仅允许正式、测试两个精确HTTPS域名，各自使用同源的config/login、Cookie和安全跳转；不从URL参数、referrer或子域通配决定环境。保留钉钉UA及SDK检查，普通浏览器原生免登仍拒绝，现有其他登录方式保留。原xht/Hub iframe中继不扩大。更新脚本资源版本，错误提示不再要求正式用户进入测试站。

验证：`node --test scripts/tests/dingtalk-origin.test.mjs`。测试使用真实登录/中继脚本与合成接口、SDK数据，不调用真实钉钉或业务API。正式上线还需要后端配套Origin登记修复与正式实例 `football.dingtalk-h5.public-origin=https://saas.shenyu.com`，不得改动测试实例登记、复制账号或扩大权限。

本次无需执行SQL。阳怡进负责生产合并及前后端发布，产品/QA和本人钉钉登录分别验收。源码推送、离线测试或本机预览不等于生产已修复。
