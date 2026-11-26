#!/usr/bin/env python3
"""Assemble release-shenyu-ops / release-shenyu-system from Flyway branch delta (default V207–V249)."""
from __future__ import annotations

import os
import re
import subprocess
import sys
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
MIG_DIR = (
    ROOT
    / "football-backend-saas"
    / "football-module-ops"
    / "football-module-ops-server"
    / "src/main/resources/db/migration"
)
OUT_DIR = Path(__file__).resolve().parent
PATCH_DIR = ROOT / "scripts" / "integration-config"
RELEASE_DATE = os.environ.get("RELEASE_SQL_DATE", "20251126")
BRANCH = "feat/ops-operating-closure"

MIN_VERSION = int(os.environ.get("RELEASE_MIN_VERSION", "207"))
MAX_VERSION = int(os.environ.get("RELEASE_MAX_VERSION", "249"))
INCLUDE_MODIFIED = os.environ.get("RELEASE_INCLUDE_MODIFIED", "").lower() in ("1", "true", "yes")

# Whole-file system bundle (no per-statement ops split)
SYSTEM_ONLY_VERSIONS = {234, 238, 242, 246, 248, 249}

# Optional Flyway versions modified on branch vs parent main (not in default greenfield span)
MODIFIED_ON_BRANCH = (192, 205, 206)

SYSTEM_DB_MARKERS = (
    "`shenyu-system`.",
    "`shenyu-sys`.",
    "shenyu-system.",
    "shenyu-sys.",
)

SYSTEM_TABLE_HINTS = (
    "system_menu",
    "system_dict_type",
    "system_dict_data",
    "system_role_menu",
)

# Parent-repo patches appended after a Flyway version (idempotent; skip duplicates noted in README)
POST_PATCHES: tuple[tuple[int, str, str], ...] = (
    (
        225,
        "patch-company-asset-dicts-v223-v225-shenyu-sys.sql",
        "POST-V225 — dict backfill (idempotent; Flyway V223–V225 also seeds)",
    ),
    (
        227,
        "patch-company-asset-menu-rbac.sql",
        "POST-V227 — role_menu / user_type backfill (not fully in Flyway)",
    ),
    (
        239,
        "patch-dict-platform-slot-status-deprecate-legacy-shenyu-system.sql",
        "POST-V239 — deprecate legacy slot-status labels",
    ),
)

MANUAL_PATCH_ONLY = (
    # Duplicates Flyway V227; do not embed in bundle
    "patch-company-asset-menu-groups-v227.sql",
    # Local/dev mirrors of Flyway menus — source = submodule migration
    "patch-asset-trace-menu-v238-shenyu-system.sql",
    "patch-hide-slot-device-menu-v239-shenyu-system.sql",
    "patch-asset-trace-menu-sort-v246-shenyu-system.sql",
    "patch-miniprogram-menu-v248-shenyu-system.sql",
    "patch-ops-menu-icons-v249-shenyu-system.sql",
    "patch-dict-cloud-vendor-shenyu-sys.sql",
    "patch-dict-account-status-shenyu-system.sql",
    "patch-dict-platform-slot-shenyu-system.sql",
)


def version_sort_key(name: str) -> tuple[int, str]:
    m = re.match(r"V(\d+)__", name)
    return (int(m.group(1)) if m else 0, name)


def migration_files() -> list[Path]:
    extra: list[Path] = []
    if INCLUDE_MODIFIED:
        for v in MODIFIED_ON_BRANCH:
            for p in MIG_DIR.glob(f"V{v}__*.sql"):
                extra.append(p)
    files: list[Path] = []
    for p in MIG_DIR.glob("V*.sql"):
        m = re.match(r"V(\d+)__", p.name)
        if not m:
            continue
        v = int(m.group(1))
        if MIN_VERSION <= v <= MAX_VERSION:
            files.append(p)
    files.extend(extra)
    seen: set[str] = set()
    out: list[Path] = []
    for p in sorted(files, key=lambda x: version_sort_key(x.name)):
        if p.name in seen:
            continue
        seen.add(p.name)
        out.append(p)
    return out


def split_statements(text: str) -> list[str]:
    parts: list[str] = []
    buf: list[str] = []
    for line in text.splitlines():
        buf.append(line)
        if line.rstrip().endswith(";"):
            parts.append("\n".join(buf).strip())
            buf = []
    if buf:
        rest = "\n".join(buf).strip()
        if rest:
            parts.append(rest)
    return [
        p
        for p in parts
        if p and not all(l.strip().startswith("--") or not l.strip() for l in p.splitlines())
    ]


