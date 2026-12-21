// V4 gear base 2 (12-21). DESIGN ONLY, nothing printed. Decision and numbers: docs/v4-gear-base-2.md.
// Tim 12-21: "take a look at the double-gear plan and base plate system again because I wasn't too happy
// with that". No existing file is changed: cad/v4-platter.scad (pads + spindle) and printed-frame.scad stay.
//
// IDEA: his hex connector with 60 belt teeth round its foot. It sits on the shaft of a NEMA 17 in the
// middle, exactly as on the single gear; that motor is NOT plugged in, it is only the platter's ball
// bearing. A second motor beside it turns the connector by belt (16T -> 60T, 3.75 : 1). The platter
// presses onto the hex, as today.
//
// mode = "gear"    this design: base (both motor cages printed on it), gear_collar, wheel.
//        "single"  his single gear UNCHANGED (motor_cage, shaft_collar, platter_wheel of printed-frame.scad)
//                  on a base with the new stand springs + wire clips.
// PowerShell: openscad -D 'part=\"print_base\"' -D 'mode=\"single\"' cad/v4-gear-base-2.scad
//
// PRINTS (gear): base (supports under the cage roof, "on build plate only" UNTICKED, as his cage today),
//   gear_collar (teeth down), wheel (face down). Plus today's clamp ring.
//   build/print/: plate17_gear_base_2.3mf (base + collar), plate18_gear_wheel_2.3mf, plate19_single_base_2.3mf (single mode).
// OWNED: 2 NEMA 17 (platter motor + the spare, docs/components.md: 3 bought), 16T pulley, 220 mm loop,
//   8 M3x8 (no washers here: the roof is 4.0 thick under the heads, so an M3x8 goes 4.0 into the motor).
//
// ASSEMBLY (platter off, everything in view):
//  1 centre motor: lower it into the trough behind the cage, slide forward, 4 screws from the top. No cable.
//    (These screws are under the belt's edge later: moving this motor again means belt and hex off first.)
//  2 drive motor: slide in from the back, 4 screws loose, pulley on its shaft (hub up, 0.5 over the roof).
//  3 belt round the pulley and round the collar's teeth, push the collar down the centre shaft until it stops.
//  4 pull the drive motor back until the belt is tight, tighten its 4 screws.
//  5 press the platter onto the hex.
//
// HEIGHTS (base top = 0): pocket floor -4.8, both motors -3.8 .. 34.2, roof .. 40.2, pulley 40.7 .. 56.7,
// belt 42.2 .. 48.2, collar teeth 40.9 .. 48.0, wheel underside 49.0, shaft tips 57.7, platter face 68.0.
// The collar's height comes from the shaft's tip (as today), not from the taper: the belt stays level
// wherever the taper seats. If the taper seats 1 mm low the wheel lands flat on the toothed ring.
//
// STAND JOINT (base only, his printed stands stay): two springs cut into each rail push the stand inward,
// so its outer hook is always tight against the rail (what the gib did). No extra part.

include <v4-platter.scad>       // read-only: heights, C, clips, pulley, stands, wheel
part = "gb_assembly";
mode = "gear";                  // "gear" | "single"

// ---------- layout ----------
gb_ang = 135;                                   // drive motor direction from the platter centre
gb_ca  = 3;                                     // centre motor slides +-3 front-back (pen line, once)
gb_ten = 3;                                     // belt tension: centre distance C +-3
gb_da  = gb_ca + gb_ten / sin(gb_ang);          // 7.2: drive motor travel each way (front-back)
gb_xd  = v4_C * cos(gb_ang);                    // -49.9
gb_yd  = center_y + v4_C * sin(gb_ang);         // 52.9
gb_in  = motor_w / 2 + motor_fit;               // 21.55 bay half width
gb_wall = 4;
gb_sink = 2;                                    // heads sunk 2.0: 4.0 of roof under them
gb_cf  = center_y - gb_ca - gb_in;              // centre bay front (inside)
gb_df  = gb_yd - gb_da - gb_in;                 // drive bay front (inside)
gb_rb  = 27.5;                                  // centre roof's back edge
gb_tb  = 71.3;                                  // centre trough's back end: the motor is lowered in behind the roof
gb_ztop = v4_mface + v4_roof_t;                 // 40.2
gb_belt_gap = v4_W - (v4_zb + v4_belt_w / 2);

