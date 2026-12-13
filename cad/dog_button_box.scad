// ============================================================================
// Talking Dog Button Box — Parametric Enclosure
// ============================================================================
// Default hardware:
//   - 4x 60 mm dome arcade buttons (Ø63 mm collar, Ø26 mm hole, 46.5 mm depth)
//     (configurable for Ø30 mm Sanwa or Ø28 mm Happ buttons via `hole_d`)
//   - 1x ESP32 DevKit (~28 × 55 mm)
//   - 1x MAX98357A mono I2S amplifier (~18 × 19 mm)
//   - 1x 4 Ω / 3 W speaker: rectangular 45 × 31 × 15 mm (or round Ø40 / Ø50 mm)
//   - 7x M3 × 10 mm countersunk screws (or M3 heat-set brass inserts / M4 screws)
//
// FDM Printing:
//   - `part = "body"`   : prints upside down (top face on bed), NO SUPPORTS.
//     The 45° top bevel prints cleanly with zero overhang droop.
//   - `part = "bottom"` : prints flat on bed, NO SUPPORTS.
//   - `part = "test"`   : quick 4-hole button fit-test gauge.
//   - `part = "all"`    : exploded assembly preview (body + bottom plate).
//   - `part = "cut"`    : vertical cross-section to inspect internal clearances.
// ============================================================================

part = "all"; // "body", "top", "bottom", "test", "all", "cut"

// --- Main Presets / Options ---
hole_d       = 26.0;        // 26.0 = Ø60 mm dome buttons | 28.5 = Happ | 30.2 = Ø30 mm Sanwa
speaker_type = "rect";      // "rect" (45×31 mm), "round40" (Ø40 mm), "round50" (Ø50 mm)
screw_mode   = "m3_direct"; // "m3_direct", "m3_insert", "m4_direct"
antislip     = "pads";      // "pads" (5× Ø22 mm pockets), "mat" (full mat recess), "flat"
button_rings = true;        // subtle decorative groove ring around the 4 buttons
paw_emblem   = true;        // debossed paw print emblem on the front sloped face
weight_wells = true;        // 2 internal ballast wells (for Ø30-32 mm steel washers)
inner_labels = true;        // raised interior silkscreen labels (ESP32, AMP, USB)

// --- Button Layout ---
pitch   = 96;  // center-to-center spacing (33 mm gap between Ø63 mm collars)
buttons = [for (x = [-1, 1], y = [-1, 1]) [x * pitch / 2, y * pitch / 2]];

// --- Enclosure Dimensions ---
W_bot       = 204;  // bottom width (wide anti-tip footprint, fits 220×220 mm bed)
W_top       = 186;  // top width (sloped sides resist tipping)
R_corner    = 24;   // generous corner radius (paw-friendly)
H           = 64;   // total height (55.5 mm clear inside for 46.5 mm buttons + wires)
wall        = 3.4;  // outer wall thickness
top_t       = 5.0;  // top deck thickness (heavy-duty impact plate)
plate_t     = 3.5;  // bottom plate thickness (allows flush zip-tie channels & pads)
top_bevel   = 3.5;  // 45° top perimeter chamfer (prints face-down with zero droop)
bot_chamfer = 0.8;  // subtle bottom perimeter chamfer

// --- Speaker ---
spk_rect    = [45.0, 31.0]; // rectangular 45 × 31 × 15 mm speaker
spk_round_d = (speaker_type == "round50") ? 50.0 : 40.0;
grille_t    = 2.0;          // locally thinned top over speaker cone (louder, clearer audio)
spk_wall_h  = 8.0;          // height of internal speaker cradle walls

// --- Fasteners ---
boss_d     = (screw_mode == "m4_direct") ? 12.0 : 10.5;
boss_hole  = (screw_mode == "m3_insert") ? 4.2 :
             (screw_mode == "m4_direct") ? 3.5 : 2.6;
plate_hole = (screw_mode == "m4_direct") ? 4.4 : 3.4;
csink_d    = (screw_mode == "m4_direct") ? 8.2 : 6.6;
csink_h    = (screw_mode == "m4_direct") ? 2.0 : 1.7;

// --- Rear USB Cable Exit (+Y wall) ---
usb_w = 13.0;
usb_h = 13.0;

// --- Tolerance & Resolution ---
tol = 0.4;
$fn = 48;

