#!/usr/bin/env python3
"""
Exports every printable Pie Vault part from OpenSCAD, validates watertightness,
volume, and Bambu Lab H2S build-volume fit (340 x 320 x 340 mm), packages all
named objects into a single multi-object 3MF file (pie-vault-h2s.3mf), and
renders inspection PNG previews.
"""

from __future__ import annotations

import math
import os
import struct
import subprocess
import tempfile
import zipfile
from collections import Counter
from pathlib import Path
from xml.sax.saxutils import escape

ROOT = Path(__file__).resolve().parent
SCAD_FILE = ROOT / "pie_vault.scad"
OUT_3MF = ROOT / "pie-vault-h2s.3mf"
PREVIEW_DIR = ROOT / "previews"

H2S_MAX_X = 340.0
H2S_MAX_Y = 320.0
H2S_MAX_Z = 340.0

# (scad part, 3mf object name, material_idx, plate layout (tx, ty))
# Arranged cleanly with zero overlap so Bambu Studio opens cleanly and users
# can either print plate-by-plate or auto-arrange across 3 H2S plates.
PARTS = [
    ("base",      "01_Base_Tray",           0, (170.0, 160.0)),
    ("shelf",     "02_Mid_Tier_Shelf",      1, (540.0, 160.0)),
    ("lid",       "03_Vault_Lid",           1, (170.0, 520.0)),
    ("handle",    "04_Carry_Handle",        3, (540.0, 470.0)),
    ("keys",      "05_Safety_Lock_Keys_x4", 2, (540.0, 590.0)),
    ("medallion", "06_Pie_Vault_Medallion", 2, (540.0, 360.0)),
]

MATERIALS = [
    ("Terracotta_Crust", "#B34722"),
    ("Cream_Parchment",  "#F2E7D5"),
    ("Butter_Gold",      "#B97B12"),
    ("Espresso_Walnut",  "#5C3828"),
]


def run_openscad_stl(part_name: str, stl_path: Path) -> None:
    cmd = [
        "openscad",
        "--export-format", "binstl",
        "-o", str(stl_path),
        "-D", f'part="{part_name}"',
        str(SCAD_FILE),
    ]
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode != 0:
        raise RuntimeError(f"OpenSCAD failed for {part_name}:\n{res.stderr}\n{res.stdout}")
    if not stl_path.exists() or stl_path.stat().st_size == 0:
        raise RuntimeError(f"Empty STL produced for {part_name}")


def read_binary_stl(stl_path: Path):
    data = stl_path.read_bytes()
    tri_count = struct.unpack_from("<I", data, 80)[0]
    expected = 84 + tri_count * 50
    if len(data) != expected:
        raise ValueError(f"Unexpected STL length for {stl_path.name}: {len(data)} != {expected}")

    vert_map: dict[tuple[float, float, float], int] = {}
    verts: list[tuple[float, float, float]] = []
    tris: list[tuple[int, int, int]] = []
    edge_counts: Counter[tuple[int, int]] = Counter()
    signed_vol = 0.0

    min_x = min_y = min_z = math.inf
    max_x = max_y = max_z = -math.inf

    offset = 84
    for _ in range(tri_count):
        vals = struct.unpack_from("<12fH", data, offset)
        offset += 50
        p1 = (vals[3], vals[4], vals[5])
        p2 = (vals[6], vals[7], vals[8])
        p3 = (vals[9], vals[10], vals[11])

        idxs = []
        for p in (p1, p2, p3):
            if any(math.isnan(c) or math.isinf(c) for c in p):
                raise ValueError(f"NaN/Inf vertex in {stl_path.name}")
            # Snap to 1e-4 mm for reliable vertex deduplication
            key = (round(p[0], 4), round(p[1], 4), round(p[2], 4))
            idx = vert_map.get(key)
            if idx is None:
                idx = len(verts)
                vert_map[key] = idx
                verts.append(key)
                if key[0] < min_x: min_x = key[0]
                if key[1] < min_y: min_y = key[1]
                if key[2] < min_z: min_z = key[2]
                if key[0] > max_x: max_x = key[0]
                if key[1] > max_y: max_y = key[1]
                if key[2] > max_z: max_z = key[2]
            idxs.append(idx)

        i1, i2, i3 = idxs
        if i1 == i2 or i2 == i3 or i3 == i1:
            continue
        tris.append((i1, i2, i3))

        a, b, c = verts[i1], verts[i2], verts[i3]
        signed_vol += (
            a[0] * (b[1] * c[2] - b[2] * c[1])
            - a[1] * (b[0] * c[2] - b[2] * c[0])
            + a[2] * (b[0] * c[1] - b[1] * c[0])
        ) / 6.0

        for u, v in ((i1, i2), (i2, i3), (i3, i1)):
            edge_counts[(u, v) if u < v else (v, u)] += 1

    non_manifold = sum(1 for c in edge_counts.values() if c != 2)
    bbox = (max_x - min_x, max_y - min_y, max_z - min_z)
    bounds = (min_x, min_y, min_z, max_x, max_y, max_z)
    return verts, tris, signed_vol, non_manifold, bbox, bounds