// ---------- gear collar ----------
gb_ring0 = gb_ztop + 0.7;                       // 40.9 teeth bottom = collar bottom
gb_ring1 = v4_W - 1.0;                          // 48.0 teeth top, 1.0 under the wheel
gb_tip   = v4_tip - v4_W;                       // 8.7: the shaft tip's place in wheel coordinates (blind)
gb_ring_r = 60 / PI - v4_gt2_plo;               // 18.84

// ---------- wheel ----------
gb_rel_r0 = hub_d / 2 + 0.5;                    // ribs relieved over the belt from here ...
gb_rel_h  = 2;                                  // ... by this much (belt clears by 2.8)

// ---------- stand springs ----------
sp_L = 36;  sp_t = 2;  sp_slit = 1;             // leaf length, thickness, room behind it
sp_y = [-32, 48];                               // leaf middles
sp_push = 0.45;                                 // leaf bends this much with the stand home (print error +-0.25 is absorbed)
sp_shift = 0.166;                               // stand moves inward until its hook meets the rail (v4-frame.scad gib_shift, measured)
sp_xi  = dt_x - dt_wt / 2;                      // 106.4 rail's inner edge
sp_tipx = sp_xi - dt_fit - sp_shift - sp_push;  // 105.53 bump tip, free
sp_up  = 0.2;                                   // bump one layer higher than the rail (0.25 of room)

echo(str("GB2: C=", v4_C, " drive at ", gb_xd, ",", gb_yd, " travel +-", gb_da, " roof_top=", gb_ztop, " ring ", gb_ring0, "..", gb_ring1,
         " belt gap to wheel ", gb_belt_gap, " (", gb_belt_gap + gb_rel_h, " over the relief) shaft in collar ", v4_tip - gb_ring0,
         " spring k ", 192 * 2500 * (6 * pow(sp_t, 3) / 12) / pow(sp_L, 3), " N/mm"));

// ======================================================================= BASE
module gb_outline() offset(r = 2, $fn = 32) offset(delta = -2) union() {
  translate([gb_xd + gb_in, gb_cf - gb_wall]) square([gb_in + gb_wall - gb_xd - gb_in, gb_rb - gb_cf + gb_wall]);
  translate([gb_xd - gb_in - gb_wall, gb_df - gb_wall]) square([-gb_xd + gb_wall, base_y1 - gb_df + gb_wall]);
}
module gb_bays() {      // the two bays + their floored pockets (1.2 mm of base stays under both)
  translate([-gb_in, gb_cf, v4_floor]) cube([2 * gb_in, gb_tb - gb_cf, v4_mface - v4_floor]);
  translate([gb_xd - gb_in, gb_df, v4_floor]) cube([2 * gb_in, 200, v4_mface - v4_floor]);
}
// roof openings for a motor at [x, y] sliding +-t front-back: his cage's slots, open to the back
module gb_roof_cut(x, y, t) translate([x, y, 0]) {
  hull() for (d = [-t, 100]) translate([0, d, v4_mface - 1]) cylinder(d = shaft_w, h = v4_roof_t + 2);
  hull() for (d = [-t, 100]) translate([0, d, v4_mface - 1]) cylinder(d = boss_w, h = boss_h + 1);
  for (sx = [-1, 1], sy = [-1, 1]) translate([sx * 15.5, sy * 15.5, 0]) {
    translate([0, 0, v4_mface - 1]) obround(3.4, v4_roof_t + 2, t, $fn = 24);
    translate([0, 0, gb_ztop - gb_sink]) obround(6.5, 4, t, $fn = 24);
  }
}
module gb_window(x, y) translate([x, y, 0]) rotate([90, 0, 0]) linear_extrude(20, center = true)
  polygon([[-13, 5], [13, 5], [13, 15], [2, 26], [-2, 26], [-13, 15]]);      // push supports out, air; 45 degree top