// --- Support Pillars (7 load-bearing bosses: 4 corners + 3 inner; rear kept open for ESP32) ---
inner_bosses  = [[0, -pitch/2], [-pitch/2, 0], [pitch/2, 0]];
corner_bosses = [[-76, -76], [76, -76], [-76, 76], [76, 76]];
all_bosses    = concat(inner_bosses, corner_bosses);

// --- Utility Helpers ---
module rr(w, r) {
    offset(r = r) square(w - 2 * r, center = true);
}

module slab(w, r, z, t = 0.01) {
    translate([0, 0, z]) linear_extrude(t) rr(w, r);
}

// Interior width at height z (linear taper)
function inner_w(z) =
    (W_bot - 2 * wall) - ((W_bot - 2 * wall) - (W_top - 2 * wall - 2)) * z / (H - top_t);

// ============================================================================
// Outer Shell & Inner Cavity
// ============================================================================
module outer() {
    hull() {
        // subtle bottom edge chamfer
        slab(W_bot - 2 * bot_chamfer, R_corner - bot_chamfer, 0);
        slab(W_bot, R_corner, bot_chamfer);
        // transition into 45° top bevel (0° overhang issues when printed upside down)
        slab(W_top, R_corner, H - top_bevel);
        slab(W_top - 2 * top_bevel, R_corner - top_bevel, H - 0.01);
    }
}

module inner() {
    hull() {
        slab(W_bot - 2 * wall, R_corner - wall, -1, 1);
        slab(W_top - 2 * wall - 2, R_corner - wall - 1, H - top_t - 0.01);
    }
}

// ============================================================================
// Acoustic Grille (stadium slots + thinned acoustic window for max volume)
// ============================================================================
module stadium_2d(l, w) {
    hull() {
        translate([-(l - w) / 2, 0]) circle(d = w, $fn = 24);
        translate([ (l - w) / 2, 0]) circle(d = w, $fn = 24);
    }
}

module speaker_acoustic_pocket() {
    // Thins the top deck from 5 mm down to 2 mm directly over the speaker cone
    pocket_z = H - top_t - 0.05;
    pocket_h = (top_t - grille_t) + 0.05;
    if (speaker_type == "rect") {
        translate([0, 0, pocket_z])
            linear_extrude(pocket_h)
                offset(r = 3) square([spk_rect[0] - 8, spk_rect[1] - 8], center = true);
    } else {
        translate([0, 0, pocket_z])
            cylinder(d = spk_round_d - 6, h = pocket_h);
    }
}

module speaker_grille() {
    slot_w = 2.6;
    slot_pitch = 4.6;
    if (speaker_type == "rect") {
        // 5 parallel stadium slots (~57% open acoustic area)
        for (i = [-2 : 2]) {
            len = (abs(i) == 2) ? 24 : 32;
            translate([0, i * slot_pitch, H - grille_t - 1])
                linear_extrude(grille_t + 2)
                    stadium_2d(len, slot_w);
        }
        // Subtle recessed decorative frame on top surface (0.35 mm deep, bridges effortlessly)
        translate([0, 0, H - 0.35])
            linear_extrude(0.45)
                difference() {
                    offset(r = 5) square([34, 20], center = true);
                    offset(r = 4.2) square([34, 20], center = true);
                }
    } else {
        // Circular slotted grille for round speakers
        rad = (spk_round_d - 10) / 2;
        n = floor(rad / slot_pitch);
        for (i = [-n : n]) {
            y = i * slot_pitch;
            chord = 2 * sqrt(max(0, rad * rad - y * y));
            if (chord > slot_w + 3) {
                translate([0, y, H - grille_t - 1])
                    linear_extrude(grille_t + 2)
                        stadium_2d(chord, slot_w);
            }
        }
        translate([0, 0, H - 0.35])
            linear_extrude(0.45)
                difference() {
                    circle(r = rad + 3);
                    circle(r = rad + 2.2);
                }
    }
}

