// V4 frame proposals (2026-12-15): (1) a stand-to-base lock that is tight and stable, no bolts;
// (2) X belt ends held and tensioned without zip ties. NEW PARTS ONLY: nothing here replaces the
// V3 files until Tim approves; printed-frame.scad, carriage-2.scad, plotter-parts.scad are only read.
//
// Tim (12-15): "The carraige band is hard to tighten and connect zip ties to. The stand-to-base
// connection is flimsy and not tight or stable." Standing asks: "everything is able to easily come
// apart", "I don't really want to get any more bolts/screws"; stands -> "full trapezoid groove that
// grips the rail".
//
// ============================== 1. STAND LOCK (gib) ==============================
// Why today's stand rocks: the 135 mm sliding half-dovetail needs 0.25 mm per face to slide, and only
// the OUTER flank hooks the rail; the inner side is a 0.4 mm land + 45 deg relief (for printing). So
// the stand can shift 0.5 mm sideways and lift ~0.7-1.4 mm at the foot before anything stops it, and
// a 172 mm tall stand magnifies that at the rods.
// Fix: a GIB, a long tapered PLA strip pushed in from the front into a pocket between the stand and
// the rail's inner flank after the stand is slid home. Its three faces (45 deg ramp on the stand,
// the rail's inner flank, the groove ceiling) wedge the stand INWARD and DOWN: the outer undercut
// flank is pulled tight against the rail, the foot is pressed onto the base, all clearance is gone.
// - Stand change (minimal, from the V3 stand by union/difference, see stand_right_v4): the inner
//   relief is filled and re-cut as a 45 deg lip under the gib + a flat ceiling. Both print without
//   supports with the stand lying on its outer face, exactly as today (45 deg slope + a wall).
// - The ramp is tapered along the groove (1 mm per 100 mm, gib_k), and the gib has the same taper,
//   so it bears along its whole length, not only at the mouth. 1:100 is self-locking (any mu > 0.01).
// - Gib: 120 mm + 12 mm pull tab with a finger hole, 2.6 mm tall, 4.6 mm wide at the front end,
//   3.4 at the tip. Nominal home: front end 15 mm in front of the stand (each 0.1 mm of print error
//   moves that by 10 mm; range flush .. 30 mm out, the tab is always reachable).
// - Preload (reasoned, mu 0.3 ASSUMED): a firm 30 N thumb push gives ~45 N on the ramp -> the stand
//   is pulled inward ~32 N and pressed down ~23 N onto the base; it takes ~30 N to pull the gib out.
//   With the gib in, sliding a stand back off its rail takes roughly 35 N (friction; the rods also tie
//   the two stands together). Forward it can't move (groove end stop, unchanged).
// - Snap catch at the front: considered and NOT used. The gib's home position floats with print
//   error (that is what absorbs it), so a fixed catch would fight it. Forward is already a hard stop.
// - The rail is today's (dt_profile, dt_x, dt_stop, lap top z -3) untouched, so it works on the V3
//   base and the v4-platter base. The stands sit 0.25 mm further inward than today (rods have 2 mm
//   spare in their holes).
// - Fit coupon (~15 min, part "v4_coupon"): 25 mm of rail, 25 mm of v4 groove, the gib's front
//   45 mm + tab. Slide the groove onto the rail, push the gib in: no rock, gib stops 0-30 mm proud.
//   Too loose (gib goes past flush): reprint the gib with gib_fit = +0.1 (each +0.1 = 10 mm earlier).
//
// ============================== 2. BELT BRIDGE + WEDGE TENSIONER ==============================
// Why today's belt is fiddly: each lower-run end wraps a peg, folds back and is zip-tied; tension is
// set once with the idler's 4 mm slot plus re-tying, needing three hands.
// Fix: ONE printed "belt bridge" that keyholes over BOTH existing carriage pegs (Tim's built plate
// and carriage2_plate have the same pegs: x c+-19.5, z 123, d 6.4, exposed y 45.17..54.67, cap d10).
// - Keyholes: push the bridge straight forward over the two caps (held 7 mm high), drop it 7 mm:
//   the shanks click past a 6.2 neck into 6.7 seats. The caps then stop it coming back, the plate
//   stops it going forward. Lift + pull back to remove. Nothing else changes on the carriage.
// - Left belt end: pressed sideways (from behind) into a tight toothed slot (GT2 rack, 8 teeth),
//   Prusa-style, no zip tie, no cover. Cut the end flush with the slot's inner end.
// - Right belt end: pressed into the same kind of slot in a SLIDER (5 teeth). The slider is pulled
//   outward by the belt and held by a WEDGE pushed forward from behind the carriage, between the
//   slider's ear and an inclined post on the bridge's back (both sit behind the belt's plane, between
//   the caps, so the upper belt run passes over everything) (taper 1:3): every 1 mm the wedge goes in pulls the belt end 0.33 mm
//   inward. Full stroke 7.4 mm = 2.47 mm of belt, more than one tooth (2 mm), so ANY belt length is
//   tensioned by picking the tooth, then the wedge. Self-locking (18.4 deg < 2 x atan(mu), mu > 0.17).
//   Thumb push ~14 N at 15 N belt tension (reasoned). Re-tension any time: push the wedge further.
// - The belt ends now come in level above the pegs (z 127.5..128.9) instead of wrapping under them;
//   loop forces cancel inside the bridge, so the pegs only carry the drive force.
// - Clears the idler fork at c -95 and the X pulley/motor at c +78 (chk_* below, all EMPTY); travel
//   unchanged. Top z 133.4: 1.5 under the upper belt run that passes over it (I2 limit is 180).
//   Behind the carriage the wedge handle reaches y ~79 (z 126..133), clear of the stands' columns.
//
// ============================== PARTS (build/v4/stl) ==============================
//  stand_right_v4, stand_left_v4  (print lying on the outer face, no supports, as V3)
//  gib_right, gib_left            (flat, wide face down)          x1 each
//  belt_bridge                    (front face down)               x1
//  belt_slider                    (front face down)               x1
//  belt_wedge                     (flat)                          x1
//  v4_coupon                      (rail + groove + gib pieces, ~15 min)
// No new hardware. Zip ties: none. The idler's M3x25 stays as it is (its slot is now only coarse).
//
// ============================== ASSEMBLY (tool-free) ==============================
//  Stands: 1. slide the two stands + rods onto the base rails as today (from the back, forward to the
//          stop). 2. push one gib into each stand's front inner pocket, thin end first, until it is
//          firmly tight (tab ~15 mm out). Off: pull the tabs, slide the stands back.
//  Belt:   1. bridge over the caps, drop, click. 2. press the left belt end into the left slot, cut
//          flush. 3. belt round idler + pulley, pull snug by hand, press it into the slider slot
//          (slider at its outer stop), cut flush. 4. push the wedge in from behind until the belt is
//          tight. Done (4 steps, was: wrap, fold, zip-tie x2, slide idler, tighten bolt, re-tie).
//
// ============================== PROS / CONS vs V3 ==============================
//  + stands: no rock, no lift, no sideways play; still slide off by hand; no bolts; base unchanged.
//  + belt: no zip ties, no re-tying, tension adjustable after assembly with one thumb, any belt
//    length works; works on Tim's existing carriage plate (no reprint of the plate).
//  - 2 more small prints for the stands (gibs), 3 for the belt; the stands themselves must be
//    reprinted (pocket); the gib must be pulled before the stand can come off.
//  - press-in belt slots depend on the real belt thickness (1.38 ASSUMED): coupon = the bridge
//    itself (~20 min). Too loose -> slot_squeeze up; too tight -> down.
//  - at the far left (c -95) the belt end is ~4.8 mm above the idler's bottom (today ~4.3 below),
//    so the loop is ~0.85 mm longer there (today ~0.5): slightly more tension right at the end of
//    travel (reasoned). On the drawing side (c -80..0) < 0.4 mm.
//
// One part: openscad -D 'part="belt_bridge"' v4-frame.scad   (names at the bottom). From
// PowerShell: -D 'part=\"belt_bridge\"'. Checks: -D 'part=\"chk_clamp_fork\"' -> "top level object is empty".

