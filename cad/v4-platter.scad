// V4 platter side (DESIGN ONLY, nothing printed; the V3 / gear-reduction files are untouched).
// 2026-12-15. Tim: "The platter isn't automatically centered to the base plate and needs extra
// components to fasten to it. The platter isn't solidly level and wiggles easily with our new
// double-gear system at the bottom. We need to use a machine to cut the little rod to the right
// length. ... I think we should make a double gear version and a single gear version, both having
// the platter motor holder and whatnot printed with the base plate."
// Standing asks kept: "everything is able to easily come apart", "I don't really want to get any
// more bolts/screws", "I don't want the motor to fall through ... no solid holes through the base
// plate", wire guides for the Y (platter) motor cord.
//
//
// ===================================================================== 2026-12-16: TIM'S VERDICT
// "I'm not sure why you changed the direct design. Our old design with the solid little connector piece
// to the motor and the hex indent was a great design and had virtually zero wobble. I also don't know why
// you did the motor wedge design. our old motor cage design was great."
// -> drive = "direct" below is REJECTED (Tim 2026-12-16). The single-gear version is TODAY's build:
//    cad/printed-frame.scad frame_base (motor_cage) + shaft_collar + platter_wheel (hex taper socket),
//    unchanged. The direct code here is kept (nothing is deleted) but is not a V4 option.
// -> the WEDGE is REJECTED for both drives. GEAR (the only V4 drive) now holds the motor in an old-style
//    CAGE: walls printed with the base, a separate flat roof on 4 pins, the motor hanging from the roof by
//    its own 4 M3 face screws in slots, slid +-3 along the belt line for belt tension (as today's cage
//    and gr_roof). Everything else of V4 gear (3 pads, tracks, 16 mm spindle, clips, outline) is kept.
//    Text below that describes the wedge / pocket / hooks / direct is the 12-15 proposal, kept for the
//    record; where it differs, this block and the PARTS / ASSEMBLY / CLASH CHECKS sections win.
//
// Switches:  drive = "gear"   16T metal pulley on the motor -> 60T ring on the wheel, his 220 mm loop
//                                (3.75 : 1, same numbers as cad/gear-reduction.scad). THE V4 DRIVE.
//            drive = "direct"  REJECTED 2026-12-16 (see above). Was: the motor shaft turns the wheel
//                                itself through a D-bore, motor wedged in a pocket.
//            support = "slide" (gear default, $0), "bb" (a 6 mm ball in a cup on each support), or
//                      "stops" (DIRECT only, its default): the wheel rides on the motor's own ball
//                      bearings through the tight D-bore, as on V2/V3 (Tim: it turns great); the 3 pads
//                      sit 0.3 mm BELOW the track and only touch when the pen or a hand tips the rim.
//            center_y below = where the platter centre is; it must match the real pen line.
// openscad -D 'part=\"v4_base\"' -D 'drive=\"direct\"' cad/v4-platter.scad   (parts: bottom of file)
//
// ===================================================================================== WHAT IT IS
// 1. ROOT CAUSE of the wobble today: the wheel stands on a tiny base. Gear version: one idler + a
//    printed stand-in, 17 mm apart, on a 3 mm rod; direct version: the motor's own shaft through a
//    printed taper. A pen pressing at r 90 has a 5-10x lever over that base, so any play shows up
//    5-10x bigger at the pen.
// 2. FIX: the wheel now RESTS ON 3 SUPPORT PADS printed into the base, far from the centre:
//      A  under the pen line itself (the pen only ever draws on the -x side, along y = center_y),
//         r 90: pad covers r 84..96, so every pen position r 0..92 is inside the support triangle;
//      B  front right, r 90;   C  back, r 51 (the Uno tray and the back edge leave no room further out).
//    Three points always sit flat (a 4th would rock), so the wheel cannot wiggle; a 4th pad D (front,
//    r 51) is 0.5 mm LOW and only touches if someone pushes the front rim down (clamp-ring snapping).
//    The wheel's underside has two flat printed track rings (r 44..58 and r 83.5..101.5) that ride on
//    the pads. Why not a full ring race at r 70-90: the base reaches only 58 mm in front of the
//    centre (front edge y -55) and the Uno tray starts 38 mm from it, so a full circle fits only at
//    r < ~33, a worse lever than these three points (see SUPPORT OPTIONS).
// 3. CENTRING: gear = a fat printed spindle (16 mm, part of the base) goes up into a blind bore in
//    the wheel: no rod, nothing to cut, the base itself centres the platter. Direct = the motor shaft
//    is the spindle; the motor sits in a pocket of the base and a wedge pushes it against the pocket's
//    +x wall, so the shaft always lands on the same spot.
// 4. [12-15 proposal, WEDGE REJECTED 12-16: gear now uses the cage, see the verdict block and PARTS.]
//    MOTOR HOLDER printed with the base: an open-top pocket with a 1.2 mm floor (no hole through the
//    base; the motor can't drop out), two snap hooks over the motor's face edge (it can't be lifted
//    out by accident), a notch for the plug, and ONE printed wedge:
//      gear:   the wedge sits between the motor and the pocket's wheel-side wall; pushing it down moves
//              the motor away from the wheel = belt tension (+-2 mm around C = 70.61). The belt pulls
//              the motor back onto the wedge, so motor + wedge are clamped: no play, no screws.
//      direct: the wedge pushes the motor against the +x wall: that wall is the datum that puts the
//              shaft on the centre, and the flat contact stops the motor body twisting (no backlash).
//    NOT the 4 face screws the brief allowed: a roof for them printed with the base needs supports
//    (V3 base, 11-12 slice; the gear sled's roof became a separate print for that reason, 11-16).
//    The pocket needs no screws at all; the motor's 4 M3 screws become spares.
// 5. Same outline, dovetail rails, Uno tray and stand interface as frame_base (today's stands fit).
//    Wire clips (pairs of printed L-hooks, push the cord under one from each side) take the platter
//    motor cord to the Uno tray's back-left corner.
//
// ======================================================================= HEIGHTS (world, base top = 0)
// Platter face v4_top = plate_top + raise = 68.0 = where the wheel is TODAY with collar 3 and in
// cad/gear-reduction.scad (W 49.0). (The V3 model's plate_top 65.5 is 2.5 lower; the real build was
// already at 68.) Stands, rods and carriage do not change.
// GEAR (12-16, cage; = gear-reduction.scad's stack exactly, read from its echo): pocket floor -4.8, motor
// body -3.8 (hangs 1.0 over the floor), face 34.2 = wall tops = roof underside, roof top 40.2, pulley
// 40.7..56.7 (hub up, 0.5 over the roof), belt 42.2..48.2 (centre 45.2), 60T ring teeth 41.7..48.7, ring
// bottom 39.7, wheel underside 49.0, shaft tip 57.7, groove in the wheel underside r 58.5..83 up to 59.2.
// (direct, rejected: motor on the pocket floor, face 33.8, tip 57.3.)
//
// ======================================================================= PARTS
// Gear (12-16): PRINT v4 base_gear (walls of the motor cage printed with it, 4 pins on top),
//         wheel_gear (4 key slots 4.5 wide through the face + a rim notch, 12-16), roof_gear (separate
//         flat print, top face down, no supports) + today's clamp ring.
//         OWNED: platter NEMA 17 + its 4 M3 face screws (as in today's cage), one 16T aluminium pulley
//         (he has 5), one 220 mm GT2 loop (he has 2).
//         NO LONGER NEEDED: 3 mm rod (no cutting), idler + stand-in, sled, sled's 4 M3x8 + nuts, collar 3.
//         Cage: walls front + wheel side 5 thick (pins), outer 4, BACK OPEN (plug/cord side) up to the
//         roof; pocket under the motor with a 1.2 floor (no hole through). Roof 6 thick: shaft slot 8,
//         boss channel 23.5 x 3 deep, 4 screw slots 3.4 with heads sunk 3.5 (d 6.5), all +-3 along the
//         belt line; 4 holes 3.4 for the 3 mm pins. Why separate: printed with the walls the roof is a
//         ~51 x 48 mm bridge full of holes (gr_roof, 11-16: Bambu filled the cage with support).
//         Wedge: REJECTED (Tim 12-16), not printed (build/v4/stl/wedge.stl is the old proposal).
// Direct: REJECTED 12-16 (single gear = today's printed-frame.scad build). Was: base_direct,
//         wheel_direct, wedge.
// Both:   a dab of grease on the 3 pads / in the cups (any grease or petroleum jelly; ASSUMED on hand).
// bb:     + 3 balls 6 mm (steel, or airsoft BBs; +1 spare). NOT owned as far as the notes say.
//
// ======================================================================= ASSEMBLY (no tools except
// the pulley's own set-screw key in the gear version)
// Gear (12-16, cage):  1 motor onto the roof's underside, plug toward the roof's open back edge, 4 face
//           screws loosely through the slots (screwdriver from the top).  2 pulley onto the shaft from
//           above, hub up, lower flange ~0.5 over the roof, set screw on the flat.  3 roof onto the walls
//           (4 pins into its holes), motor hanging into the cage; cord out the open back into the clips
//           (push it under each L-hook from alternate sides).  4 belt over the wheel's 60T ring; lower the
//           wheel onto the spindle, hooking the belt over the pulley; it settles on the 3 pads.
//           5 belt tension: screws loose; reach in from the open back and slide the motor away from
//           the wheel until the belt is taut; turn the wheel until the notch on its rim points at the
//           motor (back-left, over the cage's outer wall): the 4 slots in the wheel face are then over
//           the 4 screw heads; tighten them through the slots with a 2.5 hex key / small screwdriver
//           (key path checked at both slide ends: chk_key_wheel, chk_key_drive).  6 pad, paper, clamp
//           ring as today (they cover the slots). Re-tension later: clamp ring, paper, pad off, same.
//         Apart: lift the wheel off, lift the roof off the pins with the motor hanging on it.
// [Direct, REJECTED 12-16:]
// Direct: 1 motor into its pocket, plug toward the Uno (+x notch), hooks click.  2 wedge into the -x
//           gap, press down firmly.  3 wheel's D-bore onto the shaft (turn until the flat lines up),
//           press down until it sits on the 3 pads.  4 pad, paper, clamp ring.
//         stops: in step 3 lay 3 layers of printer paper (~0.3 mm) on each of the 3 pads, press the wheel
//           down onto them, pull the paper out: the tight D-bore holds that height (the bore has 2.2 mm
//           spare above the shaft tip, so motor/screw-head tolerances don't matter).
// Then in the app: Calibrate -> Find center (center gap), and for gear Calibrate turn test
// ($101 x 3.75 = 16.667 steps/degree at 1/8, same as gear-reduction.scad).
//
// ======================================================================= GEAR vs DIRECT (12-15 comparison;
// direct is REJECTED 12-16, gear's "wedge" rows now read "cage + roof, motor's own 4 screws")
//               | gear (double)                              | direct (single)
// parts         | base, wheel, wedge; pulley + belt (owned)  | base, wheel, wedge
// angle step    | 3.75x finer (0.06 deg/step at 1/8)        | 0.225 deg/step at 1/8 (0.35 mm at r 90)
// torque margin | ~3x dry, ~6-8x greased (below)             | stops ~4-5x; slide ~1x dry, ~2x greased
// backlash      | belt teeth + stretch, small; the motor is  | D-bore on the shaft (Tim's proven collar
//               | clamped on the wedge, no play              | fit, "the D-flat alone is perfect")
// centring      | spindle, part of the base (+-0.25 radial)  | shaft in a wedged pocket (+-0.1)
// set-up        | belt tension with the wedge (once)         | nothing to adjust
// print (solid) | base 262 cm3 + wheel 376 + wedge 3.5        | base 235 + wheel 361 + wedge 3.5
// Claude's pick: GEAR + slide. Direct + SLIDE has little torque to spare (the wheel slides instead of
// turning in the motor's ball bearings), which is why direct defaults to STOPS: nothing slides, the
// motor only sees pen drag (~2.7 Ncm -> ~4-5x margin), and the pads cap the tip at 0.3 mm.
// STOPS (direct): wheel height and level come from the motor shaft, as V2/V3; the pads are a safety
//   net. Tip until pad A touches (measured, chk_tilt_*): 0.179 deg -> 0.28 mm at the pen (r 90),
//   0.32 at the wheel rim (r 102.5), 0.33 at the clamp ring (r 104.2). NOT verified: the motor's
//   rotor end play (a wave washer, typically ~0.1-0.2 ASSUMED) lets the pen push the whole wheel down
//   by that much, using up part of the 0.3 gap; if the pads then rub, set the paper shim at 4 layers.
//
// STICK-SLIP (reasoned): PLA on PLA grips harder at rest than while sliding (static mu > kinetic), so at
//   the slow platter speeds of drawing a sliding pad can stick, the motor winds up, then it jumps:
//   a jerky angle. How big depends on how springy the drive is: direct = the stepper's own stiffness
//   (~10 N.m/rad ASSUMED) -> a 0.03 N.m friction jump moves the wheel ~0.003 rad = ~0.3 mm at r 90:
//   VISIBLE. Gear = 3.75^2 x stiffer at the wheel, softened by belt stretch (~60 N.m/rad overall) ->
//   ~0.05 mm: below the pen line width. Grease narrows the static/kinetic gap a lot. bb does NOT fully
//   avoid it: the ball rolls on the wheel's track but slides in its cup (steel on greased PLA: lower
//   and steadier friction than PLA on PLA, so less stick-slip, but still a sliding contact). Only
//   STOPS avoids it outright (nothing slides in normal running). Hence: gear + slide (greased) is fine;
//   direct must not slide -> stops.
//
// ======================================================================= SUPPORT OPTIONS (reasoned)
// slide (recommended): PLA pad on the PLA track. mu ~0.3 dry, ~0.1 greased (ASSUMED, textbook PLA
//   values). $0. Wears in slowly; the grease ring on each pad holds grease.
// bb: one 6 mm ball snapped into a cup on each support, rolling on the wheel's track. The ball rolls
//   on the wheel but SLIDES in its cup, so the drag is about the same as a greased pad; what it gains
//   is a hard contact that does not wear a groove in the wheel. Ball count 3 (+1 spare). Steel 6 mm
//   balls ~$5-8 / 100, airsoft BBs ~$5 / 1000 (both UNVERIFIED prices, not looked up).
// caged thrust race (asked for, NOT used): a full ring of balls must be one radius all round. Gear:
//   the belt runs 5 mm under the wheel from the ring to the pulley, so a cage under r 83 hits it,
//   and outside r 83 the base has no room at the front/back. Direct: it fits only around the motor at
//   r ~34 (26 balls at 8 mm pitch); the pen at r 92 would then tip the wheel at ~1.4 N (lever 58 vs
//   34). With the 3 pads the pen at r 92 is still over pad A (r 84..96): it cannot tip the wheel at all.
// Tipping by hand: pressing the FRONT rim (r 104) tips the wheel at ~0.3 x its weight (front edge of
//   the triangle is 23 mm from the centre); stop D (0.5 mm low, r 51) catches it after ~1 mm at the rim.
// lazy Susan (NOT used): 6 in (150 mm) square plate ASSUMED: needs 75 mm in front of the centre (base
//   has 58) and covers the Uno tray. 4 in (100 mm) ASSUMED: its balls run at r ~40 (worse than the
//   pads) and it covers the Uno tray's corner. ~$5-10 each (UNVERIFIED).
//
// Wobble at the rim (pen at r 90; reasoned, NOT measured):
//   today gear: stand-in bore ~0.1 play a side over 17 mm -> ~1 mm free rocking at r 90, plus 3 mm rod
//     bending. today direct: motor bearings + printed taper -> ~0.1-0.3 mm.
//   V4: the pen pushes straight down over pad A, inside the triangle -> no rocking at all. Left: the
//     track's print flatness (~+-0.1) -> the face rises/falls ~0.1-0.2 mm as it turns (slow; the
//     spring pen takes it); a fixed tilt from pad height error ~0.1 deg (same).
// Friction torque (wheel ~0.30 kg rotating incl. clamp ring/pad ASSUMED, pen 1 N ASSUMED, pen drag on
//   paper 0.3 N ASSUMED). Pad loads (statics of the triangle): A 31 %, B 36 %, C 32 % -> mean r 77.5.
//   pads: mu (2.9 N x 77.5 + 1 N x 90) = 95 N.mm dry / 32 greased; pen drag 27 N.mm; gear spindle
//   (belt pull ~10 N, r 8) 24 dry / 8 greased.
//   direct needs ~12 Ncm dry / ~6 greased from the motor; 17HE15-1504S 42 Ncm holding at 1.5 A ->
//     ~20 Ncm at the TMC2209's 0.7 A, less at speed (~10-14) -> dry = no margin, greased ~2x.
//   gear needs (95+24+27)/3.75 = 3.9 Ncm dry / 1.8 greased at the motor -> ~3x / ~6-8x margin.
//   (0.30 kg is on the heavy side: the wheel STL is 376 cm3 solid; sliced at 15 % infill it should
//   weigh well under that. Lighter = less pad friction.)
//
// ======================================================================= ASSUMED (measure before print)
//   center_y = pen_y (3.0) from the carriage model; measure the real pen line (see center_y).
//   motor 42.3 wide, 38 long, back screw heads 0.6 proud (v4_heads), shaft 23.5: listing / model.
//   belt 6 mm wide (listing says 6, sold as "-9"): a 9 mm belt does not fit the 16T pulley.
//   motor cord ~4.5 mm (v4_cord). Ball 6.0 (airsoft 5.95). Grease on hand.
// NOT verified: everything about the real fit; print flatness of the track; wedge holding under motor
// vibration; hook stiffness; friction numbers; no slicer run (Bambu CLI refused the flattened presets
// with a plain STL), so "no supports" is from the geometry: every overhang is <= 45 deg or <= 1.3 mm.
// 12-16 cage: cage walls are plain vertical walls with an open top, the roof prints flat top face down
// (every hole and the boss channel open upward): no supports by geometry, no slicer run. NOT verified:
// pin fit (3.0 pin in a 3.4 hole, gr_roof's numbers, unprinted); the motor's real screw heads (ASSUMED
// M3 socket/pan, top ~0.5 under the roof top); the 4.5 key slots crossing the track rings: pads sliding
// over them assumed smooth (slot 4.5 vs pad 12), not tried.
//
// CLASH CHECKS 2026-12-16, GEAR WITH THE CAGE (OpenSCAD 2021.01 CGAL, motor at BOTH ends of its +-3 slot
// travel, slide support): EMPTY: chk_env, chk_wheel_base (incl. cage walls + pins), chk_wheel_motor
// (+ pulley), chk_wheel_belt, chk_wheel_roof, chk_belt_base (belt vs base + roof), chk_pulley_base,
// chk_pulley_roof, chk_motor_base (body + plug vs walls, pocket floor), chk_motor_roof (motor 0.02 down:
// boss in its channel, shaft in its slot), chk_roof_base (roof 0.02 up: pins free in their 3.4 holes),
// chk_cage_stands (walls + roof vs both stands), chk_wheel_stands, chk_key_wheel + chk_key_drive (a 2.5
// key straight down through each wheel slot to each head, both slide ends: misses wheel, roof, belt,
// pulley). NOT EMPTY as they must be: chk_key_offangle (wheel 10 deg off: the keys hit it),
// chk_pads_touch (3 pads carry the wheel), chk_motor_hangs (motor 0.2 up meets the roof: it hangs
// from it), chk_roof_seat (roof 0.2 down meets the wall tops: it sits on them).
// The wedge checks (chk_wheel_wedge, chk_wedge_base, chk_wedge_motor) are direct-only now.
// 12-15 (the rejected wedge proposal, kept for the record):
// CLASH CHECKS (2026-12-15, OpenSCAD 2021.01 CGAL, both drives, gear at both ends of the wedge travel):
// EMPTY: chk_env (real wheel inside its swept envelope), chk_wheel_base, chk_wheel_motor (+ pulley),
// chk_wheel_belt, chk_wheel_wedge, chk_belt_base, chk_pulley_base, chk_motor_base, chk_wedge_base,
// chk_wedge_motor, chk_wheel_stands (+ swept clamp ring), chk_shaft_bore (direct), bb: chk_wheel_base,
// chk_ball_base. NOT EMPTY as they must be: chk_pads_touch (envelope 0.2 low hits the 3 pads),
// chk_balls_touch (bb). Direct + stops (same day): all of the direct checks EMPTY again, plus
// chk_stops_gap EMPTY (gap >= 0.25 at rest), chk_tilt_clear EMPTY at 0.95 x the touch angle,
// chk_tilt_touch NOT EMPTY at 1.05 x (so the 0.179 deg / 0.32 mm rim drop is measured to +-5 %),
// chk_pads_touch (0.3 low) NOT EMPTY. Caught and fixed on the way: the wedge wall's foot 2 mm into the motor at the
// closest belt setting (wedge thin end 2 -> 4.3).