module speaker_cradle() {
    z0 = H - top_t - spk_wall_h;
    if (speaker_type == "rect") {
        sx = spk_rect[0] + 0.8;
        sy = spk_rect[1] + 0.8;
        translate([0, 0, z0])
            difference() {
                linear_extrude(spk_wall_h + 0.5)
                    offset(r = 2.4) square([sx, sy], center = true);
                translate([0, 0, -1])
                    linear_extrude(spk_wall_h + 2)
                        square([sx, sy], center = true);
                // Side cutouts for speaker leads and hot-glue anchoring
                translate([0, 0, -1]) linear_extrude(spk_wall_h - 1.5) {
                    square([14, sy + 12], center = true);
                    square([sx + 12, 11], center = true);
                }
            }
    } else {
        sd = spk_round_d + 0.8;
        translate([0, 0, z0])
            difference() {
                cylinder(d = sd + 4.8, h = spk_wall_h + 0.5);
                translate([0, 0, -1]) cylinder(d = sd, h = spk_wall_h + 2);
                translate([0, 0, -1]) linear_extrude(spk_wall_h - 1.5) {
                    square([12, sd + 12], center = true);
                    square([sd + 12, 12], center = true);
                }
            }
    }
}

// ============================================================================
// Gusseted Impact Pillars & Cross-Bracing Ribs
// ============================================================================
module boss(p, is_inner = false) {
    boss_h = H - top_t - plate_t;
    translate([p[0], p[1], plate_t])
        difference() {
            union() {
                cylinder(d = boss_d, h = boss_h + 0.5);
                // Conical root gusset at the top deck junction to resist shear
                if (is_inner) {
                    translate([0, 0, boss_h - 10])
                        cylinder(d1 = boss_d, d2 = boss_d + 7, h = 10.5);
                }
            }
            // Screw pilot hole (or brass insert bore) with lead-in chamfer
            translate([0, 0, -0.5]) cylinder(d = boss_hole, h = 16.5, $fn = 24);
            translate([0, 0, -0.05]) cylinder(d1 = boss_hole + 0.8, d2 = boss_hole, h = 0.8, $fn = 24);
        }
}

module corner_fin(p) {
    // Ties each corner boss directly into the outer shell wall over its full height
    intersection() {
        inner();
        translate([0, 0, plate_t])
            linear_extrude(H)
                difference() {
                    hull() {
                        translate(p) circle(d = 6.5);
                        translate(p * 1.28) circle(d = 6.5);
                    }
                    translate(p) circle(d = boss_d - 1.5);
                }
    }
}

module top_ribs() {
    // Underside stiffening ribs fused into the outer walls and speaker cradle
    // (kept strictly on X=0 and Y=0 axes, well clear of button locking nuts)
    rib_h = 4.5;
    rib_w = 3.2;
    intersection() {
        inner();
        translate([0, 0, H - top_t - rib_h])
            linear_extrude(rib_h + 0.5) {
                // X-axis: left wall -> left pillar -> speaker cradle -> right pillar -> right wall
                difference() {
                    square([W_bot, rib_w], center = true);
                    if (speaker_type == "rect")
                        square([spk_rect[0] + 0.8, spk_rect[1] + 0.8], center = true);
                    else
                        circle(d = spk_round_d + 0.8);
                }
                // Front Y-axis: front wall -> front pillar -> speaker cradle
                translate([0, -W_bot / 4])
                    difference() {
                        square([rib_w, W_bot / 2], center = true);
                        translate([0, W_bot / 4]) {
                            if (speaker_type == "rect")
                                square([spk_rect[0] + 0.8, spk_rect[1] + 0.8], center = true);
                            else
                                circle(d = spk_round_d + 0.8);
                        }
                    }
            }
    }
}

// ============================================================================
// 45° Chevron USB Cable Exit (zero bridges/overhangs when printed upside down)
// ============================================================================
module usb_cutout() {
    translate([0, W_bot / 2 + 2, 0])
        rotate([90, 0, 0])
            linear_extrude(wall + 14)
                polygon([
                    [-usb_w / 2, -1],
                    [ usb_w / 2, -1],
                    [ usb_w / 2, usb_h - usb_w / 2],
                    [ 0,         usb_h],
                    [-usb_w / 2, usb_h - usb_w / 2]
                ]);
}

