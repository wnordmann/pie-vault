// =====================================================================
//  PIE VAULT — Bambu Lab H2S Edition (340 x 320 x 340 mm)
//  Dual-mode zero-support, hardware-free 3D-printable pie carrier:
//    • Mode A (no shelf): 1 tall pie up to 145 mm (5.7") tall
//    • Mode B (with shelf): 2 shorter pies (68 mm bottom + 72.5 mm top)
//
//  Designed for PETG or PLA+, 0.20 mm layers, 4 walls, SUPPORTS: OFF.
//  Set `part` to: "assembly" | "exploded" | "cross_section" |
//                 "base" | "shelf" | "lid" | "handle" | "keys" | "medallion"
// =====================================================================

part = "assembly";

// --- Core Parametric Dimensions (mm) ---
eps = 0.2;

// Internal pie bay
r_pie_in   = 139.0;    // 278 mm (10.94") internal clear diameter
wall_t     = 4.0;
r_body_out = r_pie_in + wall_t; // 143.0 mm (286 mm OD)
floor_t    = 5.0;
roof_t     = 5.0;

// Base tray (upright Z = 0..28)
base_h     = 28.0;
lug_r_out  = 149.0;    // Protrudes 6 mm from body wall
lug_arc    = 14.0;     // Angular width of each bayonet lug (deg)
lug_z0     = 19.0;
lug_z1     = 24.5;

// Dual-tier heights (inside cavity Z = 5..150 => 145 mm total)
vault_h       = 155.0; // Total assembled height (Z = 0..155)
shelf_leg_h   = 68.0;  // Bottom bay clear height (Z = 5..73)
shelf_deck_t  = 4.5;   // Deck thickness (Z = 73..77.5); top bay = 72.5 mm
shelf_clear_r = 1.2;   // Radial clearance inside base/lid
shelf_r_out   = r_pie_in - shelf_clear_r; // 137.8 mm
shelf_leg_t   = 6.8;
shelf_r_in    = shelf_r_out - shelf_leg_t; // 131.0 mm (262 mm clear span)

// Lid & bayonet collar (upright Z = 11..155 => 144 mm tall)
lid_z_bot       = 11.0;
lid_h           = vault_h - lid_z_bot; // 144.0 mm
collar_r_in     = 149.6;  // 0.6 mm clearance over lug_r_out (149.0)
collar_wall_t   = 4.9;
collar_r_out    = collar_r_in + collar_wall_t; // 154.5 mm (309 mm OD < 320 mm H2S!)
collar_band_h   = 20.0;   // Straight collar section height (Z_print = 124..144)
ledge_r_in      = 143.6;  // 0.6 mm clearance outside base body (143.0)
ledge_h         = 8.0;    // Locking ledge vertical thickness (Z_upright = 11..19)

// Bayonet angles per 90° quadrant (twist CW to lock)
// Entry gap: -30..-12 deg (18 deg wide for 14 deg lug)
// Locking ledge: -12..+10 deg (22 deg wide)
// Stop rib: +10..+14 deg (stops lug squarely at 0 deg)
entry_a0 = -30.0;
entry_a1 = -12.0;
ledge_a0 = -12.0;
ledge_a1 =  10.0;
stop_a0  =  10.0;
stop_a1  =  14.0;

// Medallion port (centered in lid roof, drops in from top)
med_top_r   = 42.0;  // 84 mm top OD
med_bot_r   = 37.0;  // 74 mm bottom ID (5 mm taper over 5 mm roof = 45 deg!)
med_clear   = 0.35;

// Carry handle anchor slots (spaced +/- 74 mm along X)
handle_span_x = 74.0;
slot_w        = 22.0; // along Y
slot_t        = 12.0; // along X
tenon_clear   = 0.4;
pin_slot_w    = 8.4;  // along Y
pin_slot_h    = 5.4;  // along Z

// =====================================================================
//  Utility Helpers
// =====================================================================

module arc_prism(r_in, r_out, a0, a1, h, steps = 24) {
    pts_out = [for (i = [0:steps]) let (a = a0 + (a1 - a0) * i / steps) [r_out * cos(a), r_out * sin(a)]];
    pts_in  = [for (i = [steps:-1:0]) let (a = a0 + (a1 - a0) * i / steps) [r_in * cos(a), r_in * sin(a)]];
    linear_extrude(height = h, convexity = 4)
        polygon(concat(pts_out, pts_in));
}