include <carriage-2.scad>      // world frame, stands, base, carriage2 plate (read only)

part = "v4_assembly";
v4_c     = 0;          // carriage centre (world x) in the views / checks: -95 .. +78
v4_plate = "tim";      // "tim" = Tim's built carriage plate (base_plate), "c2" = carriage2_plate
wedge_in = 0.6;        // wedge position in the views: 0 = just entering, 1 = all the way in
gib_fit  = 0;          // + makes the gib fatter (tighter sooner), after the coupon

// ======================= sizes NOT measured (I7) =======================
belt_t   = 1.38;   // ASSUMED, measure: GT2 belt total thickness (back + teeth)
belt_th  = 0.75;   // ASSUMED: GT2 tooth height
belt_w   = 6;      // ASSUMED, measure: belt width (listing "6"; gear notes saw "-9")
slot_squeeze = 0.05;   // belt slot = belt_t - this (tune after the first bridge print)
peg_cap_y0 = peg_y0 + 2 + 17.67 - 2;   // 54.67 ASSUMED from the TinkerCad model: cap's front face
peg_shank_d = 6.4; peg_cap_d = 10;     // ASSUMED (model): Tim's printed pegs
mu_assumed = 0.3;  // ASSUMED PLA-on-PLA friction (only used for the numbers in the comments)

