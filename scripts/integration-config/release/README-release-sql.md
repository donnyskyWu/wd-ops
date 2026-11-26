# Manual SQL release — `feat/ops-operating-closure`

**Full branch DB delta** for an unpublished server: Flyway **V207–V249** (43 versions) from submodule `football-module-ops-server`, split into `shenyu-ops` and `shenyu-system`, plus **POST** parent patches.

| File | Database | Purpose |
|------|----------|---------|
| `release-shenyu-ops-20251126.sql` | `shenyu-ops` | DDL/DML on ops tables, indexes, `sys_dict_*` mirrors |
| `release-shenyu-system-20251126.sql` | `shenyu-system` | Menus, dicts, `role_menu`, split segments + POST patches |

**Regenerate:** `python scripts/integration-config/release/_build_release_sql_20251126.py`  
Env overrides: `RELEASE_MIN_VERSION`, `RELEASE_MAX_VERSION`, `RELEASE_SQL_DATE`, `RELEASE_INCLUDE_MODIFIED=1` (adds changed **V192/V205/V206**).

> **Deprecation:** An earlier pack built with **V230–V249 only** is superseded by this **V207–V249** bundle. Do not mix partial applies; pick one baseline strategy below.

## Prerequisites

| Scenario | Assumption | Apply |
|----------|------------|--------|
| **Greenfield / empty ops** | No ops Flyway history | Both release files **in full** (V207–V249). |
| **Prod-like, parent `main` schema** | `shenyu-ops` at **≤ V206** (no operating-closure tables) | Both release files **in full** (V207–V249). |
| **Partial dev DB** | Already applied **V207–V229** manually/Flyway | **Do not** re-run V207–V229; extract **V230–V249** sections only (or restore from backup and run full bundle). |
| **Submodule drift** | V228–V249 may be **uncommitted** in submodule | Release SQL is built from **working tree** files on disk (same as deploy artifact for this branch). |

Always **backup** `shenyu-ops` and `shenyu-system` before apply.

### 生产仅上过「投产比」SQL 时

| 问题 | 说明 |
|------|------|
| **投产比** | 已在 `docs/delivery/handover/sql-release-20261105/`（`roi_*`、菜单 6147/6291–6295）。**本 release 不重复 ROI**，也勿再跑投产包。 |
| **公司资产管理** | **包含**于本 bundle（V221–V227、V230+；菜单 6108、6436–6475 等）。 |
| **目标 + 工作汇报** | **包含**（V210/V215–V219 目标；V213/V220 汇报；菜单 6421/6401、6430–6435）。 |
| **出口线路 / 域名** | **包含**（V211–V212/V226；菜单 6410–6417）。 |
| **任务 / 内容计划** | Bundle 含 **V208–V209 / V214 表结构扩展**；侧栏菜单 **6194（任务）、6121（计划）** 依赖 **V179–V206** 基座（本包不 INSERT）。 |
| **前置校验** | 若库上只有 **ROI minimal**、没有 `oa_work_task_*` / `oa_content_plan` 等表，直接跑 V207 段会 **ALTER 失败**。需先补齐至 **V206**（或绿厂全量 Flyway），再执行本两份 release。 |

Parent **seed** scripts (`seed-ops-six-roles-*.sql`, `seed-local-shenyu-match*.sql`, etc.) are **local/test only** — not part of this release pack.

## Apply order

1. `release-shenyu-ops-20251126.sql` → `shenyu-ops`
2. `release-shenyu-system-20251126.sql` → `shenyu-system` (includes POST patches after V225, V227, V239)
3. **Re-login** admin users (menu tree + dict cache)

### MySQL CLI

```bash
mysql --host=<HOST> -u<USER> -p shenyu-ops    < scripts/integration-config/release/release-shenyu-ops-20251126.sql
mysql --host=<HOST> -u<USER> -p shenyu-system < scripts/integration-config/release/release-shenyu-system-20251126.sql
```

PowerShell:

```powershell
Get-Content scripts/integration-config/release/release-shenyu-ops-20251126.sql -Raw    | mysql --host=127.0.0.1 -uroot -p shenyu-ops
Get-Content scripts/integration-config/release/release-shenyu-system-20251126.sql -Raw | mysql --host=127.0.0.1 -uroot -p shenyu-system
```

