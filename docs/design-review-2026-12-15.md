# Design review, 2026-12-15 (V3 as designed + the V2/gear build as it stands)

Tim: "Can we do a full analysis of our project and see what parts of the design can be improved? ...
Think about easy of assembly, errors, quality, price, etc. Don't make permanent changes yet, but just
note everything and make a specific improvement. you can design improvements but make sure our old
design is kept until I approve something." His five dislikes: carriage belt hard to tighten / zip-tie;
stand-to-base joint flimsy; platter not self-centred and needs extra parts; platter not level, wiggles
on the double-gear drive; the little rod needs a machine to cut. "I think we should make a double gear
version and a single gear version, both having the platter motor holder and whatnot printed with the
base plate."

**Nothing existing was changed.** New designs live in new files only:
`cad/v4-platter.scad` (two platter bases), `cad/v4-frame.scad` (stand lock, belt bridge),
STLs in `build/v4/stl/`, pictures in `build/v4/img/`. Nothing is printed; all fits are reasoned.
Sources: the history catalogue (every past mistake, Oct–Dec), the CAD, and price lookups (12-15;
Amazon prices could not be read, so prices come from Rockler, Walmart, Zoro, Pyramyd, Adafruit).

## Top recommendations (in order)
1. **Platter on 3 support pads printed into the base** (V4 platter). Fixes wiggle, centring, the
   sled screws and the rod cutting in one print. Gear version recommended.
2. **Stand gib lock** (V4 frame). A tapered strip pushed in from the front takes up all the play.
   Today's base and rails unchanged; only the stands are reprinted.
3. **Belt bridge** clipped over the existing carriage pegs: belt ends press into toothed slots, a
   wedge tensions it. No zip ties, no re-tying; fits Tim's plate and the V3 plate.
4. **A power switch on the 12 V lead** (~$3–8) and **locking motor cables** (JST-XH, ~$5 each):
   5–6 drivers died from touching things while powered and from loose/half-seated Dupont plugs.
5. **One caliper session before any reprint** (list at the end): most past failures came from
   sizes taken from listings instead of measured.