// ======================= 1. stand lock =======================
gib_k     = 0.01;      // ramp taper: 1 mm sideways per 100 mm along the groove
gib_s0    = -1.3;      // ramp offset at the stand's front face; 0 at the groove's closed back end
ramp_x0   = 103.6;     // ramp line (right stand): x = ramp_x0 + s - z (45 deg; lip under the gib)
// the stand moves inward this much when the gib pushes it over: until the groove's outer flank meets
// the rail's top outer corner (the V3 groove flank is a little steeper than the rail's, so that
// corner touches first: 0.166, measured by chk_stand_base_in)
gib_shift = dt_x + dt_wb / 2 + dt_fit + (dt_wt - dt_wb) / 2 * (dt_h + 0.01) / (dt_fit + dt_h + 0.01) - (dt_x + dt_wt / 2);
gib_g     = 0.03;      // gib clearance on every face at "home" (snug; pushing on adds preload)
gib_zb    = -2.4;      // gib bottom (free; the V between ramp and flank goes on below)
gib_zt    = dt_fit - gib_g;
gib_front = base_y0 - 15;   // gib front end at home
gib_len   = 120;
gib_tab   = 12;
groove_y1 = base_y1 - dt_stop;   // 75: groove's closed back end
flank_c   = (dt_wt - dt_wb) / 2 / (dt_h + 0.01);   // rail flank: x per z
function v4_s(y) = gib_s0 + (y - base_y0) * gib_k;
function rail_xf(z) = dt_x - dt_wb / 2 - flank_c * (z + dt_h + 0.01);   // rail's inner flank (right)

module yslice(y, pts) translate([0, y, 0]) rotate([90, 0, 0]) linear_extrude(0.01, center = true) polygon(pts);
function pocket_sec(s) = [[ramp_x0 + s + 3.02, -3.02], [ramp_x0 + s - dt_fit, dt_fit], [108.5, dt_fit], [108.5, -3.02]];
// the new pocket (cut) and the filled-in old relief (added), right stand frame
module v4_pocket() hull() {
  yslice(base_y0 - 1.5, pocket_sec(v4_s(base_y0 - 1.5)));
  yslice(groove_y1, pocket_sec(v4_s(groove_y1)));
}
module v4_fill() along_y(base_y0, groove_y1) polygon([[100.9, -lap_low], [107.0, -lap_low], [107.0, dt_fit], [100.9, dt_fit]]);
module stand_right_v4() difference() { union() { stand_right(); v4_fill(); } v4_pocket(); }
module stand_left_v4() mirror([1, 0, 0]) difference() { union() { mirror([1, 0, 0]) stand_left(); v4_fill(); } v4_pocket(); }

// gib cross-section for ramp offset s; d shrinks it (lead-in tip). gib_fit is taken off s, which
// moves the ramp face outward = a fatter gib on that face only.
function gib_xl(s, z, d) = ramp_x0 + s - gib_shift - z + (gib_g + d) * sqrt(2);
function gib_xr(z, d)    = rail_xf(z) - (gib_g + d) / cos(atan(flank_c));
function gib_sec(s, d = 0) = let(zb = gib_zb + d, zt = gib_zt - d)
  [[gib_xl(s, zb, d), zb], [gib_xr(zb, d), zb], [gib_xr(zt, d), zt], [gib_xl(s, zt, d), zt]];
module gib_right() {      // world position at home, right stand
  hull() {
    yslice(gib_front, gib_sec(v4_s(gib_front) - gib_fit));
    yslice(gib_front + gib_len - 4, gib_sec(v4_s(gib_front + gib_len - 4) - gib_fit));
    yslice(gib_front + gib_len, gib_sec(v4_s(gib_front + gib_len) - gib_fit, 0.35));   // lead-in tip
  }
  // pull tab with a finger hole, in front of the stand
  sec = gib_sec(v4_s(gib_front) - gib_fit);
  xm = (sec[2][0] + sec[3][0]) / 2;
  difference() {
    hull() {
      yslice(gib_front + 0.01, sec);
      translate([xm, gib_front - gib_tab + 5, gib_zb]) cylinder(r = 5, h = gib_zt - gib_zb, $fn = 48);
    }
    translate([xm, gib_front - gib_tab + 5, gib_zb - 1]) cylinder(d = 5.5, h = 5, $fn = 32);
  }
}
module gib_left() mirror([1, 0, 0]) gib_right();
module print_gib_right() translate([0, 0, gib_zt]) rotate([0, 180, 0]) gib_right();   // wide face down
module print_gib_left()  translate([0, 0, gib_zt]) rotate([0, 180, 0]) gib_left();
module print_stand_right_v4() translate([0, 0, col_x1]) rotate([0, 90, 0]) stand_right_v4();
module print_stand_left_v4()  translate([0, 0, col_x1]) rotate([0, -90, 0]) stand_left_v4();