// Tapered 45° ramp under an arc ledge (prints cleanly without supports)
module arc_taper(r_base, r_tip, a0, a1, z_base, z_tip, steps = 16) {
    hull() {
        translate([0, 0, z_base])
            arc_prism(min(r_base, r_tip) - 0.1, r_base, a0, a1, 0.2, steps);
        translate([0, 0, z_tip - 0.2])
            arc_prism(min(r_base, r_tip), r_tip, a0, a1, 0.2, steps);
    }
}

module rounded_rect_2d(w, h, r) {
    hull() {
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * (w/2 - r), sy * (h/2 - r)])
                circle(r = r, $fn = 24);
        }
    }
}

// =====================================================================
//  01_Base_Tray (Prints upright, Z = 0..28 mm)
// =====================================================================

module base_tray() {
    difference() {
        union() {
            // Main outer shell with anti-elephant-foot bottom chamfer
            cylinder(h = 1.5, r1 = r_body_out - 1.5, r2 = r_body_out, $fn = 128);
            translate([0, 0, 1.5])
                cylinder(h = base_h - 1.5, r = r_body_out, $fn = 128);

            // 4 external bayonet lugs with 45° self-supporting underside bevels
            for (q = [0:3]) {
                rotate([0, 0, q * 90]) {
                    a0 = -lug_arc / 2;
                    a1 =  lug_arc / 2;
                    // Underside ramp (R 142.8 -> 149.0 over Z 12.8..19.0)
                    hull() {
                        translate([0, 0, 12.8])
                            arc_prism(r_body_out - 1.0, r_body_out, a0, a1, 0.3, 10);
                        translate([0, 0, lug_z0 - 0.2])
                            arc_prism(r_body_out - 1.0, lug_r_out, a0, a1, 0.3, 10);
                    }
                    // Main lug body
                    translate([0, 0, lug_z0])
                        arc_prism(r_body_out - 1.0, lug_r_out, a0, a1, lug_z1 - lug_z0, 12);
                    // Gentle lead-in chamfer on top outer edge
                    hull() {
                        translate([0, 0, lug_z1 - 0.2])
                            arc_prism(r_body_out - 1.0, lug_r_out, a0, a1, 0.2, 10);
                        translate([0, 0, lug_z1 + 1.0])
                            arc_prism(r_body_out - 1.0, r_body_out, a0, a1, 0.2, 10);
                    }
                }
            }
        }

        // Hollow interior cavity
        translate([0, 0, floor_t])
            cylinder(h = base_h, r = r_pie_in, $fn = 128);

        // Two ergonomic finger-scoop cutouts at 45° & 225° (clear of lugs)
        for (a = [45, 225]) {
            rotate([0, 0, a])
                translate([r_body_out - 2.0, 0, base_h + 2.0])
                    rotate([0, 90, 0])
                        scale([1.0, 2.2, 1.0])
                            cylinder(h = 16, r = 12, center = true, $fn = 48);
        }

        // Small alignment tick notches inside floor edge to guide shelf legs
        for (q = [0:3]) {
            rotate([0, 0, q * 90 + 45])
                translate([0, 0, floor_t - 0.7])
                    arc_prism(r_pie_in - 18, r_pie_in - 10, -1.2, 1.2, 1.0, 4);
        }
    }

    // Concentric low-profile anti-slide pie centering rings on floor
    for (ring_r = [110, 124]) {
        translate([0, 0, floor_t - 0.2])
            difference() {
                cylinder(h = 1.4, r = ring_r + 1.4, $fn = 112);
                translate([0, 0, -eps])
                    cylinder(h = 1.4 + 2*eps, r = ring_r - 1.4, $fn = 112);
            }
    }
}

// =====================================================================
//  02_Mid_Tier_Shelf (Shown in PRINT orientation: deck flat at Z = 0,
//  4 perimeter legs extending UP to Z = 72.5 mm. Zero overhangs!)
// =====================================================================