include <printed-frame.scad>       // read-only: frame_base pieces, platter_wheel, clamp_ring, stands
part    = "v4_assembly";
drive   = "gear";                  // "gear" | "direct"
support = drive == "direct" ? "stops" : "slide";   // "slide" | "bb" | "stops" (direct only; its default)
v4_stops_gap = 0.3;                // stops: pads this far BELOW the wheel's track (wheel rides on the shaft)

// Platter centre front-back. = pen_y in printed-frame.scad (3.0), the MODEL's pen line, never measured
// on the machine. CHECK AGAINST THE REAL PEN BEFORE PRINTING: put the pen tip down, measure from the
// base's front edge (y -55) to the tip: center_y = that - 55. A few mm off is tolerated by the app
// (Calibrate -> Find center measures the center gap and the drawing is moved off it), so there is no
// adjustment slot any more.
center_y = 3.0;

// ---------- ASSUMED sizes of bought/owned parts: measure ----------
v4_heads = 0.6;     // ASSUMED, measure: platter motor's back screw heads, proud of its back face
v4_belt_w = 6;      // ASSUMED, measure: belt width (listing 6, sold as "220-2GT-9")
v4_belt_L = 220;    // Tim's closed loop (110 teeth)
v4_cord   = 4.5;    // ASSUMED, measure: motor cord thickness
v4_ball   = 6.0;    // ASSUMED, measure: steel ball 6.0, airsoft BB 5.95
v4_gt2_plo = 0.254; // copy of plotter-parts.scad's (use doesn't import variables)

