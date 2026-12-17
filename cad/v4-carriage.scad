// V4 carriage + spring pen head (2026-12-17), drawn on Tim's 11-16 measurements of the real stage.
// NEW FILE ONLY: carriage-2.scad (V3) stays untouched until Tim approves ("make sure our old design is
// kept until I approve something").
//
// Tim (12-17): "okay one thing we need to get down is the new carraige connector to the bearings and
// the pen-holder spring thing."
// Standing asks: "I don't really want to get any more bolts/screws ... Are there smart connectors or
// something like that that would hold them together but would also be able to easily be taken apart
// when needed?"; "everything is able to easily come apart"; "we would be able to make a spring loaded
// pen holder that can lift up off the platter on command and all be 3D printed?"; Sharpies must fit.
//
// ============================== PARTS (all PLA, no supports, no screws, no tape) ==============================
//  1. carriage_plate  = carriage-2's c2_plate, UNCHANGED (snaps onto the 4 SC8UU blocks: pegs in their
//     M4 holes + 2 springy barbed jaws; belt pegs exactly where they were, so the V4 belt bridge clips
//     over them). The stage drops into its 3.5 mm pocket. Print: front face down (as V3).
//  2. carriage_frame  = NEW stage holder. Pushed on from the front over the stage; the same 4 springy
//     fingers as V3 click into the plate's side windows. Two straps lie 0.15 in front of the stage's
//     measured end caps (bottom 5.2, top 16.1; the top strap has a 0.6 groove for the motor that
//     stands 0.3 proud). Its front face is now y 18.0 (V3: 25.3) because the stage is 17.3 deep, not
//     10. Top: the I1 chain socket, unchanged (8.2 square, 7 deep, top z 180, y 32.5). Two vertical
//     GUIDE SLOTS (2.2 wide, 6 deep, full height) in its side bars: the "second guide" (see 3).
//     The fingers now start at the front face (so they print from the bed): 20.75 deep instead of
//     13.45, so they click ~1.5x firmer (reasoned).
//     Print: front face down.
//  3. penhead_body    = NEW pen head, one print: slider cap + parallelogram flexure + collet housing.
//     - Cap: 10.4 tall pocket (slider 10.3), wraps the 2.55 mm the slider stands proud on its sides,
//       top and bottom. 4 printed pegs (octagons, flats 2.08, corners 2.25, 2.5 long) go into the
//       slider's 4 plain 2.2 holes (19 apart across, 4.9 apart along the travel): they locate it and
//       hold it on by a light press (the corners crush 0.025). A 6 mm hole clears the nut screw.
//     - Second guide: two rigid tongues (1.6 thick, 6 deep) on the head ride in the frame's slots,
//       0.3 clearance a side, over the whole travel. They take the side rock and twist out of the
//       cheap stage's slider (the pen tip is 57 mm below it). Added: it fit cleanly.
//     - Spring: the V3 parallelogram flexure (4 leaves 0.6 thick), 3.5 mm of travel to a hard stop
//       (a bar behind the housing rises into a notch in each column). Leaves are shorter (27 vs 30),
//       so they are narrower (3.7 vs 5): same spring rate as V3 (rate ~ width / length^3).
//     - Lever: the head is 8.4 mm shorter. Pen tip 57.1 mm under the slider middle (stick-out 12;
//       V3 ~65.5): the cap now sits directly on top of the sleeve's highest point.
//     Print: upright (housing bottom on the bed). Every overhang is <= 45 deg or a bridge between two
//     walls (the cap floor bridges 29 mm between the columns; the upper leaves 27 mm, as V3).
//  4. penhead_sleeve + collet_08 .. collet_16 = V3's sleeve and collets, unchanged (pens 8 - 16 mm,
//     one collet per pen size). Sleeve prints knurl down, collets wide end down.
//  Coupons (I7, ~10 min each): penhead_fit_cap (cap + pegs + tongues), carriage_fit_frame (bottom
//  20 mm of the frame: strap, 2 fingers, slots). The V3 plate coupon c2_fit_sc8uu still applies.
//
// ============================== ASSEMBLY (no tools) ==============================
//  1. Plate onto the 4 blocks: push straight on until both jaws click.
//  2. Stage into the plate's pocket (motor end up).
//  3. Frame on from the front: push until the 4 fingers click into the plate's windows.
//  4. Pen head: line its tongues up with the frame's slots and push it straight back onto the slider
//     until the pegs are fully in the 4 holes.
//  5. Collet for the pen into the housing, pen in from the top, sleeve screwed down by hand.
//  Apart: reverse. Pull the head straight forward; spread the frame's fingers; open the jaws.
//
// ============================== WHAT CHANGED vs carriage-2 (V3) and why ==============================
//  - Stage 17.3 deep (was 10), end caps 5.2 / 16.1 (were 4 / 4), slider 25.2 x 10.3, only 2.55 proud
//    (was 25 x 14, 10 proud): measured by Tim 11-16. V3's cap had 3.8 mm of slop and its frame's
//    straps sat inside the stage.
//  - Frame: front face moved 7.3 forward, straps re-placed on the real end caps, motor groove, guide
//    slots. Plate, windows, fingers and chain socket are V3's.
//  - Head: crush-rib push-on cap -> 4 pegs in the slider's own holes (the cap can only wrap 2.55 mm,
//    too little to grip by itself); post behind the housing -> two side columns (the deeper stage left
//    no room behind the housing); stop tooth -> bar into the columns; tongues added; 8.4 mm shorter.
//  - Pen line unchanged: pen axis y 3.0 (pen_y), slider face y 17.65 (V3 17.5).
//
// ============================== ASSUMED (measure; all named below) ==============================
//  SC8UU height 34 / length 30 / M4 holes 18 x 24 / profile (carriage-2's sc_*); slider depth behind
//  its face (model only); nut screw head 5.0 dia x 1.5 proud; stage motor 15 long, flats left/right;
//  every pen's diameter 10-20 mm above its tip (collets 8 / 9.5 / 11 / 12.5 / 14 / 16); stage width
//  24.9 and length 81.3 (from Tim's plate pocket, "fit perfectly"); belt sizes (v4-frame.scad).
//
// ============================== NOT verified ==============================
//  Nothing is printed. No slicer check (I6). Peg press fit in the 2.2 holes, how firmly the head
//  holds on (pegs only: no snap catches the slider, nothing to hook behind), the guide's real
//  stiffness gain (it has 0.3 clearance a side: the stack of pocket + frame tolerances), the spring
//  force (same as V3 by formula; V3's itself is untested), and everything on the real machine.
//  The head stops on the frame straps 2 mm before the stage's own ends (slider bottom 96.7..142.5):
//  never jog Z to the stage's ends with the head on (normal pen up/down uses a few mm).
//
// ============================== VIEWER EXPORT LIST ==============================
// World-placed, one module per separate part (set v4c_c, v4c_stick, v4c_press, v4c_pen_d first):
//   part = "v4c_show_<name>" for <name> in v4c_show_names:
v4c_show_names = ["blocks", "rods", "plate", "stage", "slider", "frame", "head", "collet", "sleeve",
                  "pen", "bridge"];