module mid_tier_shelf_print() {
    difference() {
        union() {
            // Solid flat deck on build plate (Z = 0..4.5 mm)
            cylinder(h = shelf_deck_t, r = shelf_r_out, $fn = 128);

            // 4 sturdy curved perimeter legs rising from Z = 4.5 to 72.5 mm
            for (q = [0:3]) {
                rotate([0, 0, q * 90 + 45]) {
                    leg_a = 20.0;
                    // Gusseted base root joining leg to deck
                    translate([0, 0, shelf_deck_t - 0.2])
                        arc_prism(shelf_r_in - 3.0, shelf_r_out, -leg_a/2, leg_a/2, 2.2, 16);
                    hull() {
                        translate([0, 0, shelf_deck_t + 1.8])
                            arc_prism(shelf_r_in - 3.0, shelf_r_out, -leg_a/2, leg_a/2, 0.2, 16);
                        translate([0, 0, shelf_deck_t + 5.0])
                            arc_prism(shelf_r_in, shelf_r_out, -leg_a/2, leg_a/2, 0.2, 16);
                    }
                    // Main leg column
                    translate([0, 0, shelf_deck_t])
                        arc_prism(shelf_r_in, shelf_r_out, -leg_a/2, leg_a/2, shelf_leg_h, 16);
                }
            }

            // Subtle stiffening ring connecting inner face of deck edge
            translate([0, 0, shelf_deck_t - 0.2])
                difference() {
                    cylinder(h = 2.0, r = shelf_r_out, $fn = 128);
                    translate([0, 0, -eps])
                        cylinder(h = 2.0 + 2*eps, r = shelf_r_in, $fn = 128);
                }
        }

        // 8 pie-slice ventilation slots (keeps crusts crisp, saves filament)
        for (i = [0:7]) {
            rotate([0, 0, i * 45])
                translate([0, 0, -eps])
                    arc_prism(38, 108, -11, 11, shelf_deck_t + 2.5, 16);
        }

        // Center thumb/cooling hole
        translate([0, 0, -eps])
            cylinder(h = shelf_deck_t + 2.5, r = 18, $fn = 64);

        // Two opposite finger-lift rim notches (at 0° and 180°, between legs)
        for (a = [0, 180]) {
            rotate([0, 0, a])
                translate([shelf_r_out + 1.0, 0, -eps])
                    scale([0.75, 1.8, 1.0])
                        cylinder(h = shelf_deck_t + 4.0, r = 12, $fn = 40);
        }

        // Subtle recessed anti-slide groove ring on pie-bearing surface (Z = 0..0.8)
        translate([0, 0, -eps])
            difference() {
                cylinder(h = 0.8 + eps, r = 122.5, $fn = 112);
                translate([0, 0, -eps])
                    cylinder(h = 0.8 + 3*eps, r = 118.5, $fn = 112);
            }
    }
}

// Upright helper for assembly views (feet resting squarely on base floor Z = floor_t)
module mid_tier_shelf_upright() {
    translate([0, 0, floor_t + shelf_leg_h + shelf_deck_t])
        rotate([180, 0, 0])
            mid_tier_shelf_print();
}

// =====================================================================
//  03_Vault_Lid (Shown in PRINT orientation: roof flat at Z = 0,
//  bayonet collar open at top Z = 144 mm. Every overhang <= 45°!)
// =====================================================================

module vault_lid_print() {
    flare_h = collar_r_out - r_body_out; // 11.5 mm (pure 45 deg flare!)
    z_flare_bot = lid_h - collar_band_h - flare_h; // 119.0 mm
    z_flare_top = lid_h - collar_band_h;           // 130.5 mm
    crown_h = 8.0; // 45 deg decorative crown chamfer from R=135 -> 143

    difference() {
        union() {
            // Decorative 45° crown bevel + roof body
            cylinder(h = crown_h, r1 = r_body_out - crown_h, r2 = r_body_out, $fn = 128);
            translate([0, 0, crown_h])
                cylinder(h = z_flare_bot - crown_h, r = r_body_out, $fn = 128);

            // 45° outward flare transitioning into bayonet collar
            translate([0, 0, z_flare_bot])
                cylinder(h = flare_h, r1 = r_body_out, r2 = collar_r_out, $fn = 128);

            // Outer bayonet collar cylinder
            translate([0, 0, z_flare_top])
                cylinder(h = collar_band_h, r = collar_r_out, $fn = 128);

            // Subtle decorative vertical pastry flutes around upper shoulder
            for (i = [0:23]) {
                rotate([0, 0, i * 15])
                    hull() {
                        translate([r_body_out - crown_h, 0, 0.4])
                            cylinder(h = 0.6, r = 2.6, $fn = 16);
                        translate([r_body_out + 0.6, 0, crown_h + 0.6])
                            cylinder(h = 0.8, r = 2.8, $fn = 16);
                        translate([r_body_out - 0.5, 0, crown_h + 18])
                            cylinder(h = 0.8, r = 2.0, $fn = 16);
                    }
            }
        }

        // Hollow interior cavity (Z_print = 5..144)
        translate([0, 0, roof_t])
            cylinder(h = z_flare_bot - roof_t + 0.1, r = r_pie_in, $fn = 128);

        // 45° internal flare inside collar
        translate([0, 0, z_flare_bot])
            cylinder(h = flare_h + 0.1, r1 = r_pie_in, r2 = collar_r_in, $fn = 128);

        // Collar inner bore
        translate([0, 0, z_flare_top - 0.1])
            cylinder(h = collar_band_h + 1.0, r = collar_r_in, $fn = 128);

        // Centered tapered medallion through-port (45 deg seat, zero bridging!)
        translate([0, 0, -eps])
            cylinder(h = roof_t + 2*eps, r1 = med_top_r, r2 = med_bot_r, $fn = 96);

        // 8 narrow angled steam vents near upper shoulder (keeps crusts crisp)
        for (i = [0:7]) {
            rotate([0, 0, i * 45 + 22.5])
                translate([r_pie_in + wall_t/2, 0, 26])
                    rotate([0, 0, 0])
                        hull() {
                            translate([0, 0, -6])
                                cube([wall_t + 6, 2.6, 0.2], center = true);
                            translate([0, 0,  6])
                                cube([wall_t + 6, 2.6, 0.2], center = true);
                        }
        }
    }