// ============================================================================
// Subtle Debossed Front Paw Emblem (-Y face)
// ============================================================================
module paw_2d(s = 1.0) {
    scale([s, s]) {
        // Main metacarpal pad
        hull() {
            translate([0, -2.5]) circle(r = 5.2, $fn = 32);
            translate([-3.6, -5.2]) circle(r = 3.2, $fn = 24);
            translate([ 3.6, -5.2]) circle(r = 3.2, $fn = 24);
        }
        // 4 toe pads
        translate([-7.5,  3.2]) rotate( 22) scale([0.75, 1.05]) circle(r = 3.0, $fn = 24);
        translate([-2.7,  7.2]) rotate(  8) scale([0.75, 1.05]) circle(r = 3.1, $fn = 24);
        translate([ 2.7,  7.2]) rotate( -8) scale([0.75, 1.05]) circle(r = 3.1, $fn = 24);
        translate([ 7.5,  3.2]) rotate(-22) scale([0.75, 1.05]) circle(r = 3.0, $fn = 24);
    }
}

module front_paw_cutout() {
    dz = (H - top_bevel) - bot_chamfer;
    dy = (W_bot - W_top) / 2;
    tilt = atan2(dy, dz);
    z_mid = H * 0.50;
    y_surf = -(W_bot / 2 - dy * (z_mid - bot_chamfer) / dz);

    translate([0, y_surf, z_mid])
        rotate([90 - tilt, 0, 0])
            translate([0, 0, -0.7])
                linear_extrude(2.0)
                    paw_2d(1.15);
}

// ============================================================================
// MAIN BODY
// ============================================================================
module body() {
    difference() {
        union() {
            difference() { outer(); inner(); }
            for (p = inner_bosses)  boss(p, is_inner = true);
            for (p = corner_bosses) boss(p, is_inner = false);
            for (p = corner_bosses) corner_fin(p);
            top_ribs();
            speaker_cradle();
        }
        // 4 button mounting bores + interior lead-in chamfer + subtle top accent rings
        for (p = buttons) {
            translate([p[0], p[1], H - top_t - 1])
                cylinder(d = hole_d, h = top_t + 2);
            // Interior chamfer to guide button threads smoothly
            translate([p[0], p[1], H - top_t - 0.05])
                cylinder(d1 = hole_d + 2.0, d2 = hole_d, h = 1.2);
            // Subtle decorative circular groove (0.35 mm deep) around Ø63 mm collar
            if (button_rings) {
                ring_d = (hole_d >= 28) ? 38 : 66;
                translate([p[0], p[1], H - 0.35])
                    linear_extrude(0.5)
                        difference() {
                            circle(d = ring_d + 1.0);
                            circle(d = ring_d - 1.0);
                        }
            }
        }
        // Thinned acoustic window + slotted grille
        speaker_acoustic_pocket();
        speaker_grille();
        // Rear USB cable pass-through
        usb_cutout();
        // Front paw emblem
        if (paw_emblem) front_paw_cutout();
    }
}

// ============================================================================
// BOTTOM PLATE (electronics cradles, recessed zip-ties, anti-slip, ballast)
// ============================================================================
module cradle_corners(w, l, h = 3.5, t = 2.0, arm = 7.0) {
    // 4 L-shaped alignment brackets for a PCB module
    for (sx = [-1, 1], sy = [-1, 1]) {
        scale([sx, sy, 1]) {
            translate([w / 2, l / 2 - arm, 0]) cube([t, arm + t, h]);
            translate([w / 2 - arm, l / 2, 0]) cube([arm + t, t, h]);
        }
    }
}

module ziptie_pair(x, y, span) {
    // 2 through-slots + recessed underside channel so zip-ties sit 100% flush
    slot_w = 3.2;
    slot_l = 5.4;
    ch_d   = 1.8;
    for (s = [-1, 1])
        translate([x + s * span / 2 - slot_w / 2, y - slot_l / 2, -1])
            cube([slot_w, slot_l, plate_t + 2]);
    // Underside channel (z = 0)
    translate([x - span / 2 - slot_w / 2, y - slot_l / 2, -0.05])
        cube([span + slot_w, slot_l, ch_d + 0.05]);
}

module bottom_plate() {
    plate_w = inner_w(plate_t) - 2 * tol;
    plate_r = R_corner - wall - tol;

