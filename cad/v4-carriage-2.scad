// V4 carriage, revision 2 (2026-12-21): the pen head LOCKS into the frame. New carriage_frame_t + penhead_body_t only.
// NEW FILE ONLY: v4-carriage.scad stays as it was until Tim approves ("make sure our old design is kept until I
// approve something"). This file includes it and replaces 5 modules (frame, cap, pegs, columns, tongues), so
// every v4c_* view, export and clash check of the old file runs on the new parts from here.
//
// Tim (12-21): "yeah go ahead and make the recommended changes to the design." = T-shaped tabs that slide into
// the carriage frame and lock there, no screws, only the frame and the pen head reprinted.
//
// WHY: the old head hung on 4 pegs (2.5 mm, printed sideways in mid-air) by friction alone.
// HOW: each side tongue now has 3 T-tabs reaching outward behind a lip in the frame's slot (z = head coordinates):
//   A  low, rigid (z 18.5-22.5): takes the pull at the bottom of the head, the direction drawing pushes it.
//   B  top, rigid (z 66-73.5): safety catch, 0.3 behind the lip; the head cannot leave the slider.
//   C  between them, on a springy arm (z 58-63.5): presses forward on the lip, which seats the cap back on the slider and
//      swings A forward onto its lip. That takes the play out: no contact is left loose.
//   The lip has one opening per tab, only where the tabs are with the slider ALL THE WAY UP. C is wider than
//   A's opening and B is taller than C's, so no tab falls into a lower opening on the way down.
// ON:  jog the slider all the way up, push the head straight back on, hold it, jog down 8 mm or more. Locked.
// OFF: jog all the way up, pull the head straight forward.
// OTHER CHANGES: the top strap starts 2.2 higher, so the head can go to the slider's real top end (before, it
//   hit the strap 2 mm early). Side bars 2 mm wider (x 24). Pegs now have a 45 deg underside (they print
//   without hanging); they only locate the head, the cap's floor and roof carry up / down.
// MEASURED in CAD (12-21): held at slider bottom 106.95 .. 141 (pen stick-out 3.4 .. 26.6, press 3, pen-up 2); path on at
//   143.9 .. 144.65 free; travel 96.7 .. 144.45 free; hard tipping limits with the arms ignored < 0.6 deg back / 0.2 deg
//   forward = 0.5 / 0.2 mm at a pen tip 12 below the housing (57 below the slider). At slider bottom about 131 .. 135 (pen sticking out more than ~22) B passes
//   C's opening and only A and C hold.
// REASONED: arms push ~0.8 N together at 0.6 bend (E 2400), enough to keep the play out up to ~18 Nmm of backward tipping.
// NOT verified: anything on the real machine. ASSUMED: the slider reaches S 144.45 (from Tim's end-cap and length
//   measurements); the arm's force (E of PLA); the load the micro stage can push.
include <v4-carriage.scad>
part = "v4c_assembly";

// ---- replaced values (the old file's formulas pick these up) ----
v4c_fbar  = 24.0;                  // was 22
v4c_strap_t0 = 157.25;             // was 155.05
v4c_gs_x  = [16.3, 19.0];          // slot neck (was 16.3 .. 18.5)
v4c_gs_y1 = 24.2;
v4c_tg_x  = [16.6, 18.7];          // tongue (was 16.6 .. 18.2)

// ---- the lock ----
tl_top = v4c_run_z1 - v4c_sl_h;    // 144.45: slider bottom with the slider at its real top end
tl_x1  = 20.2;                     // A and B reach out to here; their openings 0.2 further
tl_xc  = 21.5;                     // C reaches further out, so it rides past the A / B openings on solid lip
tl_xg  = 21.8;                     // groove's outer wall
tl_D   = 0;                        // checks: every convex piece of the tongues swept up by this much
tl_lip = 21.5;                     // lip's back face (the lip is y 18.0 .. 21.5)
tl_ga  = 0.1;  tl_gb = 0.3;        // gap in front of A / B with the cap flat on the slider
tl_pre = 0.6;                      // C stands this far in front of the lip's back face when free
tl_A = [18.5, 22.5];  tl_B = [66, 73.5];  tl_C = [58, 63.5];
tl_at = 2.0;                       // arm thickness
tl_sy = 20.2;                      // rigid spine in front of the arm ends here
tl_slit = 37.5;                    // the arm starts here
tl_dn = 0.8;  tl_up = 0.4;         // opening is this much longer than the tab, below / above
tl_arm = 0;                        // arm deflection drawn (0 = free; tl_pre + 0.05 = riding on the lip)
tl_noarm = false;                  // checks: rigid parts only