// ---------- heights ----------
v4_top     = plate_top + raise;                // 68.0: platter face
v4_W       = v4_top - (w_h + disc_t);          // 49.0: wheel underside = pad tops
v4_floor_t = 1.2;                              // pocket floor (6 layers)
v4_floor   = -base_t + v4_floor_t;             // -4.8
// gear (12-16 cage): the motor HANGS from the roof, body 1.0 over the pocket floor = gear-reduction.scad's
// stack (mot_bot -3.8, mface 34.2). direct (rejected): stands on the pocket floor on its screw heads.
v4_mface   = drive == "gear" ? v4_floor + 1.0 + motor_len   // 34.2: motor face = roof underside
                             : v4_floor + v4_heads + motor_len;  // 33.8
v4_tip     = v4_mface + shaft_len;             // gear 57.7, direct 57.3

// ---------- gear numbers (same formula as gear-reduction.scad) ----------
function v4_pd(n) = n * 2 / PI;
v4_A   = v4_belt_L - PI * (v4_pd(60) + v4_pd(16)) / 2;
v4_C   = (v4_A + sqrt(v4_A * v4_A - 2 * pow(v4_pd(60) - v4_pd(16), 2))) / 4;   // 70.61
v4_ten = 2;                                    // DIRECT (rejected) wedge travel each way
v4_gten = 3;                                   // GEAR: motor slide in the roof slots each way along the
                                               // belt line = belt tension (gr_roof's ten = 3)