module gb_cages() difference() {
  translate([0, 0, -0.01]) linear_extrude(gb_ztop + 0.01) gb_outline();
  gb_bays();
  // (the drive slots run out over the back edge; the centre ones must not touch the drive cage behind them)
  intersection() { gb_roof_cut(0, center_y, gb_ca); translate([-gb_in, -100, 0]) cube([2 * gb_in, 200, 100]); }
  gb_roof_cut(gb_xd, gb_yd, gb_da);
  gb_window(0, gb_cf - gb_wall / 2);
  gb_window(gb_xd - 6, gb_df - gb_wall / 2);
  for (s = [-1, 1]) translate([s * 8, center_y, gb_ztop]) rotate([45, 0, 0]) cube([4, 0.9, 0.9], center = true);   // tick: centre motor's nominal place
}
// ---- stand springs, right side (mirrored for the left) ----
module sp_slot(x0, x1, y0, y1, z0, z1) { r = (x1 - x0) / 2; hull() for (y = [y0 + r, y1 - r]) translate([x0 + r, y, z0]) cylinder(r = r, h = z1 - z0, $fn = 24); }
module sp_cut(yc) {
  sp_slot(sp_xi + sp_t, sp_xi + sp_t + sp_slit, yc - sp_L / 2, yc + sp_L / 2, -base_t - 1, 1);
  sp_slot(sp_tipx - 0.65, sp_xi, yc - sp_L / 2, yc + sp_L / 2, -base_t - 1, 1);
}
module sp_leaf(yc) {
  translate([sp_xi, yc - sp_L / 2 - 1, -base_t]) cube([sp_t, sp_L + 2, base_t]);
  translate([0, yc, -base_t]) linear_extrude(base_t + sp_up)
    polygon([[sp_xi + 1, -6], [sp_xi, -6], [sp_tipx, -2], [sp_tipx, 2], [sp_xi, 6], [sp_xi + 1, 6]]);
}
module gb_springs(bump = true) for (s = [0, 1]) mirror([s, 0, 0]) for (y = sp_y) sp_leaf(y);
module gb_plate() {
  difference() { v4_plate(); for (s = [0, 1]) mirror([s, 0, 0]) for (y = sp_y) sp_cut(y); }
  gb_springs();
}
gb_clips = mode == "gear" ? [[-12, 75.8], [8, 75.8], [28, 75.8]] : [[-32, 70], [-8, 70], [16, 70]];
module gb_base() {
  difference() {
    union() {
      gb_plate();
      if (mode == "gear") gb_cages(); else translate([0, cage_y, 0]) motor_cage();     // single: his cage, unchanged
    }
    if (mode == "gear") gb_bays();
  }
  for (c = gb_clips) v4_clip_pair([c[0], c[1], 0]);
}

// ======================================================================= COLLAR, WHEEL (z 0 = wheel underside)
module gear_collar() difference() {
  union() {
    collar_shape(0, col_top);                                                             // his hex taper
    translate([0, 0, gb_ring1 - v4_W - 0.01]) rotate(30) cylinder(d = col_af(0) * 2 / sqrt(3), h = v4_W - gb_ring1 + 0.02, $fn = 6);
    translate([0, 0, gb_ring0 - v4_W]) gt2_toothed(60, gb_ring1 - gb_ring0);
  }
  fx = shaft_flat + bore_fit - (shaft_d + bore_fit) / 2;                                  // his D-bore, same fit
  z0 = gb_ring0 - v4_W;
  translate([0, 0, z0 - 1]) intersection() {
    cylinder(d = shaft_d + bore_fit, h = gb_tip - z0 + 1);
    translate([-shaft_d, -shaft_d, 0]) cube([shaft_d + fx, 2 * shaft_d, gb_tip - z0 + 2]);
  }
  translate([0, 0, z0 - 0.01]) cylinder(d1 = shaft_d + bore_fit + 1, d2 = shaft_d + bore_fit, h = 0.5);
}
gb_gr0 = v4_groove[0];  gb_gr1 = v4_groove[1];  gb_grt = v4_notch_top - v4_W;             // pulley groove 58.5..83, 10.2 deep
module gb_band(r0, r1, z0, z1) translate([0, 0, z0]) difference() { cylinder(r = r1, h = z1 - z0, $fn = 240); translate([0, 0, -1]) cylinder(r = r0, h = z1 - z0 + 2, $fn = 240); }
module gb_wheel() if (mode == "single") platter_wheel(); else difference() {
  union() {
    platter_wheel();                                          // his wheel: same hex socket, rim, clamp-ring hooks
    gb_band(gb_gr0 - 3, gb_gr1 + 3, 0, w_h);                  // box round the pulley groove: gives back the ribs' lost depth
  }
  gb_band(gb_gr0, gb_gr1, -1, gb_grt);                        // drive pulley + shaft tip pass here
  gb_band(gb_rel_r0, gb_gr0 + 0.01, -1, gb_rel_h);            // belt passes here
}
module gb_collar() if (mode == "gear") gear_collar(); else shaft_collar();

