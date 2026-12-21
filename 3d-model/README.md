# Pie Vault — 3D-Printable Carrier (Bambu Lab H2S)

A zero-support, hardware-free, twist-lock **Pie Vault** sized specifically for the **Bambu Lab H2S** build volume (`340 × 320 × 340 mm`). No gluing split halves together—every part prints whole in a single piece.

## Files

- **`pie-vault-h2s.3mf`** — Ready-to-slice multi-object 3MF containing all 6 named parts oriented flat at `Z = 0` for zero supports.
- **`pie_vault.scad`** — Parametric OpenSCAD source if you want to tweak diameter, height, or clearances.
- **`build_3mf.py`** — Rebuilds `pie-vault-h2s.3mf`, validates mesh volume/dimensions/manifoldness, and renders previews.
- **`previews/`** — Rendered `assembled.png`, `exploded.png`, and `cross_section.png`.

## Dual-Mode Capacity

- **Internal Diameter:** `278 mm` (10.94") — fits standard 9" and 9.5" stoneware, glass, or metal pie plates.
- **Outer Footprint:** `Ø 309 mm × 155 mm` (fits H2S `320 mm` depth with 11 mm margin).
- **Mode A — 1 Tall Pie:** Leave out the mid-tier shelf → **`145 mm` (5.7")** unobstructed height (deep-dish lattice, meringue, mile-high cream pies).
- **Mode B — 2 Shorter Pies:** Drop the mid-tier shelf into the base → **`68 mm` (2.68")** bottom bay + **`72.5 mm` (2.85")** top bay (`262 mm` clear span between legs).

## Parts & Bambu Studio H2S Plate Layout

Open `pie-vault-h2s.3mf` in Bambu Studio and arrange across 3 plates (each object is already pre-rotated to its optimal zero-support print orientation):

| Object | Plate | Footprint (`X × Y × Z`) | Orientation Notes |
| --- | --- | --- | --- |
| `01_Base_Tray` | Plate 1 | `~298 × 298 × 28 mm` | Upright (bottom chamfer down) |
| `02_Mid_Tier_Shelf` | Plate 2 | `~276 × 276 × 72.5 mm` | Upside-down (deck flat on bed, legs straight up) |
| `03_Vault_Lid` | Plate 3 | `~309 × 309 × 144 mm` | Upside-down (roof flat on bed, collar up, ≤ 45° overhangs) |
| `04_Carry_Handle` | Plate 2 (or 4) | `~168 × 40 × 31 mm` | Flat on side for continuous filament strength; includes 2 keeper pins |
| `05_Safety_Lock_Keys_x4` | Plate 3 / corner | `4× keys` | Flat on bed |
| `06_Pie_Vault_Medallion` | Plate 3 / corner | `~88 × 88 × 7.7 mm` | Face-up — optional **filament color swap at Z = 6.5 mm** for raised **PIE VAULT 2027** lettering! |

## Recommended Print Settings

- **Filament:** **PETG** strongly recommended (impact-resistant for car transport + handles warm pies up to ~70°C). PLA+ works fine for cooled pies.
- **Supports:** **OFF** (every overhang, chamfer, bayonet ledge, and handle boss is ≤ 45°).
- **Layer Height:** `0.20 mm` (use `0.16 mm` on `06_Pie_Vault_Medallion` for super crisp text).
- **Wall Loops:** `4` (extra strength on bayonet lugs, shelf legs, and carry handle).
- **Infill:** `15% Gyroid` (use `25%–40%` on `04_Carry_Handle` and `05_Safety_Lock_Keys_x4`).
- **Brim:** Optional `5 mm` outer brim on `03_Vault_Lid` if printing PETG.

## Assembly (Zero Metal Hardware)

1. **Medallion:** Drop `06_Pie_Vault_Medallion` straight into the tapered center hole on top of the lid from the outside (add a tiny dab of CA glue if you want it permanent).
2. **Carry Handle:** Slide the two tenon feet of `04_Carry_Handle` down through the roof slots from the outside, then push the **2 keeper pins** straight through the cross-slots underneath the lid ceiling until snug.
3. **Loading Pies:** Place your pie (in its pie dish) inside `01_Base_Tray`. For 2 pies, lower `02_Mid_Tier_Shelf` down over the bottom pie (legs aligned between the 2 finger scoops) and place the second pie on the vented deck.
4. **Locking:** Align the lid's open collar notches with the 4 base lugs, lower the lid until seated, and **twist clockwise** until it hits the stop ribs.
5. **Transit Safety:** Drop the **4 safety keys** (`05_Safety_Lock_Keys_x4`) into the bayonet entry gaps so the lid cannot untwist in the car.

## Food-Safety Note

3D-printed containers are meant to carry pies **inside their own pie dishes** (or lined with parchment). Hand-wash gently with warm soapy water—do not put PLA in the dishwasher.

## Rebuilding

```bash
python3 3d-model/build_3mf.py
```