//   modules v4c_show_blocks() .. v4c_show_bridge() (bridge = V4 belt bridge + slider + wedge).
//   v4c_press 0..1: 0 = pen just touching; 1 = slider driven 3.5 lower, housing at its hard stop.
//   Views: "v4c_assembly", "v4c_exploded". STLs: see the part selector at the bottom.
// PowerShell: & "C:\Program Files\OpenSCAD\openscad.exe" -o x.stl -D 'part=\"penhead_body\"' v4-carriage.scad
// Clash checks: part = "v4c_chk" / "v4c_chk2" / "v4c_chk_sweep" / "v4c_chk_flex" (see the bottom).

include <v4-frame.scad>   // belt bridge; it includes carriage-2.scad (c2_plate, head parts) + printed-frame

part = "v4c_assembly";
v4c_c     = 0;      // carriage centre (world x): -95 .. +78
v4c_stick = 12;     // pen tip below the housing (3.4 .. 26.6 works)
v4c_press = 0;      // 0..1 spring demo
v4c_pen_d = 9.5;    // collet shown (one of ph_pens)

// ======================= measured by Tim 11-16 =======================
v4c_st_d    = 17.3;   // stage frame depth, front to back, without the slider
v4c_cap_bot = 5.2;    // bottom end cap
v4c_cap_top = 16.1;   // top (motor) end cap
v4c_mot_d   = 16;  v4c_mot_flat = 12.6;  v4c_mot_proud = 0.3;   // stage motor, proud of the frame face
v4c_sl_w = 25.2;  v4c_sl_h = 10.3;  v4c_sl_d = 2.55;          // slider face, how far it stands proud
v4c_hole_d = 2.2;  v4c_hole_dp = 3.0;  v4c_hole_dz = 4.9;  v4c_hole_dx = 19;   // its 4 plain holes
// ======================= NOT measured =======================
v4c_nut_d = 5.0;  v4c_nut_h = 1.5;   // ASSUMED, measure: lead-screw nut screw head in the slider's middle
v4c_sl_back = 3.0;                   // ASSUMED (model only): slider depth behind the frame face
v4c_mot_len = 15;                    // ASSUMED (model only): motor length inside the top end cap