// fit coupon: 25 mm of rail (printed flat like the base), 25 mm of the v4 groove (lying on its
// outer cut face like the stand), and the gib's front 45 mm + tab (flat)
cp_y0 = base_y0;  cp_y1 = base_y0 + 25;
module v4_coupon_rail()   intersection() { frame_base(); translate([101, cp_y0, -base_t - 0.5]) cube([23, 25, base_t + 1]); }
module v4_coupon_groove() intersection() { stand_right_v4(); translate([101, cp_y0, -lap_low - 1]) cube([23, 25, lap_low + tongue_top + 2]); }
module v4_coupon_gib()    intersection() { gib_right(); translate([90, gib_front - gib_tab - 1, -5]) cube([30, gib_tab + 1 + 45, 10]); }
module v4_coupon() {
  translate([-101, -cp_y0, base_t]) v4_coupon_rail();
  translate([0, 35, 124]) rotate([0, 90, 0]) translate([0, -cp_y0, 0]) v4_coupon_groove();
  translate([-60, 40 - gib_front, gib_zt]) rotate([0, 180, 0]) v4_coupon_gib();   // wide face down
}

// ======================= 2. belt bridge, slider, wedge =======================
// Bridge coordinates: x from the carriage centre, y and z world.
br_y0  = cb_y1 + 0.33;              // 45.5: front face, 0.33 behind the plate's middle block
br_y1  = peg_cap_y0 - 0.32;         // 54.35: back face, 0.32 in front of the caps
br_wall = 1.45;
sl_y0  = br_y0 + br_wall;           // 46.95: slot bottoms = the belt's front edge
br_x   = 24.5;
br_z0  = lo_top + 0.7;              // 117.2: 0.7 over the lower bearing blocks (SC8UU 34 ASSUMED)
br_ins = 7.0;                       // held this much higher while it is pushed over the caps
// top: the belt's UPPER run passes over the carriage in the same plane (its teeth come down to
// ~134.9 at the motor end), so the bridge stays 1.5 under that; with br_ins it still passes under
// the upper blocks (144.5) while being pushed on
br_z1  = belt_z + 5.09 - belt_th - 0.7 - 1.5;   // 133.4 (5.09 / 0.7: the model's pulley + teeth)
seat_d = 6.7;  neck_w = 6.2;  mouth_w = 10.6;
mouth_z = peg_zc - br_ins + peg_cap_d / 2 + 0.3;   // 121.3: the cap fits under it while pushing on
bf = 127.5;                          // belt back face = slot floor (seat top 126.35 + 1.15)
bc = bf + belt_t - slot_squeeze;     // 128.83: slot ceiling = rack roots
// slider + wedge. The wedge works BEHIND the bridge (y 54.6 .. 62, out of the belt's plane, between
// the two caps): the slider's ear reaches back through the open back of its pocket, the bridge's
// post stands behind its back face, the wedge goes between them and is pushed forward (-y).
sl_len  = 11;  up_w = 3.5;           // slider bar length, ear thickness
w_k     = 1 / 3;  w_tip = 2.5;       // wedge taper and tip thickness (= the slider's adjust range)
w_stroke = 7.4;
wz_y0   = br_y1 + 0.25;              // 54.6: wedge tip when all the way in
wz_y1   = wz_y0 + w_stroke;          // 62.0: wedge tip when just entering
sp_x1   = 15.5;                      // slider pocket right end (the right seat starts at 16.15)
xs_max  = sp_x1 - 0.2 - sl_len;      // 4.3: slider (inner end) with the wedge just entering
xs_min  = xs_max - w_k * w_stroke;   // 1.83: wedge all the way in
x_pf0   = xs_min + up_w + w_tip;     // 7.83: the post's inclined face at wz_y0
post_x1 = 14;                        // post's outer side (the right cap starts at 14.5)
sp_x0   = xs_min - 0.5;
sp_z0 = bf - 1.5;  sp_z1 = bc + 1.97;   // slider pocket 126.0 .. 130.8
function wedge_yt(t) = wz_y1 - t * w_stroke;
function slider_xs(t) = x_pf0 + w_k * (wedge_yt(t) - wz_y0) - w_tip - up_w;

