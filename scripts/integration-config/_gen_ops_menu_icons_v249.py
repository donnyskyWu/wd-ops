#!/usr/bin/env python3
"""Generate V249 ops menu icon patch + update seed SQL files."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MAP_PATH = ROOT / "scripts/integration-config/ops-menu-icon-map-v249.json"
icon_map = {int(k): v for k, v in json.loads(MAP_PATH.read_text(encoding="utf-8")).items()}

before = {
    6100: "ep:data-analysis",
    6168: "ep:document",
    6101: "ep:folder",
    6102: "ep:folder",
    6103: "ep:folder",
    6104: "ep:folder",
    6105: "ep:folder",
    6106: "ep:folder",
    6107: "ep:folder",
    6108: "ep:box",
    6109: "ep:folder",
    6110: "ep:folder",
}
for i in range(6111, 6168):
    before[i] = "ep:document"
before.update(
    {
        6175: "ep:document",
        6436: "ep:odometer",
        6460: "ep:folder",
        6461: "ep:folder",
        6462: "ep:folder",
        6463: "ep:folder",
        6437: "ep:user",
        6438: "ep:cpu",
        6439: "ep:monitor",
        6440: "ep:chrome-filled",
        6411: "ep:share",
        6412: "ep:link",
        6413: "",
        6472: "ep:cellphone",
        6471: "ep:connection",
        6194: "ep:calendar",
        6421: "ep:aim",
        6430: "ep:message",
        6431: "ep:document",
        6432: "ep:trend-charts",
        6433: "ep:calendar",
        6434: "ep:warning",
        6435: "ep:notebook",
        6464: "ep:cellphone",
        6470: "ep:data-analysis",
        6420: "ep:document",
        6401: "ep:document",
    }
)

lines = [
    "-- Ops 运营数据菜单图标差异化（仅 icon 字段）",
    "-- SSOT map: scripts/integration-config/ops-menu-icon-map-v249.json",
    "-- 目标库: shenyu-system（手工执行时 USE shenyu-system;）",
    "SET NAMES utf8mb4;",
    "",
    "BEGIN;",
    "",
    "DROP TEMPORARY TABLE IF EXISTS ops_menu_icon_v249;",
    "CREATE TEMPORARY TABLE ops_menu_icon_v249 (id BIGINT NOT NULL PRIMARY KEY, icon VARCHAR(64) NOT NULL);",
    "INSERT INTO ops_menu_icon_v249 (id, icon) VALUES",
]
vals = [f"    ({mid}, '{icon}')" for mid, icon in sorted(icon_map.items())]
lines.append(",\n".join(vals) + ";")
lines.extend(
    [
        "",
        "UPDATE system_menu m",
        "INNER JOIN ops_menu_icon_v249 p ON p.id = m.id",
        "SET m.icon = p.icon, m.updater = 'patch-v249', m.update_time = NOW()",
        "WHERE m.deleted = b'0'\n"
        "  AND (m.icon IS NULL OR m.icon COLLATE utf8mb4_unicode_ci <> p.icon COLLATE utf8mb4_unicode_ci);",
        "",
        "COMMIT;",
        "",
    ]
)

patch = ROOT / "scripts/integration-config/patch-ops-menu-icons-v249-shenyu-system.sql"
patch.write_text("\n".join(lines), encoding="utf-8")

fly_text = "\n".join(lines).replace(
    "UPDATE system_menu m", "UPDATE `shenyu-system`.system_menu m"
)
fly_path = (
    ROOT
    / "football-backend-saas/football-module-ops/football-module-ops-server/src/main/resources/db/migration/V249__ops_menu_icons.sql"
)
fly_header = [
    "-- V249：运营数据（6100 子树）菜单图标差异化；仅更新 system_menu.icon",
    "-- Map: scripts/integration-config/ops-menu-icon-map-v249.json",
    "",
]
fly_path.write_text("\n".join(fly_header) + fly_text + "\n", encoding="utf-8")


def patch_sql_icons(path: Path) -> int:
    if not path.exists():
        return 0
    text = path.read_text(encoding="utf-8")
    count = 0
    out_lines = []
    for line in text.splitlines():
        m = re.search(r"\b(\d{4}),\s*'", line)
        if m and int(m.group(1)) in icon_map:
            mid = int(m.group(1))
            pat = re.compile(
                rf"(\b{mid},.*?,\s*'[^']*',\s*)'([^']*)'(\s*,\s*(?:'[^']*'|NULL))",
            )
            line2 = pat.sub(rf"\1'{icon_map[mid]}'\3", line, count=1)
            if line2 != line:
                count += 1
                line = line2
        out_lines.append(line)
    path.write_text(
        "\n".join(out_lines) + ("\n" if text.endswith("\n") else ""),
        encoding="utf-8",
    )
    return count


for rel in [
    "scripts/integration-config/seed-oa-system-menu.sql",
    "scripts/integration-config/ops-greenfield-sources/system/01_baseline_ops_menus.sql",
    "docs/deploy/ops-greenfield-production/sql/02-shenyu-system-menus.sql",
]:
    n = patch_sql_icons(ROOT / rel)
    print(f"{rel}: {n} lines updated")

rows = []
for mid in sorted(icon_map):
    b = before.get(mid, "(env)")
    a = icon_map[mid]
    if b != a:
        rows.append((mid, b, a))

doc = [
    "# 运营数据菜单图标映射（V249）",
    "",
    "适用：`shenyu-system.system_menu` 下运营数据（id=6100）子树。",
    "仅改 `icon` 字段，不改 path/permission。",
    "",
    "## 执行",
    "",
    "- Flyway：`V249__ops_menu_icons.sql`",
    "- 手工：`scripts/integration-config/patch-ops-menu-icons-v249-shenyu-system.sql`",
    "- JSON SSOT：`scripts/integration-config/ops-menu-icon-map-v249.json`",
    "",
    "## 变更一览",
    "",
    "| id | 变更前 | 变更后 |",
    "| ---: | --- | --- |",
]
for mid, b, a in rows:
    doc.append(f"| {mid} | `{b}` | `{a}` |")

doc_path = ROOT / "docs/delivery/OPS-MENU-ICON-MAP-V249.md"
doc_path.write_text("\n".join(doc) + "\n", encoding="utf-8")
print(f"patch: {patch}")
print(f"flyway: {fly_path}")
print(f"doc rows: {len(rows)}")