v4_gang = 150;                                 // gear motor direction (deg): back-left, off the pen line,
                                               // clear of pad A (180) and the Uno (right back)
v4_roof_t   = 6;                               // gear cage roof: same as today's cage / gr_roof (boss channel 3, heads sunk 3.5)
v4_roof_top = v4_mface + v4_roof_t;            // 40.2
v4_pul_z  = drive == "gear" ? v4_roof_top + 0.5   // 40.7: pulley's lower flange 0.5 over the roof
                            : v4_mface + 2 + 0.5;
v4_zb     = v4_pul_z + 1 + 3.5;                // 45.2: belt centre (belt 42.2..48.2, wheel underside 49)
v4_ring_bot = v4_zb - 3.5 - 1.6 - 0.4;         // 39.7: bottom of the 60T ring
v4_notch_top = v4_tip + 1.5;                   // 59.2: groove in the wheel's underside goes up to here
v4_groove = [58.5, 83.0];                      // groove radii (pulley flange r 8 + 0.5 at C -+ 2)

// ---------- wheel tracks, pads ----------
v4_trk_in  = [44, 58];                         // inner track ring (pad C, stop D)
v4_trk_out = [83.5, ring_out];                 // outer track ring, merges with the rim (pads A, B)
v4_pad_d   = 12;
v4_pads    = [[180, 90], [330, 90], [90, 51]]; // [angle, radius] from the centre: A, B, C
v4_stop    = [270, 51];  v4_stop_gap = 0.5;    // D: front, 0.5 low
v4_hub_d   = drive == "gear" ? 46 : hub_d;     // wheel hub (gear: carries the 60T ring's flange)

// ---------- gear spindle ----------
v4_sp_d   = 16;
v4_sp_fit = 0.5;                               // bore 16.5 nominal; printed hole ~0.2 small -> ~0.15 a side
v4_sp_top = v4_W + 11;                         // 60.0
v4_sp_ceil = v4_W + 13;                        // 62.0: bore ceiling (6 mm of wheel above it, no hole in the face)

// ---------- motor pocket (local frame: u = the way the wedge pushes the motor, v across) ----------
v4_mh   = motor_w / 2;                         // 21.15
v4_side = 0.3;                                 // clearance each side across
v4_wall = 2.5;
v4_wall_top = v4_mface - 2;                    // 31.8
v4_tan  = 0.24;                                // wedge slope (13.5 deg; PLA on metal self-locks below ~2 x 16 deg)
v4_wt_b = 2 * v4_ten + 0.3;                    // wedge thin end = full travel (2 x v4_ten) + 0.3: the sloped
                                               // wall then clears the motor at its closest position (a 2 mm
                                               // thin end let the wall's foot into the motor: chk_motor_base)
v4_wh   = 20;                                  // wedge body height
v4_ww   = 24;                                  // wedge width
v4_fin_t = 2.5;  v4_fin_w = 8;
v4_ang  = drive == "gear" ? v4_gang : 0;
v4_mmin = drive == "gear" ? v4_C - v4_gten : -v4_ten;
v4_mmax = drive == "gear" ? v4_C + v4_gten : v4_ten;
v4_mnom = drive == "gear" ? v4_C : 0;
// outer wall's inner face: gear 0.3 past the motor's furthest position; direct = the datum (motor
// width / 2 from the centre: the wedge presses the motor onto it with the wedge half way in)
v4_out  = drive == "gear" ? v4_mmax + v4_mh + 0.3 : v4_mh;
v4_uw0  = v4_mmax - v4_mh - v4_wt_b;           // wedge wall's inner face at the floor
function v4_uw(z) = v4_uw0 - (z - v4_floor) * v4_tan;
v4_uwo  = v4_uw(v4_wall_top) - v4_wall;        // wedge wall's outer face (vertical)
v4_vin  = v4_mh + v4_side;  v4_vout = v4_vin + v4_wall;
function v4_wzb(m) = v4_floor + (v4_wt_b - (m - v4_mh) + v4_uw0) / v4_tan;   // wedge bottom for motor at m
v4_fin_h = 44 - (v4_wzb(v4_mmin) + v4_wh);     // fin top never above z 44 (belt runs either side, wheel 49)
// hooks: a tab cut free from the wall (1.8 thick, 26 free length) with a 1.0 catch 0.3 over the face
v4_hk_w = 6;  v4_hk_t = 1.8;  v4_hk_c = 1.3;   // catch overlaps the face edge 1.0 (0.3 side clearance)
v4_hk_z0 = v4_wall_top - 26;
v4_hk_cz = v4_mface + 0.3;
v4_hk_top = v4_hk_cz + 0.4 + v4_hk_c + 0.3;
v4_plug_z = v4_mface - 23;                     // plug (z -21..-12 under the face) notch bottom
v4_motor_rot = drive == "gear" ? 180 : -90;    // nema17's plug is on its +y: gear -> -v (back), direct -> +u (Uno)

echo(str("V4: drive=", drive, " support=", support, " center_y=", center_y, " (pen_y ", pen_y, ")",
         " top=", v4_top, " W=", v4_W, " mface=", v4_mface, " tip=", v4_tip,
         " C=", v4_C, " roof_top=", v4_roof_top, " pul_z=", v4_pul_z, " zb=", v4_zb, " ring_bot=", v4_ring_bot,
         " notch_top=", v4_notch_top));
assert(drive != "gear" || (v4_mmin - 8.5 >= v4_groove[0] && v4_mmax + 8.5 <= v4_groove[1]), "pulley leaves the wheel's groove");
assert(v4_groove[0] >= v4_trk_in[1] + 0.5 && v4_groove[1] <= v4_trk_out[0] - 0.5, "groove eats a track");
assert(drive != "direct" || v4_wzb(v4_mmax) >= v4_floor - 0.001, "wedge would go through the floor");
assert(drive != "gear" || v4_zb + v4_belt_w / 2 <= v4_W - 0.5, "belt rubs the wheel's underside");

// local pocket frame -> world
module v4_local() translate([0, center_y, 0]) rotate(v4_ang) children();
function v4_polar(a, r) = [r * cos(a), center_y + r * sin(a)];

// ======================================================================= BASE
// frame_base without its motor cage: plate, stand laps, dovetail rails, Uno tray (same as gr_base)
module v4_plate() {
  translate([-lap_x, base_y0, -base_t]) cube([2 * lap_x, base_y1 - base_y0, base_t]);
  for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0, 0]) {
    translate([lap_x - 0.01, base_y0, -base_t]) cube([base_x - lap_x + 0.01, base_y1 - base_y0, lap_low]);
    along_y(base_y0, base_y1 - dt_stop) dt_profile();
  }
  tray();
}
// in the (u, z) plane, extruded across v (centred)
module v4_uz(w) rotate([90, 0, 0]) linear_extrude(w, center = true) children();