module xz_extrude(y0, y1) translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0) children();
module rack2d(x0, x1, zc) for (x = [x0 + 1 : 2 : x1 - 1])
  polygon([[x - 0.5, zc + 0.01], [x + 0.5, zc + 0.01], [x + 0.38, zc - 0.7], [x - 0.38, zc - 0.7]]);
module belt_slot2d(x0, x1) difference() { translate([x0, bf]) square([x1 - x0, bc - bf]); rack2d(x0, x1, bc); }

module belt_bridge_body() difference() {
  xz_extrude(br_y0, br_y1) offset(r = 1.5) offset(delta = -1.5) translate([-br_x, br_z0]) square([2 * br_x, br_z1 - br_z0]);
  // keyholes: wide mouth (the cap passes), 6.2 neck (snap), 6.7 seat
  for (s = [-1, 1]) translate([s * peg_x, 0, 0]) xz_extrude(br_y0 - 1, br_y1 + 1) {
    translate([-mouth_w / 2, br_z0 - 1]) square([mouth_w, mouth_z - br_z0 + 1]);
    translate([-neck_w / 2, mouth_z - 0.01]) square([neck_w, peg_zc - mouth_z]);
    translate([0, peg_zc]) circle(d = seat_d, $fn = 64);
  }
  xz_extrude(sl_y0, br_y1 + 1) {
    belt_slot2d(-br_x - 1, -7.5);                                          // left belt end (fixed)
    polygon([[-br_x - 1, bf + 0.01], [-br_x + 2.5, bf + 0.01], [-br_x - 1, bf - 3.5]]);   // entry
    translate([-7.5, bf - 0.9]) square([4, bc - bf + 2.4]);                // tail room
    translate([sp_x0, sp_z0]) square([sp_x1 - sp_x0, sp_z1 - sp_z0]);     // slider pocket
    translate([15, bf - 0.1]) square([br_x + 1 - 15, bc - bf + 0.9]);       // right guide
    polygon([[br_x + 1, bf - 0.09], [br_x - 2.5, bf - 0.09], [br_x + 1, bf - 3.5]]);      // entry
  }
}
// the post behind the bridge (+ a shelf the wedge rests on); its inner side is the inclined face
post_y1 = wz_y1 + 1;
module belt_post() {
  translate([0, 0, sp_z0]) linear_extrude(br_z1 - sp_z0)
    polygon([[x_pf0, br_y1 - 0.01], [post_x1, br_y1 - 0.01], [post_x1, post_y1],
             [x_pf0 + w_k * (post_y1 - wz_y0), post_y1]]);
  translate([sp_x0, br_y1 - 0.01, sp_z0 - 0.8]) cube([post_x1 - sp_x0, post_y1 - br_y1 + 0.01, 0.8]);
}
module belt_bridge() { belt_bridge_body(); belt_post(); }
module belt_slider(xs) {
  xz_extrude(sl_y0 + 0.1, br_y1 - 0.1) difference() {
    translate([xs, sp_z0 + 0.2]) square([sl_len, sp_z1 - sp_z0 - 0.4]);
    belt_slot2d(xs + 2, xs + sl_len + 1);
  }
  // ear: back through the pocket's open back, then up to full height behind the bridge
  // (45 degree step up, so it prints standing on the slider's front face without supports)
  z0 = sp_z0 + 0.2;  z1 = sp_z1 - 0.2;  z2 = br_z1 - 0.2;
  translate([xs, 0, 0]) rotate([90, 0, 90]) linear_extrude(up_w)
    polygon([[br_y1 - 0.11, z0], [post_y1, z0], [post_y1, z2], [wz_y0 + z2 - z1, z2], [wz_y0, z1], [br_y1 - 0.11, z1]]);
}
wd_z0 = sp_z0 + 0.1;  wd_z1 = br_z1 - 0.3;
module belt_wedge(t) {      // t = how far in (0..1)
  yt = wedge_yt(t);  xu = slider_xs(t) + up_w + 0.02;
  le = w_stroke + 1;  hl = 8;          // engaged part, then the handle
  translate([0, 0, wd_z0]) linear_extrude(wd_z1 - wd_z0) {
    polygon([[xu, yt], [xu + w_tip - 0.04, yt], [xu + w_tip - 0.04 + w_k * le, yt + le], [xu, yt + le]]);
    translate([xu, yt + le - 0.01]) square([w_tip + w_k * le - 0.04, hl]);       // handle
    translate([xu - 1.5, yt + le + hl - 3]) square([w_tip + w_k * le + 3, 3]);    // grip bar
  }
}
// the belt (for the pictures): same upper run as today, lower ends level into the bridge
module v4_belt(c, t) {
  xs = slider_xs(t);
  zt = bf + belt_t - belt_z;           // the belt's tooth side in the slots (relative to belt_z)
  translate([0, sl_y0 + belt_w, belt_z]) rotate([90, 0, 0]) linear_extrude(belt_w) {
    ring_arc([-ix, 0], 6.37, belt_t, -1);
    ring_arc([mx, 0], 5.09, belt_t, 1);
    run([-ix, 6.37], [mx, 5.09], 1, belt_t);
    run([-ix, -6.37], [c - br_x, zt], -1, belt_t);
    run([c - br_x, zt], [c - 7.6, zt], -1, belt_t);
    run([mx, -5.09], [c + br_x, zt], -1, belt_t);
    run([c + br_x, zt], [c + xs + 2.1, zt], -1, belt_t);
  }
}
// carriage pieces in world (c = carriage centre)
module tim_plate(c) translate([c - 28.5, c2_face - 2, belt_z + 47.5]) rotate([-90, 0, 0]) base_plate();
module v4_plate_at(c) if (v4_plate == "c2") translate([c, 0, 0]) c2_plate(); else tim_plate(c);
module v4_clamp(c, t = wedge_in) translate([c, 0, 0]) { belt_bridge(); belt_slider(slider_xs(t)); belt_wedge(t); }
module v4_rods() for (z = [rod_lo, rod_hi]) translate([-rod_len / 2, rod_y, z]) rotate([0, 90, 0]) cylinder(d = 8, h = rod_len);