    // Internal reinforcement bosses around the two handle anchor slots
    difference() {
        for (sx = [-1, 1]) {
            translate([sx * handle_span_x, 0, roof_t - 0.2])
                hull() {
                    linear_extrude(height = 0.2)
                        rounded_rect_2d(slot_t + 16, slot_w + 14, 4);
                    translate([0, 0, 9.0])
                        linear_extrude(height = 0.2)
                            rounded_rect_2d(slot_t + 8, slot_w + 8, 3);
                }
        }
        // Cut clean handle through-slots through roof + bosses
        for (sx = [-1, 1]) {
            translate([sx * handle_span_x, 0, -eps])
                linear_extrude(height = roof_t + 12.0)
                    rounded_rect_2d(slot_t, slot_w, 1.8);
        }
    }

    // 4 internal bayonet locking ledges + stop ribs (all 45° self-supporting, trimmed strictly inside collar!)
    z_ledge_top = lid_h;
    z_ledge_bot = lid_h - ledge_h; // 136.0 mm
    intersection() {
        cylinder(h = lid_h + 1.0, r = collar_r_out - 1.5, $fn = 128);
        union() {
            for (q = [0:3]) {
                rotate([0, 0, q * 90]) {
                    // 45° support ramp underneath ledge (Z_print = 129.8..136.0)
                    hull() {
                        translate([0, 0, z_ledge_bot - (collar_r_in - ledge_r_in)])
                            arc_prism(collar_r_in - 0.2, collar_r_in + 0.8, ledge_a0, ledge_a1, 0.3, 12);
                        translate([0, 0, z_ledge_bot - 0.2])
                            arc_prism(ledge_r_in, collar_r_in + 0.8, ledge_a0, ledge_a1, 0.3, 12);
                    }
                    // Main locking ledge
                    translate([0, 0, z_ledge_bot])
                        arc_prism(ledge_r_in, collar_r_in + 0.8, ledge_a0, ledge_a1, ledge_h, 14);

                    // Vertical stop rib (strictly inside straight collar Z_print = 124.0..144.0)
                    z_stop_bot = lid_h - 14.0;
                    hull() {
                        translate([0, 0, z_stop_bot - (collar_r_in - ledge_r_in)])
                            arc_prism(collar_r_in - 0.2, collar_r_in + 0.8, stop_a0, stop_a1, 0.3, 4);
                        translate([0, 0, z_stop_bot - 0.2])
                            arc_prism(ledge_r_in, collar_r_in + 0.8, stop_a0, stop_a1, 0.3, 4);
                    }
                    translate([0, 0, z_stop_bot])
                        arc_prism(ledge_r_in, collar_r_in + 0.8, stop_a0, stop_a1, 14.0, 4);
                }
            }
        }
    }
}

// Re-cut handle slots in roof (since union above added bosses after roof difference)
module vault_lid_print_clean() {
    difference() {
        vault_lid_print();
        for (sx = [-1, 1]) {
            translate([sx * handle_span_x, 0, -eps])
                linear_extrude(height = roof_t + 14.0)
                    rounded_rect_2d(slot_t, slot_w, 1.8);
        }
    }
}

module vault_lid_upright() {
    translate([0, 0, vault_h])
        rotate([180, 0, 0])
            vault_lid_print_clean();
}

