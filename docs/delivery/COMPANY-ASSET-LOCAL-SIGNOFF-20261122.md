# 公司资产管理 · 本地补完签收（2026-11-22）

> 分支：`feat/ops-operating-closure` · 范围：V221–V226 本地库对齐 + P1/P2/P3 文档收口（非阶段 Gate）

## 背景

本地 `shenyu-ops` 此前仅手工落实 **V226**（P3-③）；**V221–V225** 未执行，导致菜单仍「账号管理」、缺 `oa_device` / `oa_outsourced_realname` / `oa_server` / `oa_website`。

## 已执行（本机）

| 项 | 结果 |
|----|------|
| Flyway **V221–V225** | 手工 mysql 执行 + `flyway_schema_history`（`installed_by=manual-local`） |
| Flyway **V226** | 沿用上一会话已落实 DDL |
| `shenyu-sys.system_menu` | 6108 → **公司资产管理** `company-asset`；子菜单顺序与 ADR-094 一致 |
| `shenyu-sys` 五类新字典 | 2026-11-23 已跑 `patch-company-asset-dicts-v223-v225-shenyu-sys.sql`；仓库 V223–V225 字典段已改为 `shenyu-sys`（greenfield Flyway） |
| 单元测试 | `OpsDomainServiceImplTest` 等 6 类 **10/10 通过** |
| ops :48094 | `/actuator/health` **UP**（未重启；DDL 与运行中 JAR 兼容） |

## Spec 状态（PRD / ADR）

- P1-①～⑥、P2-①、P3-①～③：PRD §4 均 **✅**
- PRD §2 菜单表：外包实名、设备管理由「占位」改为已交付
- ADR-094 子菜单表：外包/设备由 stub 改为 P1 组件名

## 仍 **Out of Scope**（勿在本分支展开）

- `oa_exit_line` 迁表 / 扩字段（PRD Out of P2-①）
- 通知 URL 统一 `company-asset` 前缀（ADR-094 §5.7）
- M10 采集 / 支付 / `DeferredCutoverStub` Phase 2 域

## 本地后续动作（人工）

1. 前端 **5777** 重新登录，刷新菜单缓存
2. 抽检 `#/ops/company-asset/*` 与运营域名「编辑关联」
3. 其他环境：按序执行 V221–V226 或启用 profile 内 Flyway（本地 `spring.flyway.enabled=false`）