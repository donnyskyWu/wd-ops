# 本地应用 Flyway V247–V248（微信小程序管理）

**关联**：ADR-110 · PRD 公司资产管理 §3.7

| 版本 | 库 | 脚本 |
|------|-----|------|
| V247 | `shenyu-ops` | `football-module-ops-server/.../V247__oa_miniprogram.sql` |
| V248 | `shenyu-system` | `football-module-ops-server/.../V248__ops_miniprogram_menu.sql` |

## 前置

- 本机 ops 已跑通至 **V246**；`dict_website_status` / `dict_website_env` 已存在（V225 或 patch）。

## Flyway 开启时

重启 `football-module-ops-server`，自动应用 V247、V248。

## 手工（Flyway 关闭）

1. 在 **shenyu-ops** 执行 `V247__oa_miniprogram.sql` 全文。  
2. 在 **shenyu-system** 执行 `V248__ops_miniprogram_menu.sql` 全文（或 `scripts/integration-config/patch-miniprogram-menu-v248-shenyu-system.sql`）。

## 验证 DDL

```sql
SHOW TABLES FROM shenyu_ops LIKE 'oa_miniprogram';
SELECT id, name, sort, parent_id FROM shenyu_system.system_menu
WHERE id IN (6472,6473,6474,6475) OR (parent_id = 6463 AND id IN (6412,6413));
```

期望：6463 下 sort **6439=1, 6411=2, 6440=3, 6472=4, 6412=5, 6413=6**。

## 功能验证

1. 重新登录 → 侧栏「网资与上线」出现 **小程序**（网站后）。
2. `#/ops/company-asset/miniprogram` 新增：公司必填、AppID、可选实名人/手机/平台账号。
3. 资产总览出现 **小程序** 计数卡片。
4. 公司详情「关联账号」可见小程序分区。
5. 跨租户公司/手机/账号 FK → API **1504**；重复 AppID → 业务错。

## 单测

```bash
cd football-backend-saas/football-module-ops/football-module-ops-server
mvn -q test -Dtest=MiniprogramServiceImplTest,CompanyAssetOverviewServiceImplTest,CompanyServiceImplTest
```