## Version coverage (generated 2026-11-26)

| | Versions |
|---|----------|
| **Ops file (with DDL)** | V207, V208, V209, V210, V211, V212, V214, V215, V216, V218, V219, V222, V223, V224, V225, V226, V228, V229, V230, V231, V232, V233, V235, V236, V237, V239, V240, V241, V243, V244, V245, V247 |
| **Ops placeholders (system-only)** | V213, V217, V220, V221, V227, V234, V238, V242, V246, V248, V249 |
| **System file** | V207, V210, V211, V212, V213, V214, V215, V217, V220, V221, V222, V223, V224, V225, V227, V229, V232, V233, V234, V235, V237, V238, V239, V242, V245, V246, V248, V249 |
| **POST (parent patches)** | POST-V225 dict backfill · POST-V227 RBAC · POST-V239 slot-status deprecation |

**Split migrations** (ops + system segments): V207, V210–V215, V222–V225, V229, V232–V233, V235, V237, V239, V245.

**Committed on branch vs submodule `master` (git):** V207–V227 added; V192/V205/V206 modified (use `RELEASE_INCLUDE_MODIFIED=1` only if those rewrites must ship).

## Added vs old V230–V249-only pack

| Added in full-span pack | Notes |
|-------------------------|--------|
| **V207–V229** | Operating model: goals, reports, company assets (device/server/website), menus V217–V227, IP group / ledger |
| **POST-V225** | `patch-company-asset-dicts-v223-v225-shenyu-sys.sql` (idempotent dict catch-up) |
| **POST-V227** | `patch-company-asset-menu-rbac.sql` (`role_menu` / `user_type` — not fully in Flyway) |
| V230–V249 | Same as previous pack (slot device, trace analysis, miniprogram, icons, etc.) |

## Warnings

| Topic | Detail |
|-------|--------|
| **Idempotency** | Flyway scripts use `IF NOT EXISTS` / `NOT EXISTS`; POST patches are idempotent. Still review on non-empty prod. |
| **POST-V225 / POST-V227** | Overlap Flyway V223–V227; safe to re-run; omit POST sections only if you are certain Flyway + role grants already applied. |
| **POST-V239** | Labels legacy platform-slot dict rows `[deprecated-ADR-107-phone-slot-UI]`. |
| **V249 collation** | Icon updates use `COLLATE utf8mb4_unicode_ci` on `system_menu.icon`. |
| **V239 menu** | Hides menu `6464` (`visible=0`) for phone-slot model (ADR-107). |
| **Cross-db Flyway** | Sources use `` `shenyu-system` ``; release system file uses `USE shenyu-system` + unqualified tables. |
| **Manual-only patches** | Not embedded (Flyway SSOT or duplicate of V227): `patch-company-asset-menu-groups-v227.sql`, `patch-*-v238|239|246|248|249-*.sql`, `patch-dict-cloud-vendor-shenyu-sys.sql`, `patch-dict-account-status-shenyu-system.sql`, `patch-dict-platform-slot-shenyu-system.sql`. Run standalone only if you skip this bundle and apply migrations piecemeal. |

## Optional: `flyway_schema_history` (`shenyu-ops` only)

If production uses Flyway on **`shenyu-ops`** and you applied SQL **instead of** starting the ops app:

- Insert history for **V207–V249** except versions with **no** ops DDL: V213, V217, V220, V221, V227, V234, V238, V242, V246, V248, V249.
- Pattern: `scripts/integration-config/ops-flyway-record-history.sql` (`INSERT … WHERE NOT EXISTS`).
- **Do not** insert Flyway history on `shenyu-system`.

If the next deploy runs Flyway against JDBC with both DBs (dev-style), you may let the app migrate instead — production normally uses these release files only.

## Scope

- Submodule SSOT: `football-backend-saas/.../db/migration/V207__*` … `V249__*`.
- Parent repo `patch-company-asset-*` embedded only where noted (POST-V225/V227); menu-groups-v227 duplicates V227 Flyway — **not** embedded.