// ======================= stage (world) =======================
v4c_st_front = st_back - v4c_st_d;          // 20.2
v4c_sl_front = v4c_st_front - v4c_sl_d;     // 17.65
v4c_st_z0 = pk_z0;                          // 89.55: stands on the pocket floor
v4c_st_z1 = pk_z0 + st_len;                 // 170.85
v4c_run_z0 = v4c_st_z0 + v4c_cap_bot;       // 94.75: slider bottom, lowest
v4c_run_z1 = v4c_st_z1 - v4c_cap_top;       // 154.75: slider top, highest

// ======================= frame =======================
v4c_fy0  = 18.0;                            // front (print-bed) face
v4c_fin  = 15.0;                            // inner face of the side bars (cap walls end at 14.7)
v4c_fbar = 22.0;                            // side bars' outer face
v4c_strap_y1 = v4c_st_front - 0.15;         // 20.05
v4c_strap_b  = [v4c_st_z0 + 0.3, v4c_run_z0 - 0.3];   // bottom strap 89.85 .. 94.45
v4c_strap_t0 = v4c_run_z1 + 0.3;            // top strap 155.05 .. pocket top
v4c_gs_x = [16.3, 18.5];  v4c_gs_y1 = 24.0; // guide slot (each side)

// ======================= pen head (x from carriage centre, y world, z 0 = housing bottom) ========
v4c_cx = v4c_sl_w / 2 + 0.1;                // 12.7 cap pocket half width
v4c_cw = v4c_cx + 2;                        // 14.7
v4c_cf = v4c_sl_front - 2;                  // 15.65 cap front face
v4c_cb = v4c_st_front - 0.3;                // 19.9 cap back edge (0.3 off the stage)
v4c_sb = ph_tz1 + ph_skh + ph_trav + 0.4 + 2.05;   // 39.95: slider bottom (sleeve top pressed + 0.4 + floor)
v4c_ct = v4c_sb + v4c_sl_h + 0.05 + 2;      // 52.3 cap top
v4c_peg_r = 1.125;  v4c_peg_l = 2.5;        // octagon pegs: corners 2.25, flats 2.08
v4c_col_x = [14.5, 20.5];  v4c_col_y = [14.5, 17.6];   // columns (fixed side of the spring)
v4c_lw = 3.7;                               // leaf width: same rate as V3's 5 x 30 at length 27
v4c_leaf_y1 = 16.0;                         // leaves run into the columns to here
v4c_tooth_x = 15.6;  v4c_tooth_y = [15.0, 16.4];        // stop bar behind the housing, z 0..2
v4c_notch_x = [14.4, 15.9];  v4c_notch_y = [14.3, 16.8];  v4c_notch_z1 = 2 + ph_trav;   // roof 5.5
v4c_tg_x = [16.6, 18.2];  v4c_tg_y1 = 23.5; // tongues
function v4c_S(stick, press) = paper_z + stick + v4c_sb - press * ph_trav;   // slider bottom (world)
v4c_S_min = v4c_strap_b[1] + 2.05 + 0.2;    // 96.7: cap floor meets the bottom strap
v4c_S_max = v4c_strap_t0 - (v4c_ct - v4c_sb) - 0.2;   // 142.5: cap top meets the top strap