def is_system_statement(stmt: str) -> bool:
    if any(m in stmt for m in SYSTEM_DB_MARKERS):
        return True
    upper = stmt.upper()
    if "INSERT INTO" in upper or "UPDATE " in upper or "DELETE FROM" in upper:
        for t in SYSTEM_TABLE_HINTS:
            if re.search(rf"`{t}`|(?<![.\w]){t}\b", stmt):
                if "sys_dict_" not in stmt:
                    return True
    return False


def normalize_system_sql(sql: str) -> str:
    for old in ("`shenyu-sys`.", "`shenyu-system`.", "shenyu-sys.", "shenyu-system."):
        sql = sql.replace(old, "")
    return sql


def strip_cross_db_from_ops(sql: str) -> str:
    return sql


def version_label(path: Path) -> str:
    m = re.match(r"(V\d+)__", path.name)
    return m.group(1) if m else path.stem


def description_from_filename(path: Path) -> str:
    m = re.match(r"V\d+__(.+)\.sql", path.name)
    return m.group(1).replace("_", " ") if m else path.stem


def section_header(ver: str, desc: str, note: str = "") -> str:
    lines = [
        "",
        "-- " + "=" * 76,
        f"-- {ver} — {desc}",
    ]
    if note:
        lines.append(f"-- {note}")
    lines.append("-- " + "=" * 76)
    lines.append("")
    return "\n".join(lines)


def file_header(db: str, versions: list[str], ver_span: str) -> str:
    return f"""-- =============================================================================
-- Manual release SQL · database: {db}
-- Branch: {BRANCH} · Submodule migrations: {ver_span}
-- Generated: {date.today().isoformat()} by scripts/integration-config/release/_build_release_sql_20251126.py
-- Source SSOT: football-module-ops-server/src/main/resources/db/migration/
-- DO NOT run on wrong database. Review idempotency before production.
-- =============================================================================
SET NAMES utf8mb4;
"""


def append_patch(path: Path, label: str, note: str = "") -> str:
    if not path.is_file():
        return ""
    text = path.read_text(encoding="utf-8")
    lines = []
    for line in text.splitlines():
        s = line.strip().upper()
        if s.startswith("SET NAMES"):
            continue
        if s.startswith("USE "):
            continue
        lines.append(line)
    body = "\n".join(lines).strip()
    if not body:
        return ""
    hdr_note = note or "Supplement patch (parent repo; not Flyway)"
    return section_header(label, path.name, hdr_note) + body + "\n"


def submodule_merge_base() -> str | None:
    try:
        r = subprocess.run(
            ["git", "merge-base", "master", "HEAD"],
            cwd=ROOT / "football-backend-saas",
            capture_output=True,
            text=True,
            check=True,
        )
        return r.stdout.strip() or None
    except (subprocess.CalledProcessError, FileNotFoundError):
        return None


def git_added_versions() -> list[int]:
    base = submodule_merge_base()
    if not base:
        return []
    try:
        r = subprocess.run(
            [
                "git",
                "diff",
                base,
                "HEAD",
                "--name-status",
                "--",
                "football-module-ops/football-module-ops-server/src/main/resources/db/migration",
            ],
            cwd=ROOT / "football-backend-saas",
            capture_output=True,
            text=True,
            check=True,
        )
    except (subprocess.CalledProcessError, FileNotFoundError):
        return []
    versions: list[int] = []
    for line in r.stdout.splitlines():
        if not line.startswith("A\t"):
            continue
        name = line.split("\t", 1)[-1].split("/")[-1]
        m = re.match(r"V(\d+)__", name)
        if m:
            versions.append(int(m.group(1)))
    return versions


def post_patches_for(ver_num: int) -> str:
    chunks: list[str] = []
    for trigger, filename, note in POST_PATCHES:
        if trigger == ver_num:
            chunks.append(append_patch(PATCH_DIR / filename, f"POST-V{trigger}", note))
    return "".join(chunks)