module print_gb_base()   translate([0, 0, base_t]) gb_base();
module print_gb_collar() translate([0, 0, mode == "gear" ? v4_W - gb_ring0 : grip_h]) gb_collar();
module print_gb_wheel()  translate([0, 0, w_h + disc_t]) rotate([180, 0, 0]) gb_wheel();

// ======================================================================= VIEWS
gb_mz = mode == "gear" ? v4_mface : face_z;
module gb_center_motor(dy = 0) translate([0, center_y + dy, gb_mz]) nema17(shaft_len);       // plug to the back
module gb_drive_motor(dy = 0)  translate([gb_xd, gb_yd + dy, v4_mface]) nema17(shaft_len);
module gb_pulley(dy = 0)       translate([gb_xd, gb_yd + dy, v4_pul_z]) gt2_16t();
// belt between the centre (moved dc) and the drive motor (moved dd)
module gb_belt(dc = 0, dd = 0) translate([0, 0, v4_zb - v4_belt_w / 2]) linear_extrude(v4_belt_w) difference() {
  offset(r = 1.1)   gb_belt2(dc, dd);
  offset(r = -0.15) gb_belt2(dc, dd);
}
module gb_belt2(dc, dd) hull() { translate([0, center_y + dc]) circle(d = v4_pd(60), $fn = 96); translate([gb_xd, gb_yd + dd]) circle(d = v4_pd(16), $fn = 48); }
module gb_at_wheel(dy = 0, dz = 0) translate([0, center_y + dy, v4_W + dz]) children();
c_base = "#e8833a";  c_hex = "#f2c414";  c_bear = "#3b7dd8";  c_drv = "#4a4f55";  c_whl = "#7cc3dc";
module gb_top(dz = 0) gb_at_wheel(0, dz) {
  pz = w_h + disc_t + pad_t;
  color("#555") translate([0, 0, w_h + disc_t]) cylinder(d = disc_d, h = pad_t, $fn = 160);
  color("white") translate([0, 0, pz + 0.05]) cylinder(d = disc_d - 4, h = paper_t, $fn = 160);
  color("#1f5f7a") translate([0, 0, pz + paper_t + 0.1]) clamp_ring();
}
module gb_drive_set(dz = 0) if (mode == "gear") translate([0, 0, dz]) { color(c_drv) gb_drive_motor(); color("#c9ced3") gb_pulley(); }
module gb_electronics() color("#2a6db0") translate([ard_x, ard_y, uno_pad]) rotate(-90) { uno(); drivers(); }
module gb_rods() for (z = [rod_lo, rod_hi]) translate([-rod_len / 2, rod_y, z]) rotate([0, 90, 0]) cylinder(d = 8, h = rod_len);
module gb_assembly(stands = true) {
  color(c_base) gb_base();
  color(c_bear) gb_center_motor();
  gb_drive_set();
  color(c_hex) gb_at_wheel() gb_collar();
  if (mode == "gear") color("#202020") gb_belt();
  color(c_whl) gb_at_wheel() gb_wheel();
  gb_top();
  gb_electronics();
  if (stands) { color(c_print) stand_right(); color(c_print) stand_left(); color(c_metal) gb_rods(); }
}
module gb_open() {      // platter off: what he sees while assembling
  color(c_base) gb_base();
  color(c_bear) gb_center_motor();
  gb_drive_set();
  color(c_hex) gb_at_wheel() gb_collar();
  if (mode == "gear") color("#202020") gb_belt();
}
module gb_exploded() {
  color(c_base) gb_base();
  translate([0, 0, 62]) { color(c_bear) gb_center_motor(); gb_drive_set(); }
  color(c_hex) gb_at_wheel(0, 100) gb_collar();
  if (mode == "gear") color("#202020") translate([0, 0, 100]) gb_belt();
  color(c_whl) gb_at_wheel(0, 145) gb_wheel();
}
// cut along the belt line through both shafts, seen square on. Each part is cut on its own so it keeps
// its colour. gb_cut2(): flat slice, 1 mm thick, every part one colour.
module gb_slice() linear_extrude(1) projection(cut = true) rotate([-90, 0, 0]) rotate(mode == "gear" ? 180 - gb_ang : 0) translate([0, -center_y, 0]) children();
module gb_solid_motor() { translate([-motor_w / 2, -motor_w / 2, -motor_len]) cube([motor_w, motor_w, motor_len]); cylinder(d = 22, h = 2); }
module gb_solid_shaft() translate([0, 0, -motor_len + 3]) cylinder(d = 5, h = shaft_len + motor_len - 3, $fn = 32);
module gb_cut2() {
  color(c_base) gb_slice() gb_base();
  color(c_whl) gb_slice() gb_at_wheel() gb_wheel();
  color(c_hex) gb_slice() gb_at_wheel() gb_collar();
  color("#202020") if (mode == "gear") gb_slice() gb_belt();
  color(c_bear) gb_slice() translate([0, center_y, gb_mz]) difference() { gb_solid_motor(); gb_solid_shaft(); for (z = [-7, -motor_len + 2]) gb_ballrow(z); }
  color("#e8edf2") gb_slice() translate([0, center_y, gb_mz]) for (z = [-7, -motor_len + 2]) gb_ballrow(z);
  color("#8c949b") gb_slice() translate([0, center_y, gb_mz]) gb_solid_shaft();
  if (mode == "gear") {
    color(c_drv) gb_slice() translate([gb_xd, gb_yd, v4_mface]) difference() { gb_solid_motor(); gb_solid_shaft(); }
    color("#8c949b") gb_slice() translate([gb_xd, gb_yd, v4_mface]) gb_solid_shaft();
    color("#c9ced3") gb_slice() difference() { gb_pulley(); translate([gb_xd, gb_yd, 0]) cylinder(d = 5.1, h = 100); }
  }
}
module gb_ballrow(z) translate([0, 0, z]) difference() { cylinder(d = 16, h = 5, $fn = 48); translate([0, 0, -1]) cylinder(d = 5, h = 7, $fn = 48); }   // the motor's own bearing (schematic)