// =====================================================================
//  04_Carry_Handle (Arch handle + 2 slide-in keeper pins, flat on bed)
// =====================================================================

module carry_handle_upright() {
    foot_w = slot_w - 2 * tenon_clear; // 21.2
    foot_t = slot_t - 2 * tenon_clear; // 11.2
    foot_depth = 21.5;                 // Extends through roof (5) + boss (9) + pin (7.5)
    grip_h = 40.0;                     // Comfortable finger clearance above lid
    grip_thick_y = 20.0;
    grip_thick_z = 14.0;

    difference() {
        union() {
            // Left and right vertical posts + tenon feet
            for (sx = [-1, 1]) {
                translate([sx * handle_span_x, 0, -foot_depth])
                    linear_extrude(height = foot_depth + 2.0)
                        rounded_rect_2d(foot_t, foot_w, 1.5);
                // Seating shoulder flange resting on top of lid roof
                translate([sx * handle_span_x, 0, 0])
                    linear_extrude(height = 5.0)
                        rounded_rect_2d(foot_t + 10, foot_w + 8, 3.0);
                // Swept arch riser connecting shoulder to grip bar
                hull() {
                    translate([sx * handle_span_x, 0, 4.0])
                        linear_extrude(height = 2.0)
                            rounded_rect_2d(foot_t + 6, foot_w + 4, 3.0);
                    translate([sx * (handle_span_x - 16), 0, grip_h - grip_thick_z/2])
                        rotate([0, 90, 0])
                            scale([grip_thick_z/grip_thick_y, 1.0, 1.0])
                                cylinder(h = 12, r = grip_thick_y/2, center = true, $fn = 36);
                }
            }
            // Ergonomic rounded horizontal grip beam
            translate([0, 0, grip_h - grip_thick_z/2])
                rotate([0, 90, 0])
                    scale([grip_thick_z/grip_thick_y, 1.0, 1.0])
                        cylinder(h = 2 * (handle_span_x - 16) + 2, r = grip_thick_y/2, center = true, $fn = 40);
        }

        // Cross-slots through both tenon feet for the slide-in keeper pins
        // Lid inside ceiling + boss sits at Z = -14.0; pin sits tight at Z = -14.1..-19.5
        for (sx = [-1, 1]) {
            translate([sx * handle_span_x, 0, -16.8])
                cube([foot_t + 4.0, pin_slot_w, pin_slot_h], center = true);
        }
    }
}

module keeper_pin() {
    pin_l = 30.0;
    pin_w = 7.8;
    pin_h = 4.9;
    union() {
        // Shaft
        translate([0, 0, pin_h/2])
            cube([pin_l, pin_w, pin_h], center = true);
        // Stop head
        translate([-pin_l/2 + 2.5, 0, pin_h/2])
            cube([5.0, pin_w + 6.0, pin_h + 2.4], center = true);
    }
}

module carry_handle_print() {
    // Lay handle flat on its side so continuous XY filament lines carry full load
    translate([0, 0, 15.6])
        rotate([90, 0, 0])
            carry_handle_upright();
    // Place two matching keeper pins cleanly beside the handle (bottom at Z = 0)
    translate([-26, -30, 1.2])
        keeper_pin();
    translate([ 26, -30, 1.2])
        keeper_pin();
}

// =====================================================================
//  05_Safety_Lock_Keys_x4 (Prevents accidental untwisting during transit)
// =====================================================================

module safety_key() {
    key_h = 15.0;
    key_a0 = -8.0;
    key_a1 =  8.0;
    // Rotate so key sits flat/centered at origin, bottom at Z = 0
    translate([-146.5, 0, 0]) {
        // Wedge body that drops into bayonet entry gap
        arc_prism(ledge_r_in + 0.5, collar_r_in - 0.5, key_a0, key_a1, key_h, 10);
        // Top pull tab extending outward over collar rim
        translate([0, 0, key_h - 0.1])
            arc_prism(ledge_r_in + 0.5, collar_r_out + 4.0, key_a0 + 1.0, key_a1 - 1.0, 4.0, 10);
    }
}

module safety_keys_print() {
    // Print upside-down so the wider pull tab sits flat on the build plate (zero supports)
    for (i = [0:3]) {
        tx = (i - 1.5) * 26;
        translate([tx, 0, 18.9])
            rotate([180, 0, 0])
                safety_key();
    }
}

// =====================================================================
//  06_Pie_Vault_Medallion (Decorative embossed coin, AMS multi-color friendly)
// =====================================================================