def write_3mf(part_meshes, out_path: Path) -> None:
    content_types = """<?xml version="1.0" encoding="UTF-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>
</Types>
"""
    rels = """<?xml version="1.0" encoding="UTF-8"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Target="/3D/3dmodel.model" Id="rel0" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>
</Relationships>
"""
    lines = [
        '<?xml version="1.0" encoding="UTF-8"?>',
        '<model unit="millimeter" xml:lang="en-US" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02">',
        '  <metadata name="Title">Pie Vault — Bambu Lab H2S Edition (2027)</metadata>',
        '  <metadata name="Description">Dual-mode zero-support pie carrier for 1 tall pie or 2 shorter pies. Sized for Bambu Lab H2S (340 x 320 x 340 mm).</metadata>',
        '  <metadata name="Application">Pie Vault Parametric CAD (OpenSCAD)</metadata>',
        '  <resources>',
        '    <basematerials id="1">',
    ]
    for mat_name, mat_color in MATERIALS:
        lines.append(f'      <base name="{escape(mat_name)}" displaycolor="{mat_color}"/>')
    lines.append('    </basematerials>')

    build_items = []
    for obj_id, (obj_name, mat_idx, layout_xy, verts, tris, bounds) in enumerate(part_meshes, start=2):
        min_x, min_y, min_z, max_x, max_y, _ = bounds
        cx = (min_x + max_x) / 2.0
        cy = (min_y + max_y) / 2.0
        # Shift local mesh so it is centered in XY and resting squarely on Z = 0
        lines.append(f'    <object id="{obj_id}" name="{escape(obj_name)}" type="model" pid="1" pindex="{mat_idx}">')
        lines.append('      <mesh>')
        lines.append('        <vertices>')
        for x, y, z in verts:
            lines.append(f'          <vertex x="{x - cx:.4f}" y="{y - cy:.4f}" z="{z - min_z:.4f}"/>')
        lines.append('        </vertices>')
        lines.append('        <triangles>')
        for v1, v2, v3 in tris:
            lines.append(f'          <triangle v1="{v1}" v2="{v2}" v3="{v3}"/>')
        lines.append('        </triangles>')
        lines.append('      </mesh>')
        lines.append('    </object>')

        tx, ty = layout_xy
        build_items.append(f'    <item objectid="{obj_id}" transform="1 0 0 0 1 0 0 0 1 {tx:.2f} {ty:.2f} 0"/>')

    lines.append('  </resources>')
    lines.append('  <build>')
    lines.extend(build_items)
    lines.append('  </build>')
    lines.append('</model>')
    model_xml = "\n".join(lines) + "\n"

    with zipfile.ZipFile(out_path, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as zf:
        zf.writestr("[Content_Types].xml", content_types)
        zf.writestr("_rels/.rels", rels)
        zf.writestr("3D/3dmodel.model", model_xml)


def render_previews() -> None:
    PREVIEW_DIR.mkdir(parents=True, exist_ok=True)
    views = [
        ("assembled.png",     "assembly",      "0,0,90,62,0,35,680"),
        ("exploded.png",      "exploded",      "0,0,155,66,0,35,980"),
        ("cross_section.png", "cross_section", "0,0,85,78,0,0,540"),
    ]
    for fname, part_mode, cam in views:
        out_png = PREVIEW_DIR / fname
        cmd = [
            "openscad",
            "--render",
            "--colorscheme=Cornfield",
            "--imgsize=1200,900",
            f"--camera={cam}",
            "-D", f'part="{part_mode}"',
            "-o", str(out_png),
            str(SCAD_FILE),
        ]
        res = subprocess.run(cmd, capture_output=True, text=True)
        if res.returncode != 0:
            raise RuntimeError(f"Preview render failed for {fname}:\n{res.stderr}")
        print(f"Rendered preview: {out_png.name} ({out_png.stat().st_size // 1024} KB)")


def main() -> None:
    part_meshes = []
    with tempfile.TemporaryDirectory(prefix="pie_vault_") as td:
        tmp = Path(td)
        print(f"Building Pie Vault 3MF for Bambu Lab H2S ({H2S_MAX_X:.0f} x {H2S_MAX_Y:.0f} x {H2S_MAX_Z:.0f} mm)...")
        for part_key, obj_name, mat_idx, layout_xy in PARTS:
            stl_path = tmp / f"{part_key}.stl"
            print(f"  Exporting {obj_name} ({part_key})...")
            run_openscad_stl(part_key, stl_path)
            verts, tris, vol_mm3, non_manifold, bbox, bounds = read_binary_stl(stl_path)
            dx, dy, dz = bbox
            fits_h2s = dx <= H2S_MAX_X and dy <= H2S_MAX_Y and dz <= H2S_MAX_Z
            print(
                f"    -> {dx:.1f} x {dy:.1f} x {dz:.1f} mm | "
                f"tris={len(tris)} | vol={vol_mm3 / 1000:.1f} cm3 | "
                f"non_manifold_edges={non_manifold} | fits_H2S={fits_h2s}"
            )
            if not fits_h2s:
                raise RuntimeError(f"{obj_name} exceeds H2S build volume!")
            if vol_mm3 <= 0:
                raise RuntimeError(f"{obj_name} has non-positive volume ({vol_mm3})!")
            if non_manifold != 0:
                raise RuntimeError(f"{obj_name} has {non_manifold} non-manifold edges!")
            part_meshes.append((obj_name, mat_idx, layout_xy, verts, tris, bounds))

    write_3mf(part_meshes, OUT_3MF)
    print(f"\nWrote {OUT_3MF} ({OUT_3MF.stat().st_size / 1024:.1f} KB, {len(part_meshes)} objects)")

    if os.environ.get("SKIP_PREVIEWS") != "1":
        print("\nRendering visual inspection previews...")
        render_previews()


if __name__ == "__main__":
    main()