    difference() {
        union() {
            // Base plate with subtle bottom chamfer
            hull() {
                slab(plate_w - 0.8, plate_r - 0.4, 0);
                slab(plate_w, plate_r, 0.4);
                slab(plate_w, plate_r, plate_t - 0.01);
            }

            // ESP32 DevKit cradle (28.5 × 55.5 mm), USB facing rear (+Y)
            translate([0, 52, plate_t - 0.05])
                cradle_corners(29.0, 56.0, h = 3.8, t = 2.0, arm = 8.0);

            // MAX98357A amplifier cradle (19 × 20 mm) near front (-Y)
            translate([0, -74, plate_t - 0.05])
                cradle_corners(19.5, 20.5, h = 3.8, t = 2.0, arm = 5.5);

            // 2 optional ballast wells (for stacks of Ø30-32 mm steel washers or coins)
            if (weight_wells) {
                for (sx = [-1, 1]) {
                    translate([sx * 74, 0, plate_t - 0.05])
                        difference() {
                            cylinder(d = 36, h = 4.5);
                            translate([0, 0, -0.5]) cylinder(d = 32.5, h = 6);
                        }
                }
            }

            // Raised interior assembly labels (0.4 mm)
            if (inner_labels) {
                translate([0, 52, plate_t - 0.05])
                    linear_extrude(0.45)
                        text("ESP32", size = 5.5, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
                translate([0, -74, plate_t - 0.05])
                    linear_extrude(0.45)
                        text("AMP", size = 4.5, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
                translate([0, 92.5, plate_t - 0.05])
                    linear_extrude(0.45)
                        text("USB ^", size = 3.5, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
            }
        }

        // 7 countersunk screw holes (flush screw heads underneath)
        for (p = all_bosses) {
            translate([p[0], p[1], 0]) {
                translate([0, 0, -1]) cylinder(d = plate_hole, h = plate_t + 2, $fn = 24);
                translate([0, 0, -0.05]) cylinder(d1 = csink_d, d2 = plate_hole, h = csink_h + 0.05, $fn = 24);
            }
        }

        // Recessed zip-tie anchors: ESP32 (2×), amp (1×), USB cable strain-relief (1×)
        ziptie_pair(0, 38, 36);
        ziptie_pair(0, 66, 36);
        ziptie_pair(0, -74, 26);
        ziptie_pair(0, 86.5, 14);

        // Underside anti-slip pockets (z = 0)
        if (antislip == "pads") {
            // 5× Ø22 mm × 0.8 mm recessed seats for adhesive Ø20 mm silicone feet
            for (p = [[-58, -58], [58, -58], [-58, 58], [58, 58], [0, 0]])
                translate([p[0], p[1], -0.05])
                    cylinder(d = 22.0, h = 0.85, $fn = 36);
        } else if (antislip == "mat") {
            // Full recessed pocket (0.8 mm) for a cut non-slip rubber sheet
            translate([0, 0, -0.05])
                linear_extrude(0.85)
                    difference() {
                        rr(plate_w - 16, plate_r - 8);
                        for (p = all_bosses) translate(p) circle(d = csink_d + 4);
                    }
        }
    }
}

// ============================================================================
// BUTTON FIT-TEST GAUGE (4 bore diameters: 24.5 / 26 / 28.5 / 30.2 mm)
// ============================================================================
test_d = [24.5, 26.0, 28.5, 30.2];
module fit_test() {
    difference() {
        linear_extrude(top_t)
            offset(r = 4) square([148, 38], center = true);
        for (i = [0 : len(test_d) - 1]) {
            x = (i - 1.5) * 37;
            translate([x, 3, -1]) cylinder(d = test_d[i], h = top_t + 2);
            translate([x, -16.5, top_t - 0.7])
                linear_extrude(1.0)
                    text(str(test_d[i]), size = 4.0, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
        }
    }
}

// ============================================================================
// Part Selection
// ============================================================================
if (part == "body") {
    // Flipped upside down (top face on build plate) for support-free printing
    translate([0, 0, H]) rotate([180, 0, 0]) body();
} else if (part == "top") {
    // Upright orientation for preview renders
    color("SteelBlue") body();
} else if (part == "bottom") {
    bottom_plate();
} else if (part == "test") {
    fit_test();
} else if (part == "cut") {
    // Vertical cutaway (y < 0) to verify internal clearances
    difference() {
        union() {
            color("SteelBlue") body();
            color("LightSlateGray") bottom_plate();
        }
        translate([-150, 0, -10]) cube([300, 150, 100]);
    }
} else {
    // Default exploded assembly view
    color("SteelBlue") body();
    color("LightSlateGray") translate([0, 0, -48]) bottom_plate();
}
