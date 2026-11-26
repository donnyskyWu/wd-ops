# ADR-099 · IP 地址字面量与公司资产关联

**状态**：已采纳（运营收口 Slice）  
**日期**：2026-11-24  
**范围**：`oa_exit_line` 增 `ip_address`、`ip_version`；`oa_server`、`oa_website` 增可空 `exit_line_id`；前端 IP 地址 / 服务器 / 网站 / 运营域名展示与选择

## 背景

PRD P2-① 曾禁止改 `oa_exit_line` 表结构；用户收口需求明确要求 **IP 地址页展示 IP 字面量及 IPv4/IPv6 类型**，且 **服务器、网站、域名可选择并展示关联 IP**（域名侧 `exit_line_id` 已在 ADR-095 / V226 落地）。

## 决策

| 表 | 列 | 说明 |
|----|-----|------|
| `oa_exit_line` | `ip_address` VARCHAR(45) NULL | 单条记录的字面量 IP |
| `oa_exit_line` | `ip_version` VARCHAR(8) NULL | `dict_ip_version`：`IPV4` / `IPV6` |
| `oa_server` | `exit_line_id` BIGINT NULL | 逻辑 FK → `oa_exit_line.id` |
| `oa_website` | `exit_line_id` BIGINT NULL | 同上 |

- 字典：`dict_ip_version`（Flyway **V232**，seed 库 `shenyu-sys`）
- 写入校验：`@InDict("dict_ip_version")`；IP 字面量与服务端 `InetAddress` 校验与版本一致；关联写入 `assertInTenant`（1504 跨租户）
- 选择器：复用 `GET /ops/exit-line/selectable`；选项文案 `displayLabel(ip_address, line_name)`
- 列表富化：`exitLineName` = `displayLabel`（运营域名、服务器、网站）

## Flyway

`football-module-ops-server/src/main/resources/db/migration/V232__ops_exit_line_ip_literal_and_asset_fk.sql`

## Out of Scope

- 历史 `line_name` 批量回填为 IP
- 开卖任务改读服务器/网站直挂 `exit_line_id`