module v4_pocket_block() {
  translate([v4_uwo, -v4_vout, -base_t + 0.01]) cube([v4_out + v4_wall - v4_uwo, 2 * v4_vout, v4_wall_top + base_t - 0.01]);
}
module v4_cavity() {
  top = v4_hk_top + 5;
  v4_uz(2 * v4_vin) polygon([[v4_uw0, v4_floor], [v4_out, v4_floor], [v4_out, top], [v4_uw(top), top]]);
}
// canonical hook: wall inner face at x = 0, inward +x, wall material x < 0, centred on y = 0
module v4_hook_cut() {
  for (s = [-1, 1]) translate([-v4_wall - 1, s * (v4_hk_w / 2 + 0.5) - 0.5, v4_hk_z0]) cube([v4_wall + 1.5, 1, 40]);
  translate([-v4_wall - 1, -v4_hk_w / 2, v4_hk_z0]) cube([v4_wall + 1 - v4_hk_t, v4_hk_w, 40]);   // tab thinner
}
module v4_hook_add() {
  translate([-v4_hk_t, -v4_hk_w / 2, v4_wall_top - 0.01]) cube([v4_hk_t, v4_hk_w, v4_hk_top - v4_wall_top + 0.01]);
  translate([0, v4_hk_w / 2, 0]) rotate([90, 0, 0]) linear_extrude(v4_hk_w)
    polygon([[-0.01, v4_hk_cz], [v4_hk_c, v4_hk_cz], [v4_hk_c, v4_hk_cz + 0.4], [-0.01, v4_hk_cz + 0.4 + v4_hk_c + 0.01]]);
}
// hook places (local): [u, v, rotation that turns +x into the inward normal]
v4_hooks = drive == "gear" ? [[v4_mnom, v4_vin, -90], [v4_mnom - 15, -v4_vin, 90]]
                           : [[0, v4_vin, -90], [0, -v4_vin, 90]];
module v4_plug_notch() {
  if (drive == "gear")      // plug 16 wide + 1, at every wedge position
    translate([v4_mnom - 8.5 - v4_ten, -v4_vout - 1, v4_plug_z]) cube([17 + 2 * v4_ten, v4_wall + 1.02, 60]);
  else
    translate([v4_out - 0.01, -9.5, v4_plug_z]) cube([v4_wall + 1.02, 19, 60]);
}

// ---------- GEAR motor cage (12-16): walls printed with the base + separate flat roof ----------
// Tim 12-16: "our old motor cage design was great." = today's motor_cage (printed-frame.scad) and
// gr_sled + gr_roof (gear-reduction.scad): the motor hangs from a 6 mm roof by its own 4 M3 face screws
// through slots, heads sunk; slide the motor along the slots to tension the belt, tighten the screws.
// Walls: front (+v) and wheel side (-u) 5 thick with 3 mm pins on top, outer (+u) 4 thick, BACK (-v,
// the plug side) open from the base up to the roof (Tim 11-16 on sled 2: "truely open (even with the
// lid on), and pointed to the back"). Under the motor: a pocket with a 1.2 mm floor (no hole through).
// Roof = separate flat print (as gr_roof, 11-16: printed with the walls it is a ~50 mm bridge with
// holes in it, which the slicer fills with support).  Local frame: u along the belt line, v across.
v4_c_in  = motor_w / 2 + motor_fit;            // 21.55: body clearance across (v)
v4_c_hx  = v4_c_in + v4_gten;                  // 24.55: along u, nominal -> both slide ends + 0.4
v4_c_wall = 5;  v4_c_wo = 4;                   // pinned walls / outer wall (no pins)
v4_cu0 = v4_C - v4_c_hx - v4_c_wall;           // wheel-side wall's outer face
v4_cu1 = v4_C + v4_c_hx + v4_c_wo;             // outer wall's outer face
v4_cv0 = -v4_c_in;  v4_cv1 = v4_c_in + v4_c_wall;   // back open at v -21.55; front wall to +26.55
v4_pins = [[v4_C - 20, v4_c_in + v4_c_wall / 2], [v4_C + 20, v4_c_in + v4_c_wall / 2],
           [v4_C - v4_c_hx - v4_c_wall / 2, -12], [v4_C - v4_c_hx - v4_c_wall / 2, 12]];
module v4_cage_walls() {
  translate([v4_cu0, v4_c_in, -0.01]) cube([v4_cu1 - v4_cu0, v4_c_wall, v4_mface + 0.01]);              // front
  translate([v4_cu0, v4_cv0, -0.01]) cube([v4_c_wall, v4_cv1 - v4_cv0, v4_mface + 0.01]);               // wheel side
  translate([v4_cu1 - v4_c_wo, v4_cv0, -0.01]) cube([v4_c_wo, v4_cv1 - v4_cv0, v4_mface + 0.01]);       // outer
  for (p = v4_pins) translate([p[0], p[1], v4_mface - 0.01]) cylinder(d = 3, h = 3, $fn = 24);
}
module v4_cage_pocket()   // floored pocket under the motor body (body bottom 1.0 over the floor)
  translate([v4_C - v4_c_hx, -v4_c_in, v4_floor]) cube([2 * v4_c_hx, 2 * v4_c_in, -v4_floor + 0.01]);
module v4_roof_local() difference() {
  translate([v4_cu0, v4_cv0, v4_mface]) cube([v4_cu1 - v4_cu0, v4_cv1 - v4_cv0, v4_roof_t]);
  for (p = v4_pins) translate([p[0], p[1], v4_mface - 1]) cylinder(d = 3.4, h = 4 + 1, $fn = 24);
  translate([v4_C, 0, 0]) {
    hull() for (x = [-v4_gten, v4_gten]) translate([x, 0, v4_mface - 1]) cylinder(d = 8, h = v4_roof_t + 2, $fn = 32);    // shaft
    hull() for (x = [-v4_gten, v4_gten]) translate([x, 0, v4_mface - 1]) cylinder(d = 23.5, h = 3 + 1, $fn = 64);        // boss channel
    for (sx = [-1, 1], sy = [-1, 1]) translate([sx * 15.5, sy * 15.5, 0]) hull() for (x = [-v4_gten, v4_gten]) translate([x, 0, 0]) {
      translate([0, 0, v4_mface - 1]) cylinder(d = 3.4, h = v4_roof_t + 2, $fn = 24);                                     // screw slot
      translate([0, 0, v4_roof_top - 3.5]) cylinder(d = 6.5, h = 4, $fn = 24);                                            // head sunk
    }
  }
}
module v4_roof() if (drive == "gear") v4_local() v4_roof_local();
// printed top face down (the sunk heads are then pockets on the bed), motor centre at the origin
module print_v4_roof() translate([0, 0, v4_roof_top]) rotate([180, 0, 0]) translate([-v4_C, 0, 0]) v4_roof_local();

// supports
module v4_pillar(top) {
  cylinder(d1 = 18, d2 = v4_pad_d, h = top - 6, $fn = 48);
  translate([0, 0, top - 6 - 0.01]) cylinder(d = v4_pad_d, h = 6.01, $fn = 48);
}
v4_bb_open = 5.7;                                       // cup mouth: the ball snaps past 0.15 a side
v4_bb_c    = v4_W - v4_ball / 2;                        // ball centre
v4_bb_top  = v4_bb_c + sqrt(pow((v4_ball + 0.3) / 2, 2) - pow(v4_bb_open / 2, 2));   // pillar top for bb
v4_pad_top = support == "bb" ? v4_bb_top : support == "stops" ? v4_W - v4_stops_gap : v4_W;
module v4_pad_cut() {   // grease ring on a slide pad / stop, or the ball cup
  if (support == "bb") {
    translate([0, 0, v4_bb_c]) sphere(d = v4_ball + 0.3, $fn = 48);
    translate([0, 0, v4_bb_c - v4_ball / 2 - 0.8]) cylinder(d = 2.5, h = 1, $fn = 16);   // grease well
  } else
    translate([0, 0, v4_pad_top - 0.8]) difference() { cylinder(r = 4, h = 1, $fn = 48); translate([0, 0, -1]) cylinder(r = 3, h = 3, $fn = 48); }
}
module v4_supports() {
  for (p = v4_pads) translate(v4_polar(p[0], p[1])) v4_pillar(v4_pad_top);
  translate(v4_polar(v4_stop[0], v4_stop[1])) cylinder(d = v4_pad_d, h = v4_W - v4_stop_gap, $fn = 48);   // straight: 6 mm from the front edge
}
module v4_supports_cut() for (p = v4_pads) translate(v4_polar(p[0], p[1])) v4_pad_cut();