// ======================================================================= CHECKS (EMPTY unless marked)
// The wheel turns: it is checked as a swept solid; gb_env proves the real wheel is inside it.
gb_dc = [-gb_ca, 0, gb_ca];
gb_dt = gb_ten / sin(gb_ang);
module gb_sweep(n = 96) scale([1 / cos(180 / n), 1 / cos(180 / n), 1]) rotate_extrude($fn = n) difference() {
  translate([0, 0]) square([bead_out + 0.05, w_h + disc_t + 0.05]);
  translate([gb_gr0 + 0.05, -1]) square([gb_gr1 - gb_gr0 - 0.15, gb_grt + 0.95]);
  translate([gb_rel_r0 + 0.05, -1]) square([gb_gr0 - gb_rel_r0, gb_rel_h + 0.95]);
}
module gb_ring_sweep() translate([0, 0, gb_ring0 - v4_W]) cylinder(r = gb_ring_r + 0.05, h = gb_ring1 - gb_ring0, $fn = 96);
module gb_heads() {      // M3 pan heads 5.6 x 2.4 on both motors, all travel ends
  for (dy = gb_dc) gb_head4(0, center_y + dy);
  for (dy = [-gb_da, 0, gb_da]) gb_head4(gb_xd, gb_yd + dy);
}
module gb_head4(x, y) for (sx = [-1, 1], sy = [-1, 1]) translate([x + sx * 15.5, y + sy * 15.5, gb_ztop - gb_sink]) cylinder(d = 5.6, h = 2.4, $fn = 24);
module gb_drivers(x, y) for (sx = [-1, 1], sy = [-1, 1]) translate([x + sx * 15.5, y + sy * 15.5, gb_ztop + 0.45]) cylinder(d = 5, h = 100, $fn = 24);
// a motor swept in a straight line from a to b: its convex pieces hulled (exact for a straight move)
module gb_moved(a, b) { hull() { translate(a) gb_mbody(); translate(b) gb_mbody(); } hull() { translate(a) gb_mboss(); translate(b) gb_mboss(); }
                        hull() { translate(a) gb_solid_shaft(); translate(b) gb_solid_shaft(); } hull() { translate(a) gb_mplug(); translate(b) gb_mplug(); } }