## 1. Base and stands
| | Today | V4 |
|---|---|---|
| Joint | 135 mm sliding half-dovetail, 0.25 mm play per face, only the outer flank hooks | same rail + a tapered gib (120 mm, 1:100 taper) pushed into a pocket in each stand |
| Pros | no bolts, nothing under the base, prints without supports, comes apart | all of today's, plus zero play and a downward pull on the outer hook (~23 N down, ~32 N in per stand from a 30 N thumb push, reasoned) |
| Cons | rattles, stand rocks, "comes apart easily" (Tim 11-16) | 2 extra small prints; the gib's tab sticks out ~15 mm in front of each stand (flush–30 mm depending on print error) |
- Why not a full dovetail: the stand prints on its outer face, so the inner flank would be a 135 mm
  ceiling printed in mid-air on a sliding fit (that's what went wrong on 11-12). The gib gives the
  grip of a full dovetail without that overhang.
- Fit coupon `v4_coupon` (~15 min): a piece of rail, groove and gib.
- Not done (ideas): a ribbed base underside is impossible (it prints flat on the bed), but the base
  could be 1–2 mm thicker under the stands (lap is only 3 mm) if the joint still flexes.

## 2. Platter (support, centring, drive)
**Root cause of the wiggle:** the wheel stands on a tiny base. Gear: one idler + a printed stand-in,
17 mm apart, on a 3 mm rod (~1 mm free rocking at r 90, reasoned). Direct: the motor shaft through
a printed taper (~0.1–0.3 mm). A pen pressing at r 90 has a 5–10× lever over that base.

**V4 fix (both drives):** the wheel rests on **3 pads printed into the base**: A under the pen line
(r 90, so the pen always presses straight over a pad), B front-right r 90, C back r 51, plus a 4th
backup stop 0.5 mm low. Three points can't rock. The wheel gets flat track rings underneath.
The **base centres the platter** (gear: a 16 mm printed spindle in a blind bore; direct: the motor
in a wedged pocket), so there's nothing to line up and **no rod to cut**. The **motor holder is part
of the base**: floored pocket (motor can't drop out), 2 snap hooks, cord notch, one printed wedge
(gear: belt tension; direct: pushes the motor onto its datum wall). No sled, no M3 screws or nuts.
Platter face stays at today's 68.0 mm, so stands, rods and carriage don't change. Wire clips for
the platter motor cord (Tim's standing ask).

| | Gear (double, 16T→60T, 3.75:1) | Direct (single) |
|---|---|---|
| Prints | base, wheel, wedge | base, wheel, wedge |
| Owned parts | 16T pulley, 220 mm loop | none |
| Angle step | 3.75× finer (0.06°/step at 1/8) | 0.225°/step (0.35 mm at r 90) |
| Torque margin | ~3× dry, 6–8× greased (reasoned) | ~1× on sliding pads; **4–5× with stops** (default) |
| Backlash | belt only, small | none (D-flat bore, "perfect", Tim 11-14) |
| Set-up | wedge belt tension once | nothing |
| Pick | **recommended** | simplest |
- Supports considered: sliding pads ($0, grease), a 6 mm ball in a cup on each pad (3 balls; steel
  ~$4–9 per 100, airsoft BBs ~$5 per 1000), a full caged ball race (no room: the base reaches only
  58 mm in front of the centre and the belt runs under the wheel), a lazy-Susan bearing (6" ≈ 152 mm
  square needs 76 mm in front of the centre and covers the Uno tray; 4" runs its balls at r ~38,
  worse than the pads; $10–11 at Rockler).
- Concern: PLA sliding on PLA can stick-slip at slow drawing speeds (reasoned: ~0.3 mm jerk at the
  pen for direct + slide, ~0.05 mm for gear + slide). Balls cut it but still slide in their cups.
- Direct drive's default is now `support = "stops"` (commit 1335565): the motor's own bearings carry
  the wheel through the D-bore; the 3 pads sit 0.3 mm below the track and only catch a tip. Tipped
  onto pad A the platter drops 0.28 mm at the pen (r 90), 0.33 mm at the rim (checked to ±5%).
  Height set with 3 sheets of paper on each pad, then pulled out. NOT checked: motor end play
  (use 4 sheets if the pads rub), D-bore grip, motor bearing stiffness.
- `center_y` (where the platter centre sits front-to-back) = the model's 3.0 mm and must be checked
  against the real pen once before printing. A few mm off is tolerated by Calibrate's Find center +
  the centre-gap dodge, which is why the adjustment slot can go.

## 3. X axis (rods, belt, idler)
- Rods 8 mm in 8.2 holes + SC8UU blocks: good, keep.
- Idler fork: bent once (11-14) because the idler width was never measured; stands 2 thickened it.
  Measure the idler (8.5 assumed) and re-cut the spacers.
- **Belt attachment (V4 belt bridge):** one printed bridge clips over the two existing carriage
  pegs; each belt end presses into a toothed slot (8 teeth left, 5 on a sliding block right) and is
  cut flush. A wedge pushed from behind pulls the block 1 mm per 3 mm of push, 2.47 mm range (more
  than a tooth), ~14 N thumb push at 15 N belt tension (reasoned). Clears the idler fork at the far
  left end and the motor pulley at the far right: travel unchanged. 3 small prints.
  Con: slot grip depends on the real belt thickness (1.38 assumed): print the bridge first (~20 min).
- The motor flange stops the carriage at 78 mm on the motor side; the app only draws on the idler
  side (reach ~93 mm, drawing ends at r 92). Fine, keep.

## 4. Carriage and pen
- Carriage plate held to the bearing blocks with double-sided tape (V2): weakest joint left on
  the X axis. V3's snap plate fixes it but is **blocked**: its pen-head cap and frame were drawn for
  a 14 mm slider and 10 mm stage; Tim measured 10.3 / 17.3 / 2.55 (11-16). Update `sl_h`, `st_d`,
  `sl_d`, `st_cap` in carriage-2.scad and redesign the frame strap before printing plates 9/10.
- Spring pen head + collets (V3): keep the idea, needs real pen diameters.

## 5. Electronics and wiring
| Problem (history) | Fix | Cost |
|---|---|---|
| ~6 drivers killed: probe slips, inserting/removing while powered, one pin row off | inline 12 V rocker switch rated 5 A (16 AWG); rule "switch off + USB out" becomes one flick + one plug | ~$3–8 |
| Half-seated / loose Dupont plugs made "dead" motors 4 times | locking JST-XH 4→6 pin stepper cables | ~$5 each |
| Coil pairs crossed on all 3 motors | locking cables are pinned right once; label the plugs | in the above |
| Drivers rotated 180° once | V3 board cover holds the drivers down; add an "EN" arrow on the cover | $0 |
| No fuse on 12 V | 5×20 mm inline fuse holder, 3–4 A fuse | ~$1–4 |
- Spare drivers: the shield has an unused A slot that can copy Y if a slot dies; a CNC Shield V3 is
  ~$8–12, a TMC2209 5-pack ~$27–30.

## 6. Software and calibration (already strong)
Keep: polar core (0.055 mm worst case), preview drawn from the G-code, safeguards (`$101` 56-turn
incident can't repeat), Calibrate that never draws, centre-gap dodge, Set center that keeps
calibration. Open from the 12-01 audit (check on the real machine): GRBL may not refresh its
position after a `$100`/`$101` change (Disconnect + Connect after Calibrate); drawings 180–200 wide
go past the clamp ring (the app has no travel limit); Pen up = Pen down is accepted; a recoverable
serial error is treated as unplugged. With the gear drive `$101` ×3.75: redo the Turn test.

## 7. Printing and assembly process
- Every V4 part prints without supports by geometry (≤ 45° or ≤ 1.3 mm overhangs) but **no slicer
  check was possible** today (Bambu CLI refused the presets): slice once before printing.
- Fit coupons first (stand lock ~15 min, belt bridge ~20 min): the fit test skipped on 11-12 is
  why several fits were tuned blind.
- Holes print 0.1–0.2 small: every V4 hole already has the margins that worked (8.2 rods, 3.3/3.4).

## 8. Lessons from past mistakes (kept in the V4 designs)
- Don't design on listing sizes: `carriage_d` (pen an inch off), `idler_w` (fork bent), `sl_h`
  (cap wrong), shaft length, band thickness. Each V4 guess is a named `ASSUMED` variable.
- A printability fix can weaken a joint (stand groove relief → stands come apart) and an added
  feature can break a fit (screw channel → collar rocked). V4 keeps the proven fits untouched.
- Most "broken motor" reports were plugs or drivers, not motors: debug by swapping one thing at a
  time in a proven slot, with 12 V and USB both unplugged.

## 9. Before any reprint: one caliper session
center_y (pen tip from the base's front edge), belt thickness and width, idler width and flange,
platter motor shaft length and back screw heads, motor cord thickness, real stage/slider sizes
(already measured 11-16, not yet in carriage-2.scad), each pen's diameter.

## 10. Decisions for Tim
1. Platter: gear or direct (Claude: gear), and slide pads ($0) or 3 balls (~$5).
2. Stand gib lock: reprint both stands?
3. Belt bridge: print it (3 small parts, no carriage change)?
4. Buy a power switch + fuse + locking cables (~$15–30 total)?
