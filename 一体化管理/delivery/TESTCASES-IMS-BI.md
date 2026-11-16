# TESTCASES-IMS-BI — 数据报表

## TC-P0-01

- **Given** R4 已登录
- **When** `GET /bi/report/preview`
- **Then** code=0 或 UI 含 报表预览


---

> **业务故事映射**（2026-10-01 自动生成 P0 主路径）

## US-BI-01 浏览标准报表清单

### TC-IMS-BI-01-01-01 P0 主路径

- **Given** BI/BI0 规格；走查 #17。
- **When** 用户按故事主路径操作（页面 `biList`）
- **Then** 列表/图表有 seed 或标准空态；筛选条统一。

## US-BI-02 设计报表布局

### TC-IMS-BI-02-01-01 P0 主路径

- **Given** BI/BI0 规格；走查 #17。
- **When** 用户按故事主路径操作（页面 `biDesign`）
- **Then** 列表/图表有 seed 或标准空态；筛选条统一。

## US-BI-03 打开 OPS 标准报表

### TC-IMS-BI-03-01-01 P0 主路径

- **Given** BI/BI0 规格；走查 #17。
- **When** 用户按故事主路径操作（页面 `bi0Report`）
- **Then** 列表/图表有 seed 或标准空态；筛选条统一。

## US-BI-04 配置数据大屏

### TC-IMS-BI-04-01-01 P0 主路径

- **Given** BI/BI0 规格；走查 #17。
- **When** 用户按故事主路径操作（页面 `bi0Screen`）
- **Then** 列表/图表有 seed 或标准空态；筛选条统一。

## US-BI-05 预览报表结果

### TC-IMS-BI-05-01-01 P0 主路径

- **Given** BI/BI0 规格；走查 #17。
- **When** 用户按故事主路径操作（页面 `biPreview`）
- **Then** 列表/图表有 seed 或标准空态；筛选条统一。