// ======================= frame =======================
// V3's finger (c2_finger) with its front moved to the new front face, so it starts on the print bed
// (V3's started at 25.3, which would now float 7.3 above the bed). Hook geometry unchanged.
module v4c_finger(z0, z1, root_lo) {  // +x side
  translate([fg_x0, v4c_fy0, z0]) cube([fg_x1 - fg_x0, c2_face - 0.25 - v4c_fy0, z1 - z0]);
  translate([fr_x1 - 0.01, v4c_fy0, root_lo ? z0 - 2 : z1]) cube([fg_x1 - fr_x1 + 0.01, c2_y0 - v4c_fy0, 2]);
  cy = c2_y0 + lip_y + 0.2 * sqrt(2);
  tip_x = bev_x + 0.25;
  translate([0, 0, z0]) linear_extrude(z1 - z0)
    polygon([[fg_x0 + 0.01, cy - (fg_x0 - lip_x)], [tip_x, cy + (lip_x - tip_x)],
             [fg_x0 + 0.01, cy + (lip_x - tip_x) + (fg_x0 - tip_x)]]);
}
module v4c_frame() difference() {
  union() {
    for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0, 0]) {
      translate([v4c_fin, v4c_fy0, fg_lo[0]]) cube([fr_x1 - v4c_fin, c2_y0 - v4c_fy0, fg_lo[1] + 2 - fg_lo[0]]);  // lower cheek
      translate([v4c_fin, v4c_fy0, fg_hi[0] - 2]) cube([fr_x1 - v4c_fin, c2_y0 - v4c_fy0, c2_top - fg_hi[0] + 2]); // upper cheek
      translate([v4c_fin, v4c_fy0, fg_lo[1]]) cube([v4c_fbar - v4c_fin, c2_y0 - v4c_fy0, fg_hi[0] - fg_lo[1]]);     // side bar
      v4c_finger(fg_lo[0], fg_lo[1], false);
      v4c_finger(fg_hi[0], fg_hi[1], true);
    }
    translate([-v4c_fin - 0.01, v4c_fy0, v4c_strap_b[0]]) cube([2 * v4c_fin + 0.02, v4c_strap_y1 - v4c_fy0, v4c_strap_b[1] - v4c_strap_b[0]]);
    translate([-v4c_fin - 0.01, v4c_fy0, v4c_strap_t0]) cube([2 * v4c_fin + 0.02, v4c_strap_y1 - v4c_fy0, pk_z1 - v4c_strap_t0 + 0.01]);
    translate([-fr_x1, v4c_fy0, pk_z1]) cube([2 * fr_x1, c2_y0 - v4c_fy0, c2_top - pk_z1]);                       // top bar
    translate([-sk_w / 2 - sk_wall, v4c_fy0, pk_z1]) cube([sk_w + 2 * sk_wall, sk_y1 - v4c_fy0, c2_top - pk_z1]);  // socket
  }
  translate([-sk_w / 2, sk_y - sk_w / 2, c2_top - sk_d]) cube([sk_w, sk_w, sk_d + 1]);                          // I1 hole
  translate([-v4c_mot_d / 2 - 0.5, v4c_strap_y1 - 0.6, v4c_strap_t0 - 1]) cube([v4c_mot_d + 1, 1, pk_z1 - v4c_strap_t0 + 2]);   // motor groove
  for (s = [-1, 1]) translate([s > 0 ? v4c_gs_x[0] : -v4c_gs_x[1], v4c_fy0 - 1, 70]) cube([v4c_gs_x[1] - v4c_gs_x[0], v4c_gs_y1 - v4c_fy0 + 1, 120]);   // guide slots
}