// ======================= views =======================
module v4_assembly(c = v4_c, t = wedge_in) {
  color(c_print) frame_base();
  color(c_print) stand_right_v4();
  color(c_print) stand_left_v4();
  color("#e0c020") { gib_right(); gib_left(); }
  color(c_dark) translate([mx, col_y0, belt_z]) rotate([-90, 0, 0]) nema17();
  color(c_metal) translate([mx, rod_y + 4.5, belt_z]) rotate([90, 0, 0]) gt2_16t();
  color(c_metal) v4_rods();
  color(c_wheel) translate([-ix, rod_y - 5.075, belt_z]) rotate([-90, 0, 0]) pulley_m3();
  color(c_metal) c2_blocks(c);
  color("#3a9d5d") v4_plate_at(c);
  color("#2f8fb3") translate([c, 0, 0]) belt_bridge();
  color("#7b5cd6") translate([c, 0, 0]) belt_slider(slider_xs(t));
  color("#e0a020") translate([c, 0, 0]) belt_wedge(t);
  color("#333") v4_belt(c, t);
}
// the carriage seen from behind, without the rods' far ends
show_blocks = true;
module v4_clamp_view(c = 0, t = wedge_in) {
  if (show_blocks) color(c_metal) c2_blocks(c);
  color("#3a9d5d") v4_plate_at(c);
  color(c_metal) for (z = [rod_lo, rod_hi]) translate([c - 45, rod_y, z]) rotate([0, 90, 0]) cylinder(d = 8, h = 90);
  color("#2f8fb3") translate([c, 0, 0]) belt_bridge();
  color("#7b5cd6") translate([c, 0, 0]) belt_slider(slider_xs(t));
  color("#e0a020") translate([c, 0, 0]) belt_wedge(t);
  color("#333") intersection() { v4_belt(c, t); translate([c - 45, 0, 0]) cube([90, 200, 300]); }
}
// stand foot close-up and its section (cut at y = -30, seen from the front)
module v4_lock_view(cut = false) intersection() {
  union() {
    color(c_print) frame_base();
    color("#e07a35") stand_right_v4();
    color("#e0c020") gib_right();
  }
  if (cut) translate([95, -30, -8]) cube([30, 60, 16]);
  else translate([95, -90, -8]) cube([80, 120, 40]);
}
// today's foot section at the same cut, for comparison
module v3_lock_section() intersection() {
  union() { color(c_print) frame_base(); color("#e07a35") stand_right(); }
  translate([95, -30, -8]) cube([30, 60, 16]);
}