module v4c_frame() difference() {
  union() {
    for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0, 0]) {
      translate([v4c_fin, v4c_fy0, fg_lo[0]]) cube([fr_x1 - v4c_fin, c2_y0 - v4c_fy0, fg_lo[1] + 2 - fg_lo[0]]);
      translate([v4c_fin, v4c_fy0, fg_hi[0] - 2]) cube([fr_x1 - v4c_fin, c2_y0 - v4c_fy0, c2_top - fg_hi[0] + 2]);
      translate([v4c_fin, v4c_fy0, fg_lo[1]]) cube([v4c_fbar - v4c_fin, c2_y0 - v4c_fy0, fg_hi[0] - fg_lo[1]]);
      v4c_finger(fg_lo[0], fg_lo[1], false);
      v4c_finger(fg_hi[0], fg_hi[1], true);
    }
    translate([-v4c_fin - 0.01, v4c_fy0, v4c_strap_b[0]]) cube([2 * v4c_fin + 0.02, v4c_strap_y1 - v4c_fy0, v4c_strap_b[1] - v4c_strap_b[0]]);
    translate([-v4c_fin - 0.01, v4c_fy0, v4c_strap_t0]) cube([2 * v4c_fin + 0.02, v4c_strap_y1 - v4c_fy0, pk_z1 - v4c_strap_t0 + 0.01]);
    translate([-fr_x1, v4c_fy0, pk_z1]) cube([2 * fr_x1, c2_y0 - v4c_fy0, c2_top - pk_z1]);
    translate([-sk_w / 2 - sk_wall, v4c_fy0, pk_z1]) cube([sk_w + 2 * sk_wall, sk_y1 - v4c_fy0, c2_top - pk_z1]);
  }
  translate([-sk_w / 2, sk_y - sk_w / 2, c2_top - sk_d]) cube([sk_w, sk_w, sk_d + 1]);
  translate([-v4c_mot_d / 2 - 0.5, v4c_strap_y1 - 0.6, v4c_strap_t0 - 1]) cube([v4c_mot_d + 1, 1, pk_z1 - v4c_strap_t0 + 2]);
  for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0, 0]) tl_slot();
}
module tl_slot() {
  translate([v4c_gs_x[0], v4c_fy0 - 1, 70]) cube([v4c_gs_x[1] - v4c_gs_x[0], v4c_gs_y1 - v4c_fy0 + 1, 120]);  // neck
  translate([v4c_gs_x[0], tl_lip, 70]) cube([tl_xg - v4c_gs_x[0], v4c_gs_y1 - tl_lip, 120]);   // groove behind the lip
  for (t = [tl_A, tl_B, tl_C]) {
    gx = (t == tl_C ? tl_xg : tl_x1 + 0.2) - v4c_gs_x[0];
    z0 = tl_top - v4c_sb + t[0] - tl_dn;  z1 = tl_top - v4c_sb + t[1] + tl_up;
    translate([v4c_gs_x[0], v4c_fy0 - 1, z0]) cube([gx, tl_lip - v4c_fy0 + 1.5, z1 - z0]);                    // opening
    if (t == tl_C) tl_ramp(z0, 1.2, 3, gx); else tl_ramp(z0, 0.4, 1, gx);                                                                       // ramp onto the lip
  }
  tl_ramp(fg_lo[0], -1, -2, tl_xg - v4c_gs_x[0]);                                                                         // lead-in at the frame's bottom end
}
// wedge cut off the lip's back edge at height z: d deep at the edge, h long below it (negative = above it)
module tl_ramp(z, d, h, gx) translate([v4c_gs_x[0], 0, 0]) rotate([90, 0, 90]) linear_extrude(gx)
  polygon([[tl_lip - abs(d), z], [tl_lip + 0.5, z - h - 0.5 * h / abs(d)], [tl_lip + 0.5, z + sign(h) * 0.5], [tl_lip - abs(d), z + sign(h) * 0.5]]);

module v4c_cap() difference() {
  translate([-v4c_cw, v4c_cf, v4c_sb - 2.05]) cube([2 * v4c_cw, v4c_cb - v4c_cf, v4c_ct - v4c_sb + 2.05]);
  translate([-v4c_cx, v4c_sl_front, v4c_sb - 0.05]) cube([2 * v4c_cx, 10, v4c_sl_h + 0.1]);
  translate([0, v4c_cf - 1, v4c_sb + v4c_sl_h / 2]) rotate([-90, 0, 0]) cylinder(d = v4c_nut_d + 1, h = 5, $fn = 32);
  translate([-v4c_mot_d / 2 - 1, v4c_cb - 0.5, v4c_sb + v4c_sl_h]) cube([v4c_mot_d + 2, 1, 5]);   // clears the motor at the top end
}
// same section as before (octagon, light press in the 2.2 hole), 2.1 long, underside rising 45 deg
module v4c_pegs() for (sx = [-1, 1], sz = [-1, 1])
  translate([sx * v4c_hole_dx / 2, v4c_sl_front - 0.01, v4c_sb + v4c_sl_h / 2 + sz * v4c_hole_dz / 2]) difference() {
    rotate([-90, 0, 0]) rotate(22.5) cylinder(r = v4c_peg_r, h = 2.11, $fn = 8);
    rotate([90, 0, 90]) translate([0, 0, -2]) linear_extrude(4) polygon([[0.21, -1.2], [3, 1.59], [3, -1.2]]);
  }