// ======================= pen head =======================
module v4c_cap() difference() {
  translate([-v4c_cw, v4c_cf, v4c_sb - 2.05]) cube([2 * v4c_cw, v4c_cb - v4c_cf, v4c_ct - v4c_sb + 2.05]);
  translate([-v4c_cx, v4c_sl_front, v4c_sb - 0.05]) cube([2 * v4c_cx, 10, v4c_sl_h + 0.1]);
  translate([0, v4c_cf - 1, v4c_sb + v4c_sl_h / 2]) rotate([-90, 0, 0]) cylinder(d = v4c_nut_d + 1, h = 5, $fn = 32);
}
module v4c_pegs() for (sx = [-1, 1], sz = [-1, 1])
  translate([sx * v4c_hole_dx / 2, v4c_sl_front - 0.01, v4c_sb + v4c_sl_h / 2 + sz * v4c_hole_dz / 2]) rotate([-90, 0, 0]) rotate(22.5) {
    cylinder(r = v4c_peg_r, h = v4c_peg_l - 0.5 + 0.01, $fn = 8);
    translate([0, 0, v4c_peg_l - 0.5 + 0.01]) cylinder(r1 = v4c_peg_r, r2 = v4c_peg_r - 0.35, h = 0.5, $fn = 8);
  }
module v4c_columns() for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0, 0])
  translate([v4c_col_x[0], v4c_col_y[0], 0]) cube([v4c_col_x[1] - v4c_col_x[0], v4c_col_y[1] - v4c_col_y[0], v4c_ct]);
module v4c_tongues() for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0, 0]) {
  zb = v4c_sb - 2.05;  y0 = v4c_col_y[1] - 0.2;  y1 = v4c_tg_y1;
  translate([v4c_tg_x[0], 0, 0]) rotate([90, 0, 90]) linear_extrude(v4c_tg_x[1] - v4c_tg_x[0])
    polygon([[y0, zb - (y1 - y0)], [y1, zb], [y1, v4c_ct], [y0, v4c_ct]]);   // 45 deg underside
}
module v4c_notches() for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0, 0])
  translate([v4c_notch_x[0], v4c_notch_y[0], -1]) cube([v4c_notch_x[1] - v4c_notch_x[0], v4c_notch_y[1] - v4c_notch_y[0], v4c_notch_z1 + 1]);
module v4c_head_fixed() difference() { union() { v4c_cap(); v4c_pegs(); v4c_columns(); v4c_tongues(); } v4c_notches(); }
module v4c_head_moving() {
  translate([0, pen_y, 0]) ph_housing();
  translate([-v4c_tooth_x, v4c_tooth_y[0], 0]) cube([2 * v4c_tooth_x, v4c_tooth_y[1] - v4c_tooth_y[0], 2]);   // stop bar
  translate([-ph_lx0 - v4c_lw, ph_yk - 3, 0]) cube([2 * (ph_lx0 + v4c_lw), 3, ph_lz2 + ph_lt]);              // yoke bar
  translate([-5, ph_yk - 0.1, 0]) cube([10, 2.5, ph_lz2 + ph_lt]);                                            // yoke -> housing
}
// leaves; p = how far the moving end is pushed up (drawn as a straight shear, for the views)
module v4c_leaves(p = 0) difference() {
  for (s = [-1, 1], z = [0, ph_lz2]) mirror([s < 0 ? 1 : 0, 0, 0]) {
    a = ph_yk - 0.1;  b = v4c_col_y[0];  k = -p / (b - a);
    multmatrix([[1, 0, 0, 0], [0, 1, 0, 0], [0, k, 1, -k * b], [0, 0, 0, 1]]) translate([ph_lx0, a, z]) cube([v4c_lw, b - a, ph_lt]);
    translate([ph_lx0, b - 0.01, z]) cube([v4c_lw, v4c_leaf_y1 - b + 0.01, ph_lt]);
  }
  v4c_notches();
}
module v4c_head_body() { v4c_head_fixed(); v4c_leaves(0); v4c_head_moving(); }
module v4c_head_parts(d = v4c_pen_d) translate([0, pen_y, 0]) {
  translate([0, 0, ph_grip]) ph_collet(d);
  translate([0, 0, ph_tz0]) ph_sleeve();
}
// proxy (no threads) for the travel sweep: everything that moves with the slider
module v4c_head_proxy() { v4c_head_fixed(); v4c_leaves(0);
  translate([0, pen_y, 0]) cylinder(d = ph_hod2, h = ph_tz1 + ph_skh, $fn = 48);
  translate([-v4c_tooth_x, v4c_tooth_y[0], 0]) cube([2 * v4c_tooth_x, v4c_tooth_y[1] - v4c_tooth_y[0], 2]); }