// flat sections through the foot at y = sec_y, seen from the front: V3 today (left) and V4 with the
// gib pushed home (right, the stand moved inward by gib_shift as it is when the gib is tight)
sec_y = -30;
module foot_cut(dx = 0) intersection() {
  linear_extrude(1) projection(cut = true) rotate([-90, 0, 0]) translate([dx, -sec_y, 0]) children();
  translate([99 + dx, -7, -1]) cube([27, 12, 3]);
}
module v4_lock_sections() {
  color("#9aa3ab") foot_cut() frame_base();
  color("#e07a35") translate([0, 0, 0.5]) foot_cut() stand_right();
  translate([30, 0, 0]) {
    color("#9aa3ab") foot_cut() frame_base();
    color("#e07a35") translate([0, 0, 0.5]) foot_cut() translate([-gib_shift, 0, 0]) stand_right_v4();
    color("#e0c020") translate([0, 0, 1]) foot_cut() gib_right();
  }
  color("black") translate([0, 0, 3]) {
    translate([112, 6, 0]) text("V3 today", size = 1.6, halign = "center");
    translate([142, 6, 0]) text("V4 + gib (yellow)", size = 1.6, halign = "center");
  }
}
// the V4 groove + pocket as the stand lies on the printer (world -x = up): every face is a wall,
// a 45 deg slope or a 0.25-deep step, nothing hangs in the air
module v4_print_section() {
  rotate(-90) {
    color("#e07a35") foot_cut() stand_right_v4();
    color("#e0c020", 0.5) translate([0, 0, 1]) foot_cut() translate([gib_shift, 0, 0]) gib_right();
  }
  color("black") translate([0, 0, 3]) {
    translate([-9, -96, 0]) text("printer UP", size = 1.4, halign = "center");
    translate([-9, -98, 0]) text("^", size = 1.6, halign = "center");
    translate([0, -127.5, 0]) text("bed = stand's outer face (45 mm further down)", size = 1.1, halign = "center");
    translate([6, -112, 0]) text("yellow: gib (separate part)", size = 1.1, halign = "left");
  }
}
// tensioner close-up: bridge, slider, wedge, belt ends (no plate)
module v4_tensioner_view(t = wedge_in) {
  color("#2f8fb3") belt_bridge();
  color("#7b5cd6") belt_slider(slider_xs(t));
  color("#e0a020") belt_wedge(t);
  color("#333") intersection() { v4_belt(0, t); translate([-40, 0, 110]) cube([80, 200, 22]); }
}
// how the bridge goes on: held 7 mm high and pushed forward over the caps, then dropped
module v4_insert_view() {
  color("#3a9d5d") v4_plate_at(0);
  color(c_metal) c2_blocks(0);
  color("#2f8fb3", 0.85) translate([0, 18, br_ins]) belt_bridge();
  color("#7b5cd6") translate([0, 30, 30]) belt_slider(slider_xs(0));
  color("#e0a020") translate([0, 45, 30]) belt_wedge(0);
}
// every v4 print on one picture, as it lies on the bed
// the small prints on one 256 x 256 bed (outline drawn), as they lie
module v4_print_small() {
  color("#ddd") translate([0, 0, -0.6]) difference() { cube([256, 256, 0.5]); translate([2, 2, -1]) cube([252, 252, 3]); }
  color("#e0c020") translate([119, 92, 0]) print_gib_right();
  color("#e0c020") translate([-74, 92, 0]) print_gib_left();
  color("#2f8fb3") translate([90, 145, 0]) translate([0, 0, -br_y0]) rotate([90, 0, 0]) belt_bridge();
  color("#7b5cd6") translate([130, 145, 0]) translate([0, 0, -(sl_y0 + 0.1)]) rotate([90, 0, 0]) belt_slider(0);
  color("#e0a020") translate([150, -50, 0]) translate([0, 0, -wd_z0]) belt_wedge(0);
  color("#e07a35") translate([215, 50, 0]) v4_coupon();
}
// one stand as it lies on the bed (outer face down), seen from the side the groove opens to
module v4_print_stand() color("#e07a35") print_stand_right_v4();

// ======================= clash checks (each must render EMPTY) =======================
chk_c = 0;
module v4_tim_pegs(c) intersection() { tim_plate(c); translate([c - 30, cb_y1 + 0.01, 100]) cube([60, 20, 40]); }
module v4_c2_pegs(c) intersection() { translate([c, 0, 0]) c2_plate(); translate([c - 30, cb_y1 + 0.01, 100]) cube([60, 20, 40]); }
module v4_insert_sweep(c) for (dy = [0 : 1 : 12]) translate([c, dy, br_ins]) belt_bridge();