module v4c_columns() for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0, 0])
  translate([v4c_col_x[0], v4c_col_y[0], 0]) cube([v4c_col_x[1] - v4c_col_x[0], v4c_col_y[1] - v4c_col_y[0], tl_B[1]]);

module tl_sw() hull() { children(); translate([0, 0, tl_D]) children(); }
module tl_yz(x0, x1, p) translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0) polygon(p);
// tab: y yf..yb, z t, from the tongue out to tl_x1, underside 45 deg outward, front edges eased by e over 2e
module tl_tab(t, yf, yb, e, x1 = tl_x1) {
  xi = v4c_tg_x[1] - 0.01;  w = x1 - xi;
  tl_sw() intersection() {
    translate([0, yb, 0]) rotate([90, 0, 0]) linear_extrude(yb - yf) polygon([[xi, t[0]], [xi + w, t[0] + w], [xi + w, t[1]], [xi, t[1]]]);
    tl_yz(xi - 1, x1 + 1, [[yf, t[0] + w + e], [yf, t[1] - 2 * e], [yf + e, t[1]], [yb, t[1]], [yb, t[0]], [yf + e + w / 2, t[0]]]);
  }
}
module v4c_tongues() for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0, 0]) {
  y0 = v4c_col_y[1] - 0.2;  y1 = v4c_tg_y1;  zb = tl_A[0];
  af = tl_lip - tl_pre;                                    // arm front, free
  tl_sw() tl_yz(v4c_tg_x[0], v4c_tg_x[1], [[y0, zb - (y1 - y0)], [y1, zb], [y1, tl_slit], [y0, tl_slit]]);
  tl_sw() tl_yz(v4c_tg_x[0], v4c_tg_x[1], [[y0, tl_slit - 1], [tl_sy, tl_slit - 1], [tl_sy, tl_B[1]], [y0, tl_B[1]]]);
  tl_sw() tl_yz(v4c_tg_x[0], v4c_tg_x[1], [[tl_sy - 1, tl_C[1] - 3], [tl_sy, tl_C[1] - 2], [y1, tl_C[1] - 2 + y1 - tl_sy], [y1, tl_B[1]], [tl_sy - 1, tl_B[1]]]);   // over the arm's tip
  tl_tab(tl_A, tl_lip + tl_ga, y1, 0.3);
  tl_tab(tl_B, tl_lip + tl_gb, y1, 0.3);
  if (!tl_noarm) {
    d = tl_arm;
    tl_sw() tl_yz(v4c_tg_x[0], v4c_tg_x[1], [[af, tl_slit - 0.01], [af + tl_at, tl_slit - 0.01], [af + tl_at + d, tl_C[0]], [af + d, tl_C[0]]]);
    tl_sw() translate([0, d, 0]) tl_yz(v4c_tg_x[0], v4c_tg_x[1], [[af, tl_C[0] - 0.01], [af + tl_at, tl_C[0] - 0.01], [af + tl_at, tl_C[1]], [af, tl_C[1]]]);
    tl_tab(tl_C, af + d, af + tl_at + d, 0.4, tl_xc);
  }
}

// ======================= lock checks and views =======================
tl_S = 118.55;  tl_dy = 0;                 // slider bottom (world), head pulled forward by -tl_dy
module tl_head(S, dy) translate([0, dy, S - v4c_sb]) v4c_head_fixed();
// EMPTY / not empty: the head pulled forward against the frame
if (part == "tl_chk_pull") intersection() { tl_head(tl_S, tl_dy); v4c_frame(); }
// not empty: the same, top half of the head only (does B alone hold the top?)
if (part == "tl_chk_top") intersection() { tl_head(tl_S, tl_dy); v4c_frame(); translate([-50, 0, tl_S]) cube(100); }
// hard limits of tipping, arms ignored: head turned tl_rot degrees about the slider face's lower edge (+: pen tip goes
// back, B stops it) or upper edge (-: pen tip comes forward, A stops it). Empty = still free, not empty = stopped.
tl_rot = 0;
if (part == "tl_chk_tip") intersection() { v4c_frame();
  translate([0, v4c_sl_front, tl_S + (tl_rot > 0 ? 0 : v4c_sl_h)]) rotate([tl_rot, 0, 0]) translate([0, -v4c_sl_front, -v4c_sb - (tl_rot > 0 ? 0 : v4c_sl_h)]) v4c_tongues(); }