module v4_spindle() translate([0, center_y, 0]) {
  cylinder(d1 = 40, d2 = v4_sp_d, h = v4_ring_bot - 1, $fn = 96);
  translate([0, 0, v4_ring_bot - 1 - 0.01]) cylinder(d = v4_sp_d, h = v4_sp_top - v4_ring_bot + 1 - 1 + 0.01, $fn = 96);
  translate([0, 0, v4_sp_top - 1]) cylinder(d1 = v4_sp_d, d2 = v4_sp_d - 2, h = 1, $fn = 96);
}

// wire clips: pairs of L-hooks 9 mm apart, open to opposite sides. [x, y, direction of the cord]
v4_clips = drive == "gear" ? [[-32, 70, 0], [-8, 70, 0], [16, 70, 0]]
                           : [[31, 16, 90], [31, 36, 90], [31, 56, 90]];
module v4_lhook() {    // post at y +2.6.., arm over the cord with a 45 degree underside; along x, 4 long
  gy = v4_cord / 2 + 0.35;  H = v4_cord + 4.5;
  translate([-2, 0, 0]) rotate([90, 0, 90]) linear_extrude(4)
    polygon([[gy, -0.01], [gy + 1.6, -0.01], [gy + 1.6, H], [gy - 3.5, H], [gy - 3.5, H - 0.8], [gy, H - 4.3]]);
}
module v4_clip_pair(c) translate([c[0], c[1], 0]) rotate(c[2]) {
  translate([-4.5, 0, 0]) v4_lhook();
  translate([4.5, 0, 0]) mirror([0, 1, 0]) v4_lhook();
}

module v4_base() {
  difference() {
    union() {
      v4_plate();
      if (drive == "gear") { v4_local() v4_cage_walls(); v4_spindle(); }
      else v4_local() v4_pocket_block();                       // direct (rejected 12-16): wedge pocket
      v4_supports();
      for (c = v4_clips) v4_clip_pair(c);
    }
    if (drive == "gear") v4_local() v4_cage_pocket();
    else v4_local() {
      v4_cavity();
      for (h = v4_hooks) translate([h[0], h[1], 0]) rotate(h[2]) v4_hook_cut();
      v4_plug_notch();
    }
    v4_supports_cut();
  }
  if (drive == "direct") v4_local() for (h = v4_hooks) translate([h[0], h[1], 0]) rotate(h[2]) v4_hook_add();
}

// ======================================================================= WEDGE (REJECTED 12-16, kept unused)
// Tim 12-16: "I also don't know why you did the motor wedge design. our old motor cage design was great."
// Gear uses the cage + roof above; the wedge is drawn only for the rejected direct option.
module v4_wedge_local(m) {     // in the pocket frame, motor centre at u = m
  um = m - v4_mh;  zb = v4_wzb(m);  zt = zb + v4_wh;
  v4_uz(v4_ww) polygon([[um - v4_wt_b, zb], [um, zb], [um, zt], [um - v4_wt_b - v4_wh * v4_tan, zt]]);
  v4_uz(v4_fin_w) polygon([[um - v4_fin_t, zt - 1], [um, zt - 1], [um, zt + v4_fin_h], [um - v4_fin_t, zt + v4_fin_h]]);
}
module v4_wedge(m = v4_mnom) v4_local() v4_wedge_local(m);
// printed lying on its motor face (the fin's face is in the same plane)
module print_v4_wedge() { um = -v4_mh; translate([0, 0, um]) rotate([0, 90, 0]) translate([0, 0, -v4_wzb(0) - v4_wh / 2]) v4_wedge_local(0); }

// ======================================================================= WHEEL (z 0 = underside, world v4_W)
module v4_ring60() {
  zt = v4_zb - v4_W - 3.5;
  translate([0, 0, zt]) gt2_toothed(60, 7);
  translate([0, 0, zt + 7 - 0.01]) cylinder(d = 44, h = -zt - 7 + 0.02, $fn = 96);
  od = 60 * 2 / PI - 2 * v4_gt2_plo;
  translate([0, 0, zt - 1.6]) cylinder(d1 = od + 3.2, d2 = od, h = 1.6 + 0.01, $fn = 96);   // lower flange, 45 deg
  translate([0, 0, v4_ring_bot - v4_W]) cylinder(d = od + 3.2, h = zt - 1.6 - (v4_ring_bot - v4_W) + 0.01, $fn = 96);
}
// Key access (12-16): the roof's 4 screw heads lie under the wheel. 4 slots through the wheel line up
// with them at ONE wheel angle (wheel turned so the rim notch points at the motor, 150 deg = the
// model's 0 turn). Each slot covers its head at both ends of the +-3 motor slide (hull along the belt
// line). They miss the 6 ribs (nearest: rib at 150 deg, >= 3 deg clear); they DO cross the track
// rings (the head radii r 54-60 / 85-91 are set by the motor's place, not by the wheel's angle): a
// 4.5 slot over a 12 mm pad leaves the pad carried on both sides. Hidden under pad + paper.
v4_key_d = 4.5;                                 // M3 hex key 2.5 / small screwdriver; not the head (5.5)
module v4_key_slots() rotate(v4_gang) for (sx = [-1, 1], sy = [-1, 1])
  hull() for (m = [v4_mmin, v4_mmax]) translate([m + sx * 15.5, sy * 15.5, -1]) cylinder(d = v4_key_d, h = w_h + disc_t + 2, $fn = 24);
module v4_mark() rotate(v4_gang) translate([ring_out, 0, -1]) rotate(45) translate([-0.7, -0.7, 0]) cube([1.4, 1.4, bead_z + 1]);   // V groove ~1 deep up the rim, under the bead
module v4_ringband(r) difference() { cylinder(r = r[1], h = w_h, $fn = 240); translate([0, 0, -1]) cylinder(r = r[0], h = w_h + 2, $fn = 240); }
module v4_wheel() {
  fx = shaft_flat + bore_fit - (shaft_d + bore_fit) / 2;
  difference() {
    union() {
      platter_wheel();                                                  // V3 rim, skin, bead, key ribs: clamp ring fits
      cylinder(d = v4_hub_d, h = w_h + disc_t - 0.5, $fn = 96);         // fills V3's collar socket + tip hole (face stays whole)
      v4_ringband(v4_trk_in);
      v4_ringband([v4_trk_out[0], ring_in + 0.5]);
      if (drive == "gear") v4_ring60();
    }
    if (drive == "gear") {
      // groove for the pulley + shaft tip (full ring, the wheel turns over it)
      translate([0, 0, -1]) difference() {
        cylinder(r = v4_groove[1], h = v4_notch_top - v4_W + 1, $fn = 240);
        translate([0, 0, -1]) cylinder(r = v4_groove[0], h = v4_notch_top - v4_W + 3, $fn = 240);
      }
      // spindle bore, blind; lead-in at the mouth
      translate([0, 0, v4_ring_bot - v4_W - 1]) cylinder(d = v4_sp_d + v4_sp_fit, h = v4_sp_ceil - v4_ring_bot + 1, $fn = 96);
      translate([0, 0, v4_ring_bot - v4_W - 0.01]) cylinder(d1 = v4_sp_d + v4_sp_fit + 2, d2 = v4_sp_d + v4_sp_fit, h = 1, $fn = 96);
      v4_key_slots();   // 12-16: tighten the roof screws through the face
      v4_mark();        // rim notch: points at the motor when the slots line up
    } else {
      // D-bore, Tim's collar fit (shaft_d + bore_fit, flat at the same place), blind, 2.2 over the tip
      translate([0, 0, -1]) intersection() {
        cylinder(d = shaft_d + bore_fit, h = v4_tip + 2.2 - v4_W + 1, $fn = 48);
        translate([-shaft_d, -shaft_d, 0]) cube([shaft_d + fx, 2 * shaft_d, v4_tip + 2.2 - v4_W + 2]);
      }
      translate([0, 0, -0.01]) cylinder(d1 = shaft_d + bore_fit + 1.2, d2 = shaft_d + bore_fit, h = 0.6, $fn = 48);
    }
  }
}
module print_v4_wheel() translate([0, 0, w_h + disc_t]) rotate([180, 0, 0]) v4_wheel();   // platter face on the bed
module print_v4_base()  translate([0, 0, base_t]) v4_base();