// ======================= bought parts at the measured sizes (world) =======================
module v4c_stage_at(c) translate([c, 0, 0]) {
  difference() {
    translate([-st_w / 2, v4c_st_front, v4c_st_z0]) cube([st_w, v4c_st_d - 0.02, st_len]);
    translate([-st_w / 2 - 1, v4c_st_front - 1, v4c_run_z0]) cube([st_w + 2, 1 + v4c_sl_back + 0.1, v4c_run_z1 - v4c_run_z0]);
  }
  translate([0, v4c_st_front - v4c_mot_proud + v4c_mot_d / 2, v4c_run_z1 + 0.5]) intersection() {
    cylinder(d = v4c_mot_d, h = v4c_mot_len, $fn = 48);
    translate([-v4c_mot_flat / 2, -v4c_mot_d, 0]) cube([v4c_mot_flat, 2 * v4c_mot_d, v4c_mot_len]);
  }
}
module v4c_slider_at(c, S) translate([c, 0, S]) {
  difference() {
    translate([-v4c_sl_w / 2, v4c_sl_front, 0]) cube([v4c_sl_w, v4c_sl_d + v4c_sl_back, v4c_sl_h]);
    for (sx = [-1, 1], sz = [-1, 1]) translate([sx * v4c_hole_dx / 2, v4c_sl_front - 1, v4c_sl_h / 2 + sz * v4c_hole_dz / 2])
      rotate([-90, 0, 0]) cylinder(d = v4c_hole_d, h = 1 + v4c_hole_dp, $fn = 24);
  }
  translate([0, v4c_sl_front + 0.01, v4c_sl_h / 2]) rotate([90, 0, 0]) cylinder(d = v4c_nut_d, h = v4c_nut_h + 0.01, $fn = 24);
}

// ======================= world placement =======================
v4c_p = v4c_press * ph_trav;
v4c_Sw = v4c_S(v4c_stick, v4c_press);
module v4c_head_at(c, S, p) {   // S = slider bottom (world), p = spring travel used
  translate([c, 0, S - v4c_sb]) { v4c_head_fixed(); v4c_leaves(p); translate([0, 0, p]) v4c_head_moving(); }
}
module v4c_show_blocks() c2_blocks(v4c_c);
module v4c_show_rods()   v4_rods();
module v4c_show_plate()  translate([v4c_c, 0, 0]) c2_plate();
module v4c_show_stage()  v4c_stage_at(v4c_c);
module v4c_show_slider() v4c_slider_at(v4c_c, v4c_Sw);
module v4c_show_frame()  translate([v4c_c, 0, 0]) v4c_frame();
module v4c_show_head()   v4c_head_at(v4c_c, v4c_Sw, v4c_p);
module v4c_show_collet() translate([v4c_c, pen_y, v4c_Sw - v4c_sb + v4c_p + ph_grip]) ph_collet(v4c_pen_d);
module v4c_show_sleeve() translate([v4c_c, pen_y, v4c_Sw - v4c_sb + v4c_p + ph_tz0]) ph_sleeve();
module v4c_show_pen()    translate([v4c_c, pen_y, v4c_Sw - v4c_sb + v4c_p - v4c_stick + 8]) pen();
module v4c_show_bridge() v4_clamp(v4c_c, wedge_in);