// EMPTY: the head's whole path on, at the slider's top end (tl_S = 144.45), against frame + stage
if (part == "tl_chk_path") intersection() {
  for (y = [0 : 0.5 : 9]) tl_head(tl_S, -y);
  union() { v4c_frame(); v4c_stage_at(0); c2_plate(); } }
// EMPTY with tl_arm = 0.65 and tl_D = the travel: the exact volume the tongues, tabs, columns and cap pass
// through from slider bottom tl_S up to tl_S + tl_D
if (part == "tl_chk_sweep") intersection() {
  translate([0, 0, tl_S - v4c_sb]) { v4c_tongues();
    for (s = [-1, 1]) translate([s * 17.5 - 3, v4c_col_y[0], 0]) cube([6, v4c_col_y[1] - v4c_col_y[0], tl_B[1] + tl_D]);
    translate([-v4c_cw, v4c_cf, v4c_sb - 2.05]) cube([2 * v4c_cw, v4c_cb - 0.5 - v4c_cf, v4c_ct - v4c_sb + 2.05 + tl_D]);
    for (s = [-1, 1]) translate([s * 12 - 2.7, v4c_cb - 1, v4c_sb - 2.05]) cube([5.4, 1, v4c_ct - v4c_sb + 2.05 + tl_D]); }
  union() { v4c_frame(); v4c_stage_at(0); c2_plate(); } }
// EMPTY, quick versions of v4c_chk / v4c_chk2 / v4c_chk_flex* for the head: only the changed half (cap, pegs, columns,
// tongues), without the housing's threads (that half is the old file's, 8 minutes a check)
if (part == "tl_chk_world") intersection() { translate([v4c_chk_c, 0, tl_S - v4c_sb]) v4c_head_fixed(); v4c_fix(v4c_b); }
if (part == "tl_chk_2") intersection() { translate([v4c_chk_c, 0, tl_S - v4c_sb]) v4c_head_fixed(); v4c_mov(v4c_b2, v4c_chk_c, tl_S, 0); }
if (part == "tl_chk_flex") intersection() { v4c_head_fixed(); translate([0, 0, v4c_chk_p]) {
  translate([0, pen_y, 0]) { cylinder(d = ph_hod2, h = ph_tz1, $fn = 96); cylinder(d = ph_skd, h = ph_tz1 + ph_skh, $fn = 96); cylinder(d = 17, h = 150); }
  translate([-v4c_tooth_x, v4c_tooth_y[0], 0]) cube([2 * v4c_tooth_x, v4c_tooth_y[1] - v4c_tooth_y[0], 2]); } }
module tl_scene(S, dy) {
  color("#e0a020") v4c_frame();
  color("#d8d8d0") { v4c_stage_at(0); v4c_slider_at(0, S); }
  color("#7b5cd6") translate([0, dy, 0]) v4c_head_at(0, S, 0);
}
if (part == "tl_view") tl_scene(tl_S, tl_dy);
if (part == "tl_view_cut") {   // cut across the slot at x tl_cutx: seen from the outside
  color("#e0a020") intersection() { v4c_frame(); translate([-60, -50, 0]) cube([60 + tl_cutx, 150, 300]); }
  color("#d8d8d0") { v4c_stage_at(0); v4c_slider_at(0, tl_S); }
  color("#7b5cd6") intersection() { translate([0, tl_dy, tl_S - v4c_sb]) v4c_head_proxy(); translate([-60, -50, 0]) cube([60.03 + tl_cutx, 150, 300]); }
}
tl_cutx = 19.6;  tl_cutz = 100;
if (part == "tl_view_cutz") {  // cut at height tl_cutz: the T in its slot, seen from above
  color("#e0a020") intersection() { v4c_frame(); translate([-60, -50, 0]) cube([120, 150, tl_cutz]); }
  color("#d8d8d0") intersection() { union() { v4c_stage_at(0); v4c_slider_at(0, tl_S); } translate([-60, -50, 0]) cube([120, 150, tl_cutz + 0.06]); }
  color("#7b5cd6") intersection() { translate([0, tl_dy, tl_S - v4c_sb]) v4c_head_proxy(); translate([-60, -50, 0]) cube([120, 150, tl_cutz + 0.03]); }
}
if (part == "carriage_frame_t") v4c_frame_print();
if (part == "penhead_body_t")   v4c_head_print();