// ======================================================================= BOUGHT PARTS (drawing only)
module v4_motor(m = v4_mnom) v4_local() translate([m, 0, v4_mface]) rotate(v4_motor_rot) nema17(shaft_len);
module v4_pulley(m = v4_mnom) v4_local() translate([m, 0, v4_pul_z]) gt2_16t();
// belt drawn from its land (0.15 inside the pitch line, just outside the toothed OD at pitch - 0.254) to
// its back (+1.1); its teeth are not drawn (they sit in the grooves)
module v4_belt(m = v4_mnom) v4_local() translate([0, 0, v4_zb - v4_belt_w / 2]) linear_extrude(v4_belt_w) difference() {
  offset(r = 1.1) hull() { circle(d = v4_pd(60), $fn = 96); translate([m, 0]) circle(d = v4_pd(16), $fn = 48); }
  offset(r = -0.15) hull() { circle(d = v4_pd(60), $fn = 96); translate([m, 0]) circle(d = v4_pd(16), $fn = 48); }
}
module v4_balls() if (support == "bb") for (p = v4_pads) translate([each v4_polar(p[0], p[1]), v4_bb_c]) sphere(d = v4_ball, $fn = 32);

// ======================================================================= VIEWS
c_v4 = "#e07a35";
module v4_platter_stack(lift = 0) translate([0, center_y, v4_W + lift]) {
  color(c_wheel) v4_wheel();
  if (show_disc) {
    pz = w_h + disc_t + pad_t;
    if (pad_t > 0) color("#555") translate([0, 0, w_h + disc_t]) cylinder(d = disc_d, h = pad_t, $fn = 160);
    color("white") translate([0, 0, pz + 0.05]) cylinder(d = disc_d - 4, h = paper_t, $fn = 160);
    color("#1f5f7a") translate([0, 0, pz + paper_t + 0.1]) clamp_ring();
  }
}
module v4_drive_parts(m = v4_mnom) {
  color(c_dark) v4_motor(m);
  if (drive == "direct") color("#e0a020") v4_wedge(m);
  if (drive == "gear") { color("#e0a020") v4_roof(); color(c_metal) v4_pulley(m); color("#202020") v4_belt(m); }
  color(c_metal) v4_balls();
}
module v4_assembly() {
  color(c_v4) v4_base();
  v4_platter_stack();
  v4_drive_parts();
  color(c_print) stand_right();
  color(c_print) stand_left();
  color(c_metal) for (z = [rod_lo, rod_hi]) translate([-rod_len / 2, rod_y, z]) rotate([0, 90, 0]) cylinder(d = 8, h = rod_len);
  color("#2a6db0") translate([ard_x, ard_y, uno_pad]) rotate(-90) { uno(); drivers(); }
}
// cut through the centre: gear along the belt line (keeps the front-left half), direct along x
module v4_section() {
  difference() {
    union() { color(c_v4) v4_base(); v4_platter_stack(); v4_drive_parts(); }
    color("#d8d0c0") v4_local() translate([-140, -140, -20]) cube([280, 140, 130]);   // small: preview fails if the camera is inside it
  }
}
module v4_exploded() {
  color(c_v4) v4_base();
  v4_platter_stack(60);
  if (drive == "direct") { color(c_dark) v4_motor(); color("#e0a020") v4_local() translate([-12, 0, 45]) v4_wedge_local(v4_mnom); }
  if (drive == "gear") {   // motor + pulley hang from the roof: lifted together, belt left on the wheel's ring
    translate([0, 0, 25]) { color(c_dark) v4_motor(); color("#e0a020") v4_roof(); color(c_metal) v4_pulley(); }
    color("#202020") v4_belt();
  }
}

// ======================================================================= CLASH CHECKS (each must render EMPTY)
// The wheel TURNS, so it is checked as its swept solid (v4_wheel_env: everything it occupies at any
// angle). chk_env_* prove the real wheel lies inside that envelope. The pads touch the track by design
// (face contact): checks lift the envelope 0.1 (it is 0.05 oversize), so a clash means a real
// overlap. chk_pads_touch is the positive control (envelope 0.2 LOWER must hit the pads).
// motor positions checked: gear = both ends of the belt-tension travel; direct = the datum (the motor
// is always pressed onto the +x wall; the wedge's +-2 only absorbs print error)
v4_mchk = drive == "gear" ? [v4_mmin, v4_mmax] : [0];
module v4_wheel_env() {
  od = 60 * 2 / PI - 2 * v4_gt2_plo;
  e = 0.05;   // the envelope is e bigger everywhere (holes e smaller), so the real wheel is strictly inside
  rotate_extrude($fn = 240) difference() {
    union() {
      translate([0, -e]) square([bead_out + e, w_h + disc_t + 2 * e]);
      if (drive == "gear") {   // the 60T ring's real profile: lower flange + chamfer, teeth (OD), upper flange
        zt = v4_zb - v4_W - 3.5;
        polygon([[0, v4_ring_bot - v4_W - e], [(od + 3.2) / 2 + e, v4_ring_bot - v4_W - e], [(od + 3.2) / 2 + e, zt - 1.6],
                 [od / 2 + e, zt + 0.01], [od / 2 + e, zt + 6.99 - e], [22 + e, zt + 6.99 - e], [22 + e, 0], [0, 0]]);
      }
    }
    if (drive == "gear") {
      translate([v4_groove[0] + e, -1]) square([v4_groove[1] - v4_groove[0] - 2 * e, v4_notch_top - v4_W + 1 - e]);
      translate([-1, v4_ring_bot - v4_W - 2]) square([1 + (v4_sp_d + v4_sp_fit) / 2 - 0.1, v4_sp_ceil - v4_ring_bot + 2 - e]);   // 96-gon bore: flats at 8.245
    } else
      translate([-1, -1]) square([1 + (shaft_d + bore_fit) / 2, v4_tip + 2.2 - v4_W + 1 - e]);   // D-bore as round (shaft: chk_shaft_bore)
  }
}
module v4_wheel_at(dz = 0.1) translate([0, center_y, v4_W + dz]) v4_wheel_env();
module chk_env()          difference() { v4_wheel(); v4_wheel_env();   // real wheel outside its envelope: EMPTY
                            if (drive == "direct") translate([0, 0, -1]) cylinder(r = 3.3, h = 13); }   // D-bore: chk_shaft_bore
module chk_shaft_bore()   if (drive == "direct") intersection() {   // flats lined up, as when the wheel is pushed on
                            translate([0, center_y, v4_W]) rotate(v4_motor_rot) intersection() { v4_wheel(); cylinder(d = 12, h = 20); }
                            v4_motor(); }
module chk_wheel_base()   intersection() { v4_wheel_at(); v4_base(); }
module chk_ball_base()    intersection() { v4_balls(); v4_base(); }                     // bb: ball free in its cup
module chk_balls_touch()  intersection() { v4_wheel_at(-0.2); v4_balls(); }             // bb: NOT empty (balls carry the wheel)
module chk_pads_touch()   intersection() { v4_wheel_at(support == "stops" ? -0.3 : -0.2); v4_base(); }   // NOT empty: the 3 pads (grease ring splits each)
// stops: the wheel hangs on the shaft; pads 0.3 low. Envelope (0.05 oversize) lowered 0.2 must still clear
// them, i.e. the real gap is >= 0.25 at rest.
module chk_stops_gap()    if (support == "stops") intersection() { v4_wheel_at(-0.2); v4_base(); }
// stops, tipped: the real wheel (the part over pad A only) turned about a horizontal line through the
// shaft at the motor's front bearing (face, z v4_mface), -x side down, against pad A alone.
// Touch angle by geometry: the track's lowest point over the pad is at x -96 (pad r 84..96).
v4_piv    = v4_mface;
v4_tip_a  = asin(v4_stops_gap / 96);           // 0.179 deg
module v4_tilted(a) translate([0, center_y, v4_piv]) rotate([0, -a, 0]) translate([0, 0, v4_W - v4_piv])
  intersection() { v4_wheel(); translate([-110, -15, -1]) cube([35, 30, 5]); }