module v4c_assembly() {
  color(c_print) frame_base();
  color(c_print) { stand_right_v4(); stand_left_v4(); }
  color("#e0c020") { gib_right(); gib_left(); }
  color(c_wheel) translate([0, pen_y, wheel_z0]) platter_wheel();
  color("#555") translate([0, pen_y, plate_top]) cylinder(d = disc_d, h = pad_t, $fn = 160);
  color("white") translate([0, pen_y, plate_top + pad_t + 0.05]) cylinder(d = disc_d - 4, h = paper_t, $fn = 160);
  color("#1f5f7a") translate([0, pen_y, plate_top + pad_t + paper_t + 0.1]) clamp_ring();
  color(c_dark) translate([mx, col_y0, belt_z]) rotate([-90, 0, 0]) nema17();
  color(c_metal) translate([mx, rod_y + 4.5, belt_z]) rotate([90, 0, 0]) gt2_16t();
  color(c_wheel) translate([-ix, rod_y - 5.075, belt_z]) rotate([-90, 0, 0]) pulley_m3();
  color("#333") v4_belt(v4c_c, wedge_in);
  color(c_metal) { v4c_show_rods(); v4c_show_blocks(); }
  color("#3a9d5d") v4c_show_plate();
  color("#2f8fb3") v4c_show_bridge();
  color("#d8d8d0") { v4c_show_stage(); v4c_show_slider(); }
  color("#e0a020") v4c_show_frame();
  color("#7b5cd6") v4c_show_head();
  color("#e07a35") { v4c_show_collet(); v4c_show_sleeve(); }
  color("#c03030") v4c_show_pen();
}
module v4c_exploded() {   // carriage only, pieces pulled forward (-y) in assembly order
  S = v4c_S(v4c_stick, 0);
  color(c_metal) c2_blocks(0);
  color("#3a9d5d") c2_plate();
  color("#d8d8d0") translate([0, -30, 0]) { v4c_stage_at(0); v4c_slider_at(0, S); }
  color("#e0a020") translate([0, -70, 0]) v4c_frame();
  color("#7b5cd6") translate([0, -120, 0]) v4c_head_at(0, S, 0);
  color("#e07a35") translate([0, -170, S - v4c_sb]) v4c_head_parts();
  color("#c03030") translate([0, -170, S - v4c_sb + 60]) translate([0, pen_y, 0]) pen();
}

// ======================= coupons (I7) and print orientations =======================
module v4c_fit_cap() intersection() { v4c_head_fixed(); translate([-30, -20, v4c_sb - 4]) cube([60, 60, 30]); }
module v4c_fit_frame() intersection() { v4c_frame(); translate([-40, 0, 0]) cube([80, 60, 100.5]); }
module v4c_frame_print() translate([0, 0, -v4c_fy0]) rotate([90, 0, 0]) v4c_frame();   // front face down
module v4c_head_print()  translate([0, -pen_y, 0]) v4c_head_body();                     // upright

// ======================= clash checks =======================
// "v4c_chk": v4c_a (moving with the carriage) against v4c_b (fixed); "v4c_chk2": v4c_a against v4c_b2
// (both on the carriage). v4c_chk_c = carriage centre, v4c_chk_S = slider bottom (-1 = pen touching).
v4c_a = "";  v4c_b = "";  v4c_b2 = "";  v4c_chk_c = 0;  v4c_chk_S = -1;  v4c_chk_p = 0;
module v4c_mov(n, c, S0, p) {
  S = S0 < 0 ? v4c_S(v4c_stick, 0) : S0;
  if (n == "plate")   translate([c, 0, 0]) c2_plate();
  if (n == "frame")   translate([c, 0, 0]) v4c_frame();
  if (n == "blocks")  c2_blocks(c);
  if (n == "stage")   v4c_stage_at(c);
  if (n == "slider")  v4c_slider_at(c, S);
  if (n == "head")    v4c_head_at(c, S, p);
  if (n == "head_parts") translate([c, 0, S - v4c_sb + p]) v4c_head_parts();
  if (n == "bridge")  v4_clamp(c, 0);
  if (n == "bridge1") v4_clamp(c, 1);
  if (n == "pen")     translate([c, pen_y, S - v4c_sb + p - v4c_stick + 8]) pen();
  if (n == "stem")    translate([c - 4, sk_y - 4, c2_top - sk_d]) cube([8, 8, sk_d + 5]);       // chain stem 8.0
  if (n == "stem82")  translate([c - 4.09, sk_y - 4.09, c2_top - sk_d + 0.01]) cube([8.18, 8.18, sk_d + 5]);
  if (n == "stem84")  translate([c - 4.2, sk_y - 4.2, c2_top - sk_d + 0.5]) cube([8.4, 8.4, sk_d + 5]);
  if (n == "carriage") { translate([c, 0, 0]) { c2_plate(); v4c_frame(); } v4c_head_at(c, S, p); v4_clamp(c, 0); }
}
module v4c_fix(n) {
  if (n == "stand_left")  stand_left_v4();
  if (n == "stand_right") stand_right_v4();
  if (n == "stand_left_v3")  stand_left();
  if (n == "stand_right_v3") stand_right();
  if (n == "rods")     v4_rods();
  if (n == "x_motor")  translate([mx, col_y0, belt_z]) rotate([-90, 0, 0]) nema17();
  if (n == "x_pulley") translate([mx, rod_y + 4.5, belt_z]) rotate([90, 0, 0]) gt2_16t();
  if (n == "idler")    translate([-ix, rod_y - 5.075, belt_z]) rotate([-90, 0, 0]) pulley_m3();
  if (n == "ring")     translate([0, pen_y, plate_top + pad_t + paper_t + 0.1]) clamp_ring();
  if (n == "above180") translate([-300, -100, c2_top + 0.01]) cube([600, 300, 100]);
  if (n == "tray_zone") translate([-200, 44, c2_top + 1]) cube([400, 32, 30]);
}
// the head (no threads) at every slider position from v4c_S_min to v4c_S_max, against the frame
module v4c_sweep(c) for (S = [v4c_S_min : 1.9 : v4c_S_max + 0.01]) translate([c, 0, S - v4c_sb]) v4c_head_proxy();