module gb_mbody() translate([-motor_w / 2, -motor_w / 2, -motor_len - 0.6]) cube([motor_w, motor_w, motor_len + 0.58]);
module gb_mboss() translate([0, 0, -1]) cylinder(d = 22, h = 3, $fn = 32);
module gb_mplug() translate([-8, 20.7, -21]) cube([16, 6, 9]);
gb_pc = [0, center_y, v4_mface];  gb_pd = [gb_xd, gb_yd, v4_mface];
module gb_low() intersection() { gb_base(); translate([-90, -60, -7]) cube([125, 145, 60]); }   // the base without its rails and tray

// plain solids for the checks (same outside sizes as nema17() / gt2_16t(), far faster than their detail)
module gb_smot() { gb_solid_motor(); gb_solid_shaft(); translate([-8, 20.7, -21]) cube([16, 6, 9]);
                   for (x = [-15.5, 15.5], y = [-15.5, 15.5]) translate([x, y, -38.6]) cylinder(d = 5, h = 0.8, $fn = 16); }
module gb_cmot(dy = 0) translate([0, center_y + dy, gb_mz]) gb_smot();
module gb_dmot(dy = 0) translate([gb_xd, gb_yd + dy, v4_mface]) gb_smot();
module gb_pul(dy = 0)  translate([gb_xd, gb_yd + dy, v4_pul_z]) { cylinder(d = 16, h = 9, $fn = 32); cylinder(d = 13, h = 16, $fn = 32); }
if (part == "gb_env")          difference() { gb_wheel(); gb_sweep(); }
if (part == "chk_turn_base")   intersection() { gb_base(); union() for (dy = gb_dc) gb_at_wheel(dy) { gb_sweep(); gb_ring_sweep(); } }
if (part == "chk_turn_drive")  intersection() { gb_at_wheel() { gb_sweep(); gb_ring_sweep(); } union() for (dy = [-gb_dt, 0, gb_dt]) { gb_dmot(dy); gb_pul(dy); } }
if (part == "chk_turn_heads")  intersection() { gb_heads(); union() for (dy = gb_dc) gb_at_wheel(dy) { gb_sweep(); gb_ring_sweep(); } }
if (part == "chk_turn_low")    intersection() { gb_at_wheel(0, -0.75) gb_ring_sweep(); gb_base(); }                 // NOT empty: ring 0.75 low meets the roof (gap is 0.7)
if (part == "chk_belt_wheel")  intersection() { gb_at_wheel() gb_sweep(); for (dy = [-gb_dt, 0, gb_dt]) gb_belt(0, dy); }
if (part == "chk_belt_base")   intersection() { gb_low(); union() for (d = [[0, -gb_dt], [0, gb_dt], [gb_ca, gb_ca + gb_dt], [-gb_ca, -gb_ca - gb_dt]]) gb_belt(d[0], d[1]); }
if (part == "chk_belt_heads")  intersection() { gb_heads(); union() for (d = [[0, -gb_dt], [0, gb_dt], [gb_ca, gb_ca + gb_dt], [-gb_ca, -gb_ca - gb_dt]]) gb_belt(d[0], d[1]); }
if (part == "chk_motor_base")  intersection() { gb_low(); union() { gb_moved(gb_pc - [0, gb_ca, 0], gb_pc + [0, gb_ca, 0]); gb_moved(gb_pd - [0, gb_da, 0], gb_pd + [0, gb_da, 0]); } }   // everywhere in their slots
if (part == "chk_motor_seat")  intersection() { gb_base(); translate([0, 0, 0.2]) { gb_cmot(); gb_dmot(); } }     // NOT empty: both hang from the roof
if (part == "chk_two_motors")  intersection() { gb_cmot(gb_ca); union() for (dy = [-gb_da, gb_da]) gb_dmot(dy); }
gb_back = gb_rb + motor_w / 2 + 0.2 - center_y;   // centre motor just clear of the roof
if (part == "chk_path_center") intersection() { gb_low(); union() { gb_moved(gb_pc, gb_pc + [0, gb_back, 0]); gb_moved(gb_pc + [0, gb_back, 0], gb_pc + [0, gb_back, 60]); } }   // lowered in behind the roof, slid forward
if (part == "chk_path_drive")  intersection() { gb_low(); gb_moved(gb_pd - [0, gb_da, 0], gb_pd + [0, 80, 0]); }
// screwdriver (5 mm shaft), in the assembly order: centre screws before the belt is on, drive screws with it on
if (part == "chk_screwdriver") { intersection() { gb_drivers(0, center_y); union() { gb_low(); gb_at_wheel() gb_ring_sweep(); } }
                                 intersection() { for (dy = [-gb_dt, 0, gb_dt]) gb_drivers(gb_xd, gb_yd + dy);
                                                  union() { gb_low(); gb_at_wheel() gb_ring_sweep(); for (d = [-gb_dt, gb_dt]) gb_belt(0, d); } } }
