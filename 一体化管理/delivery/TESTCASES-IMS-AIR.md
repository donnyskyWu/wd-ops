# TESTCASES-IMS-AIR — AI资源

## TC-P0-01

- **Given** R4 已登录
- **When** `GET /air/skill/list`
- **Then** code=0 或 UI 含 技能库


---

> **业务故事映射**（2026-10-01 自动生成 P0 主路径）

## US-AIR-01 选用 AI 技能完成任务

### TC-IMS-AIR-01-01-01 P0 主路径

- **Given** AIR 三叶；Deferred 页无菜单。
- **When** 用户按故事主路径操作（页面 `airSkill`）
- **Then** 配置持久化或 mock 一致；Deferred 路由重定向 skill。

## US-AIR-02 从专家库匹配专家策略

### TC-IMS-AIR-02-01-01 P0 主路径

- **Given** AIR 三叶；Deferred 页无菜单。
- **When** 用户按故事主路径操作（页面 `airExpert`）
- **Then** 配置持久化或 mock 一致；Deferred 路由重定向 skill。

## US-AIR-03 配置模型与提示词

### TC-IMS-AIR-03-01-01 P0 主路径

- **Given** AIR 三叶；Deferred 页无菜单。
- **When** 用户按故事主路径操作（页面 `airCfg`）
- **Then** 配置持久化或 mock 一致；Deferred 路由重定向 skill。