// ======================= part selector =======================
if (part == "v4_assembly")   v4_assembly();
if (part == "v4_clamp_view") v4_clamp_view(v4_c);
if (part == "v4_lock_view")  v4_lock_view(false);
if (part == "v4_lock_cut")   v4_lock_view(true);
if (part == "v3_lock_cut")   v3_lock_section();
if (part == "v4_tensioner")  v4_tensioner_view();
if (part == "v4_lock_sections") v4_lock_sections();
if (part == "v4_insert")     v4_insert_view();
if (part == "v4_print_small") v4_print_small();
if (part == "v4_print_stand") v4_print_stand();
if (part == "v4_print_section") v4_print_section();
// STLs (print orientation)
if (part == "stand_right_v4") print_stand_right_v4();
if (part == "stand_left_v4")  print_stand_left_v4();
if (part == "gib_right")      print_gib_right();
if (part == "gib_left")       print_gib_left();
if (part == "belt_bridge")    translate([0, 0, -br_y0]) rotate([90, 0, 0]) belt_bridge();
if (part == "belt_slider")    translate([0, 0, -(sl_y0 + 0.1)]) rotate([90, 0, 0]) belt_slider(0);
if (part == "belt_wedge")     translate([0, 0, -wd_z0]) belt_wedge(0);
if (part == "v4_coupon")      v4_coupon();
// world pieces
if (part == "w_stand_right_v4") stand_right_v4();
if (part == "w_gib_right")      gib_right();
if (part == "w_clamp")          v4_clamp(v4_c);
// checks
if (part == "chk_gib_base")      intersection() { union() { gib_right(); gib_left(); } frame_base(); }
if (part == "chk_gib_stand_r")   intersection() { gib_right(); translate([-gib_shift, 0, 0]) stand_right_v4(); }
if (part == "chk_gib_stand_l")   intersection() { gib_left(); translate([gib_shift, 0, 0]) stand_left_v4(); }
// (the stands are lifted 0.01: the foot sits flat on the base, a 0-thick contact that CGAL reports)
if (part == "chk_stand_base")    intersection() { translate([0, 0, 0.01]) union() { stand_right_v4(); stand_left_v4(); } frame_base(); }
if (part == "chk_stand_base_in") intersection() { translate([0, 0, 0.01]) union() { translate([-gib_shift + 0.03, 0, 0]) stand_right_v4(); translate([gib_shift - 0.03, 0, 0]) stand_left_v4(); } frame_base(); }
if (part == "chk_v3_stand_base") intersection() { translate([0, 0, 0.01]) union() { stand_right(); stand_left(); } frame_base(); }
if (part == "chk_clamp_fork")    intersection() { union() { v4_clamp(-95, 0); v4_clamp(-95, 1); } union() { stand_left_v4(); translate([-ix, rod_y - 5.075, belt_z]) rotate([-90, 0, 0]) pulley_m3(); } }
if (part == "chk_clamp_motor")   intersection() { union() { v4_clamp(78, 0); v4_clamp(78, 1); } union() { stand_right_v4(); translate([mx, rod_y + 4.5, belt_z]) rotate([90, 0, 0]) gt2_16t(); translate([mx, col_y0, belt_z]) rotate([-90, 0, 0]) nema17(); } }
if (part == "chk_clamp_blocks")  intersection() { union() { v4_clamp(chk_c, 0); v4_clamp(chk_c, 1); } union() { c2_blocks(chk_c); v4_rods(); } }
if (part == "chk_clamp_tim")     intersection() { union() { v4_clamp(chk_c, 0); v4_clamp(chk_c, 1); } tim_plate(chk_c); }
if (part == "chk_clamp_c2")      intersection() { union() { v4_clamp(chk_c, 0); v4_clamp(chk_c, 1); } translate([chk_c, 0, 0]) c2_plate(); }
if (part == "chk_insert_tim")    intersection() { v4_insert_sweep(chk_c); union() { v4_tim_pegs(chk_c); c2_blocks(chk_c); } }
if (part == "chk_insert_c2")     intersection() { v4_insert_sweep(chk_c); union() { v4_c2_pegs(chk_c); c2_blocks(chk_c); } }
if (part == "chk_slider_t0")     intersection() { belt_bridge(); union() { belt_slider(slider_xs(0)); belt_wedge(0); } }
if (part == "chk_slider_t1")     intersection() { belt_bridge(); union() { belt_slider(slider_xs(1)); belt_wedge(1); } }
if (part == "chk_wedge_slider")  intersection() { belt_slider(slider_xs(0.5)); belt_wedge(0.5); }
if (part == "chk_clamp_upper_run") intersection() { union() { v4_clamp(-95, 0); v4_clamp(0, 1); v4_clamp(78, 0); }
  translate([0, sl_y0 + belt_w, belt_z]) rotate([90, 0, 0]) linear_extrude(belt_w) run([-ix, 6.37], [mx, 5.09], 1, belt_t); }
if (part == "chk_clamp_tray")   intersection() { v4_clamp(chk_c, 0); translate([-200, 0, c2_top]) cube([400, 200, 100]); }