if (part == "chk_screwdriver_belt") intersection() { gb_drivers(0, center_y); gb_belt(); }                            // NOT empty, known limit: take the belt off to reach the centre motor's screws
if (part == "chk_hex_wheel")   intersection() { gb_at_wheel(0, 0.05) gb_wheel(); gb_at_wheel() gb_collar(); }
if (part == "chk_hex_seat")    intersection() { gb_at_wheel(0, -0.3) gb_wheel(); gb_at_wheel() gb_collar(); }        // NOT empty: the taper wedges
if (part == "chk_shaft_hex")   intersection() { gb_at_wheel(0, 0.02) gear_collar(); translate([0, center_y, v4_mface]) rotate(0) intersection() { cylinder(d = 5, h = shaft_len, $fn = 48); translate([-5, -5, 0]) cube([7, 10, 40]); } }
if (part == "chk_stands")      intersection() { union() { stand_right(); stand_left(); } union() { gb_cage_only(); gb_at_wheel() gb_sweep(); for (dy = [-gb_da, gb_da]) gb_dmot(dy); } }
module gb_cage_only() if (mode == "gear") gb_cages(); else translate([0, cage_y, 0]) motor_cage();
if (part == "chk_uno")         intersection() { union() { gb_cage_only(); gb_cmot(); for (c = gb_clips) v4_clip_pair([c[0], c[1], 0]); } translate([ard_x, ard_y, uno_pad]) rotate(-90) { uno(); drivers(); } }
// stand home, pushed in until 0.03 before its hook touches: only the 4 spring bumps may meet it
module gb_stand_home() translate([-sp_shift + 0.03, 0, 0.01]) stand_right();
module gb_bump_box() for (y = sp_y) translate([sp_tipx - 0.5, y - 7, -7]) cube([2, 14, 9]);
if (part == "chk_stand_rail")  intersection() { gb_stand_home(); difference() { gb_plate(); gb_bump_box(); } }
if (part == "chk_stand_spring") intersection() { gb_stand_home(); gb_plate(); }                                      // NOT empty: the 2 springs push on it
if (part == "chk_stand_bent")  intersection() { gb_stand_home(); translate([sp_push + 0.03 + 0.01, 0, 0]) intersection() { gb_plate(); gb_bump_box(); } }   // springs bent back: touches nothing

// ======================================================================= PARTS
if (part == "gb_assembly")  gb_assembly();
if (part == "gb_nostands")  gb_assembly(false);
if (part == "gb_open")      gb_open();
if (part == "gb_exploded")  gb_exploded();
if (part == "gb_cut")       gb_cut2();
if (part == "gb_base")      gb_base();
if (part == "gb_wheel_under") rotate([180, 0, 0]) gb_wheel();
if (part == "gb_joint")     { color(c_base) intersection() { gb_base(); translate([88, -60, -8]) cube([40, 60, 20]); } color(c_hex) intersection() { gb_springs(); translate([88, -60, -8]) cube([40, 60, 20]); } }
if (part == "print_base")   print_gb_base();
if (part == "print_collar") print_gb_collar();
if (part == "print_wheel")  print_gb_wheel();