def main() -> None:
    migs = migration_files()
    if not migs:
        print("No migration files in range; check MIG_DIR and MIN/MAX_VERSION", file=sys.stderr)
        sys.exit(1)

    versions = [version_label(p) for p in migs]
    ver_nums = [int(v[1:]) for v in versions]
    ver_span = f"V{min(ver_nums)}–V{max(ver_nums)}"
    if INCLUDE_MODIFIED:
        ver_span += " (+ modified V192/V205/V206)"

    ops_parts = [file_header("shenyu-ops", versions, ver_span)]
    sys_parts = [
        file_header("shenyu-system", versions, ver_span),
        "USE `shenyu-system`;\n",
    ]

    ops_manifest: list[str] = []
    sys_manifest: list[str] = []
    blocked: list[str] = []
    post_patch_manifest: list[str] = []

    for path in migs:
        ver = version_label(path)
        ver_num = int(ver[1:])
        desc = description_from_filename(path)
        raw = path.read_text(encoding="utf-8")
        if ver_num in SYSTEM_ONLY_VERSIONS:
            filtered = []
            for s in split_statements(raw):
                if not s.strip():
                    continue
                if s.strip().upper().startswith("SET NAMES"):
                    continue
                filtered.append(normalize_system_sql(s))
            sys_stmts = filtered
            ops_stmts = []
        else:
            stmts = split_statements(raw)
            ops_stmts = []
            sys_stmts = []
            for st in stmts:
                if is_system_statement(st):
                    sys_stmts.append(normalize_system_sql(st))
                else:
                    ops_stmts.append(strip_cross_db_from_ops(st))

        lead_comments = []
        for line in raw.splitlines():
            if line.strip().startswith("--"):
                lead_comments.append(line)
            elif not line.strip():
                continue
            else:
                break
        lead = "\n".join(lead_comments) + "\n" if lead_comments else ""

        if ops_stmts:
            ops_parts.append(section_header(ver, desc))
            if lead.strip():
                ops_parts.append(lead)
            ops_parts.append("\n\n".join(ops_stmts) + "\n")
            ops_manifest.append(ver)
        else:
            note = (
                "No shenyu-ops DDL (system-only migration)"
                if ver_num in SYSTEM_ONLY_VERSIONS
                else "No shenyu-ops DDL (system-only or DML-only in system DB)"
            )
            ops_parts.append(section_header(ver, desc, note))

        if sys_stmts:
            sys_parts.append(section_header(ver, desc))
            if lead.strip():
                sys_parts.append(lead)
            sys_parts.append("\n\n".join(sys_stmts) + "\n")
            sys_manifest.append(ver)
            patch_blob = post_patches_for(ver_num)
            if patch_blob:
                sys_parts.append(patch_blob)
                for trigger, filename, _ in POST_PATCHES:
                    if trigger == ver_num:
                        post_patch_manifest.append(f"POST-V{trigger}:{filename}")

        if ver in ("V234", "V238", "V246", "V248") and ver_num in SYSTEM_ONLY_VERSIONS and not sys_stmts:
            blocked.append(f"{ver}: expected system SQL but splitter found none — check migration file")

    v249 = MIG_DIR / "V249__ops_menu_icons.sql"
    if v249.is_file() and MAX_VERSION >= 249:
        v249_text = v249.read_text(encoding="utf-8")
        if "COLLATE utf8mb4_unicode_ci" not in v249_text:
            blocked.append("V249: missing COLLATE fix in Flyway source")
        if "V249" not in sys_manifest:
            blocked.append("V249: not classified as system — check splitter")

    ops_path = OUT_DIR / f"release-shenyu-ops-{RELEASE_DATE}.sql"
    sys_path = OUT_DIR / f"release-shenyu-system-{RELEASE_DATE}.sql"
    ops_path.write_text("\n".join(ops_parts).strip() + "\n", encoding="utf-8")
    sys_path.write_text("\n".join(sys_parts).strip() + "\n", encoding="utf-8")

    added = git_added_versions()
    print(f"Wrote {ops_path} ({len(ops_manifest)} versions with ops DDL)")
    print(f"Wrote {sys_path} ({len(sys_manifest)} system sections + {len(post_patch_manifest)} POST patches)")
    print(f"Version span: {ver_span}")
    print("OPS:", ", ".join(ops_manifest))
    print("SYS:", ", ".join(sys_manifest))
    if post_patch_manifest:
        print("POST:", ", ".join(post_patch_manifest))
    if added:
        print(f"Git-added migrations vs submodule/master: V{min(added)}–V{max(added)} ({len(added)} files)")
    print("Manual-only patches (not embedded; Flyway or duplicate):", ", ".join(MANUAL_PATCH_ONLY))
    if blocked:
        print("BLOCKED:", "; ".join(blocked))


if __name__ == "__main__":
    main()