module medallion_print() {
    plug_h = roof_t - 0.3; // 4.7 mm tapered plug matching 45° lid port
    difference() {
        union() {
            // Tapered bottom plug (sits at Z = 0..4.7, smaller on bottom? No, flip face-up!)
            // Face-up print orientation: bottom small plug at Z=0 -> widens to cap at top
            cylinder(h = plug_h, r1 = med_bot_r - med_clear, r2 = med_top_r - med_clear, $fn = 96);
            // Scalloped decorative flange rim (Z = 4.7..6.5)
            translate([0, 0, plug_h - 0.1])
                cylinder(h = 1.9, r = med_top_r + 1.8, $fn = 96);
            for (i = [0:19]) {
                rotate([0, 0, i * 18])
                    translate([med_top_r + 1.2, 0, plug_h - 0.1])
                        cylinder(h = 1.9, r = 3.2, $fn = 20);
            }
            // Raised embossed rim ring (Z = 6.5..7.7) — swap filament at Z=6.5 for crisp accent!
            translate([0, 0, plug_h + 1.7])
                difference() {
                    cylinder(h = 1.2, r = med_top_r - 2.0, $fn = 96);
                    translate([0, 0, -eps])
                        cylinder(h = 1.2 + 2*eps, r = med_top_r - 5.2, $fn = 96);
                }
            // Raised embossed text
            translate([0, 10, plug_h + 1.7])
                linear_extrude(height = 1.2)
                    text("PIE", size = 13, font = "Liberation Serif:style=Bold",
                         halign = "center", valign = "center");
            translate([0, -5, plug_h + 1.7])
                linear_extrude(height = 1.2)
                    text("VAULT", size = 11.5, font = "Liberation Serif:style=Bold",
                         halign = "center", valign = "center");
            translate([0, -21, plug_h + 1.7])
                linear_extrude(height = 1.2)
                    text("2027", size = 8.5, font = "Liberation Mono:style=Bold",
                         halign = "center", valign = "center");
            // Subtle decorative rule bars
            translate([0, 24, plug_h + 2.3])
                cube([26, 1.8, 1.2], center = true);
        }
    }
}

module medallion_upright() {
    translate([0, 0, vault_h - roof_t + 0.3])
        medallion_print();
}

// =====================================================================
//  Dispatch / Render Selector
// =====================================================================

module full_assembly() {
    color([0.70, 0.28, 0.13]) base_tray();
    color([0.96, 0.92, 0.85]) mid_tier_shelf_upright();
    color([0.94, 0.88, 0.78, 0.65]) vault_lid_upright();
    color([0.36, 0.22, 0.16]) translate([0, 0, vault_h]) carry_handle_upright();
    color([0.73, 0.48, 0.08]) medallion_upright();
}

module exploded_view() {
    color([0.70, 0.28, 0.13]) base_tray();
    color([0.96, 0.92, 0.85]) translate([0, 0, 58]) mid_tier_shelf_upright();
    color([0.94, 0.88, 0.78, 0.88]) translate([0, 0, 145]) vault_lid_upright();
    color([0.73, 0.48, 0.08]) translate([0, 0, 215]) medallion_upright();
    color([0.36, 0.22, 0.16]) translate([0, 0, 255]) carry_handle_upright();
    color([0.73, 0.48, 0.08])
        for (q = [0:3])
            rotate([0, 0, q * 90 - 21])
                translate([146.5, 0, 118])
                    safety_key();
}

if (part == "base") {
    base_tray();
} else if (part == "shelf") {
    mid_tier_shelf_print();
} else if (part == "lid") {
    vault_lid_print_clean();
} else if (part == "handle") {
    carry_handle_print();
} else if (part == "keys") {
    safety_keys_print();
} else if (part == "medallion") {
    medallion_print();
} else if (part == "exploded") {
    exploded_view();
} else if (part == "cross_section") {
    difference() {
        union() {
            color([0.70, 0.28, 0.13]) base_tray();
            color([0.96, 0.92, 0.85]) mid_tier_shelf_upright();
            color([0.94, 0.88, 0.78]) vault_lid_upright();
            color([0.36, 0.22, 0.16]) translate([0, 0, vault_h]) carry_handle_upright();
            color([0.73, 0.48, 0.08]) medallion_upright();
        }
        // Cut front half away so internal clearances, dual tiers & bayonet lock are clearly visible
        translate([-200, -200, -10])
            cube([400, 200, 250]);
    }
} else {
    full_assembly();
}