module v4_padA() translate(v4_polar(v4_pads[0][0], v4_pads[0][1])) difference() { v4_pillar(v4_pad_top); v4_pad_cut(); }
module chk_tilt_clear()   if (support == "stops") intersection() { v4_tilted(0.95 * v4_tip_a); v4_padA(); }   // EMPTY
module chk_tilt_touch()   if (support == "stops") intersection() { v4_tilted(1.05 * v4_tip_a); v4_padA(); }   // NOT empty
echo(str("V4 stops: touch angle ", v4_tip_a, " deg; drop at r 90 (pen) ", 90 * sin(v4_tip_a),
         ", wheel rim r ", bead_out, " ", bead_out * sin(v4_tip_a), ", clamp ring r ", cr_out, " ", cr_out * sin(v4_tip_a)));
module chk_wheel_motor()  intersection() { v4_wheel_at(); union() for (m = v4_mchk) { v4_motor(m); if (drive == "gear") v4_pulley(m); } }
module chk_wheel_belt()   if (drive == "gear") intersection() { v4_wheel_at(); union() for (m = v4_mchk) v4_belt(m); }
module chk_wheel_wedge()  if (drive == "direct") intersection() { v4_wheel_at(); union() for (m = v4_mchk) v4_wedge(m); }
module chk_belt_base()    if (drive == "gear") intersection() { union() for (m = v4_mchk) v4_belt(m);
                                                                 union() { v4_base(); v4_roof(); } }
// gear: the motor hangs from the roof (face ON the roof underside), body 1.0 over the floor
module chk_motor_base()   intersection() { v4_base(); union() for (m = v4_mchk) translate([0, 0, drive == "gear" ? 0 : 0.02]) v4_motor(m); }
module chk_wedge_base()   if (drive == "direct") intersection() { v4_base(); union() for (m = v4_mchk) v4_local() translate([0.02, 0, 0.02]) v4_wedge_local(m); }
module chk_wedge_motor()  if (drive == "direct") for (m = v4_mchk) intersection() { v4_local() translate([-0.02, 0, 0]) v4_wedge_local(m); v4_motor(m); }
// ---- gear cage + roof (12-16) ----
module chk_wheel_roof()   if (drive == "gear") intersection() { v4_wheel_at(); v4_roof(); }                       // EMPTY
module chk_motor_roof()   if (drive == "gear") intersection() { v4_roof(); union() for (m = v4_mchk) translate([0, 0, -0.02]) v4_motor(m); }   // EMPTY (boss in channel, shaft in slot)
module chk_motor_hangs()  if (drive == "gear") for (m = v4_mchk) intersection() { v4_roof(); translate([0, 0, 0.2]) v4_motor(m); }   // NOT empty: face meets the roof
module chk_roof_base()    if (drive == "gear") intersection() { translate([0, 0, 0.02]) v4_roof(); v4_base(); }   // EMPTY: pins free in 3.4 holes (0.02 up: the faces touch by design)
module chk_roof_seat()    if (drive == "gear") intersection() { translate([0, 0, -0.2]) v4_roof(); v4_base(); }   // NOT empty: roof sits on the wall tops
module chk_pulley_roof()  if (drive == "gear") intersection() { v4_roof(); union() for (m = v4_mchk) v4_pulley(m); }   // EMPTY (0.5 over the roof)
// key access: a 2.5 hex key (cylinder) straight down from above the face to each head's top (roof_top
// - 0.5, head sunk in its 6.5 pocket), at both ends of the motor slide; wheel at the slots' angle (0)
module v4_keys() for (m = v4_mchk, sx = [-1, 1], sy = [-1, 1]) v4_local() translate([m + sx * 15.5, sy * 15.5, v4_roof_top - 0.5]) cylinder(d = 2.5, h = 40, $fn = 16);
module chk_key_wheel()    if (drive == "gear") intersection() { v4_keys(); translate([0, center_y, v4_W]) v4_wheel(); }   // EMPTY
module chk_key_drive()    if (drive == "gear") intersection() { v4_keys(); union() { v4_roof(); for (m = v4_mchk) { v4_belt(m); v4_pulley(m); } } }   // EMPTY
module chk_key_offangle() if (drive == "gear") intersection() { v4_keys(); translate([0, center_y, v4_W]) rotate(10) v4_wheel(); }   // NOT empty: only one wheel angle works
module chk_cage_stands()  if (drive == "gear") intersection() { union() { v4_local() v4_cage_walls(); v4_roof(); } union() { stand_right(); stand_left(); } }   // EMPTY
module chk_wheel_stands() intersection() { union() { v4_wheel_at(0); translate([0, center_y, v4_W + w_h + disc_t + pad_t + paper_t + 0.1])
                                             rotate_extrude($fn = 240) polygon([[0, -10.5], [cr_out + 0.01, -10.5], [cr_out + 0.01, cr_t], [0, cr_t]]); }   // clamp ring swept, hooks (to -10) incl.
                                           union() { stand_right(); stand_left(); } }
module chk_pulley_base()  if (drive == "gear") intersection() { v4_base(); union() for (m = v4_mchk) v4_pulley(m); }

// ======================================================================= PARTS
if (part == "v4_assembly")   v4_assembly();
if (part == "v4_section")    v4_section();
if (part == "v4_exploded")   v4_exploded();
if (part == "v4_base")       v4_base();
if (part == "v4_wheel")      v4_wheel();
if (part == "v4_wedge")      v4_wedge();
if (part == "print_v4_base")  print_v4_base();
if (part == "print_v4_wheel") print_v4_wheel();
if (part == "print_v4_wedge") print_v4_wedge();
if (part == "v4_wheel_env")     v4_wheel_env();
if (part == "chk_env")          chk_env();
if (part == "chk_shaft_bore")   chk_shaft_bore();
if (part == "chk_wheel_base")   chk_wheel_base();
if (part == "chk_ball_base")    chk_ball_base();
if (part == "chk_balls_touch")  chk_balls_touch();
if (part == "chk_pads_touch")   chk_pads_touch();
if (part == "chk_wheel_motor")  chk_wheel_motor();
if (part == "chk_wheel_belt")   chk_wheel_belt();
if (part == "chk_wheel_wedge")  chk_wheel_wedge();
if (part == "chk_belt_base")    chk_belt_base();
if (part == "chk_motor_base")   chk_motor_base();
if (part == "chk_wedge_base")   chk_wedge_base();
if (part == "chk_wedge_motor")  chk_wedge_motor();
if (part == "chk_wheel_stands") chk_wheel_stands();
if (part == "chk_pulley_base")  chk_pulley_base();
if (part == "chk_stops_gap")    chk_stops_gap();
if (part == "chk_tilt_clear")   chk_tilt_clear();
if (part == "chk_tilt_touch")   chk_tilt_touch();
if (part == "v4_roof")          v4_roof();
if (part == "print_v4_roof")    print_v4_roof();
if (part == "chk_wheel_roof")   chk_wheel_roof();
if (part == "chk_motor_roof")   chk_motor_roof();
if (part == "chk_motor_hangs")  chk_motor_hangs();
if (part == "chk_roof_base")    chk_roof_base();
if (part == "chk_roof_seat")    chk_roof_seat();
if (part == "chk_pulley_roof")  chk_pulley_roof();
if (part == "chk_cage_stands")  chk_cage_stands();
if (part == "chk_key_wheel")    chk_key_wheel();
if (part == "chk_key_drive")    chk_key_drive();
if (part == "chk_key_offangle") chk_key_offangle();