// ======================= part selector =======================
if (part == "v4c_assembly") v4c_assembly();
if (part == "v4c_exploded") v4c_exploded();
if (part == "v4c_show_blocks") v4c_show_blocks();
if (part == "v4c_show_rods")   v4c_show_rods();
if (part == "v4c_show_plate")  v4c_show_plate();
if (part == "v4c_show_stage")  v4c_show_stage();
if (part == "v4c_show_slider") v4c_show_slider();
if (part == "v4c_show_frame")  v4c_show_frame();
if (part == "v4c_show_head")   v4c_show_head();
if (part == "v4c_show_collet") v4c_show_collet();
if (part == "v4c_show_sleeve") v4c_show_sleeve();
if (part == "v4c_show_pen")    v4c_show_pen();
if (part == "v4c_show_bridge") v4c_show_bridge();
// STLs (print orientation), build/v4/stl/
if (part == "carriage_plate")     c2_plate_print();
if (part == "carriage_frame")     v4c_frame_print();
if (part == "penhead_body")       v4c_head_print();
if (part == "penhead_sleeve")     ph_sleeve_print();
if (part == "collet")             ph_collet_print(v4c_pen_d);
if (part == "penhead_fit_cap")    translate([0, -pen_y, -(v4c_sb - 4)]) v4c_fit_cap();
if (part == "carriage_fit_frame") translate([0, 0, -v4c_fy0]) rotate([90, 0, 0]) v4c_fit_frame();
// checks (each must render EMPTY unless noted)
if (part == "v4c_chk")       intersection() { v4c_mov(v4c_a, v4c_chk_c, v4c_chk_S, v4c_chk_p); v4c_fix(v4c_b); }
if (part == "v4c_chk2")      intersection() { v4c_mov(v4c_a, v4c_chk_c, v4c_chk_S, v4c_chk_p); v4c_mov(v4c_b2, v4c_chk_c, v4c_chk_S, v4c_chk_p); }
if (part == "v4c_chk_sweep") intersection() { v4c_sweep(v4c_chk_c); union() { translate([v4c_chk_c, 0, 0]) { v4c_frame(); c2_plate(); } v4c_stage_at(v4c_chk_c); } }
// flex: the moving side (housing, stop bar, yoke) raised by v4c_chk_p against the fixed side (cap,
// columns, tongues). EMPTY up to 3.5; touching from 3.5 on (the stop bar meets the notch roofs).
if (part == "v4c_chk_flex")  intersection() { translate([0, 0, v4c_chk_p]) v4c_head_moving(); v4c_head_fixed(); }
if (part == "v4c_chk_flex_parts") intersection() { translate([0, 0, v4c_chk_p]) v4c_head_parts(); v4c_head_fixed(); }
// flexed leaves against the housing / sleeve (they must not rub while pressing)
if (part == "v4c_chk_flex_leaves") intersection() { v4c_leaves(v4c_chk_p); translate([0, 0, v4c_chk_p]) { translate([0, pen_y, 0]) ph_housing(); v4c_head_parts(); } }
