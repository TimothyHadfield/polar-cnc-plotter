# Polar CNC Plotter: progress (handoff for Claude)

## START HERE
_Last updated 2027-01-01 (plate22 = the print file to send; plate17 printed: see the print status section). Full copy before this trim: `docs/archive/progress-2027-01-01.md`. For Claude only; Tim doesn't read
this. Catch-up authorizes nothing: only "Authorized next steps" below is approved work._
1. Read `CLAUDE.md` (project, file map incl. V3 + new modules, tests), then this file.
2. `docs/upgrades-plan.md` = V3 world frame + interfaces I1–I7 (read before touching any cad/ file).
3. Last entries of `chat.md`. Full history before 11-15 (CALIBRATE 1–4, SAFEGUARDS, DEFAULTS,
   BASE 2, PRINT ISSUES, collar/ring/stands 2, ATTACHMENTS, ENGINEERING REVIEW, the 11-14 Monday
   list as it was): `docs/archive/progress-2026-11-15.md` (search those words). Older:
   `docs/archive/progress-2026-10-27.md` and the other files in `docs/archive/`. Parts + `$`
   formulas: `docs/components.md`.

## 2026-12-31 (evening) · Print status, parts explainer, what is known to be wrong (READ before any hardware work)
- **Tim:** "I printed the base plate, still haven't printed the carraige things or the new stands yet." So plate17 is printed (the hex is on the
  same plate; assumed printed too), plate20 is not.
- **Plate17 in Tim's hands (later that evening):** "I think everything is good (not tested yet)", but the wire holders "are so skinny they break right
  off easily", and "I'm not sure you have a great idea of where on the motor the wire connector is because the motor doesn't fit in the holder
  place without breaking off some of the wire holders anyways. These are just things to think about and know because we should stop messing it up."
  = information, NOT a go to redesign. Causes, from the CAD (`v4_lhook` in v4-platter.scad, `gb_clips` in v4-gear-base-2.scad):
  - Holders: posts 1.6 thick x 4 long x 9 tall, printed standing up, so a side push splits the layers (reasoned). No strength check was made.
  - Way in: lowered behind the roof, the motor body's back is at y 70.0 and the holders start at y 71.6: **1.6 mm** of room, and only for a perfectly
    straight, level motor. `chk_path_center` called that clear; it has no tilt, no hand, no cord.
  - Connector: the `nema17()` plug (16 wide, 6 out, 12-21 mm below the front face) was **never measured**; every "plug fits" check used our own guess.
    His photos `docs/photos/full-machine.jpg` and `materials-ordered.jpg` show it on one side, near the back cap in the first (so probably lower than drawn),
    with the cord leaving straight out. In CAD a plug 10 mm lower (test, 31-22 below the face) hits the holders on the way in; as drawn it passes only 4 mm over them.
    **Datasheet drawing FOUND 2027-01-01** (Tim: "don't you have every detail about the motor from the amazon details?"), reseller's copy for 17HE15-1504S:
    https://www.oyostepper.com/images/upload/File/17HE15-1504S.pdf . Printed on it: body 42.3 max square, 38 long, shaft 23.5 ±0.5, boss 22 x 2, connector
    (PH-6AWJ) 16 wide, sticks out 6.5, starts 10 from the BACK face = **28 mm below the front face**. Scaled off the drawing, not printed: far edge ~35 below
    the front, centred sideways. So our CAD's 12-21 is about 16 mm too high. CAD NOT changed yet; the clash checks were not rerun with these numbers.
  - **Still needed before any part that touches a motor:** only how far it sticks out with the cord plugged in (plug PHR-6 + bend; not on the drawing), and a
    quick look that his motor matches it. Then the next base: nothing standing in the motor's way in, no thin upright hooks.
- **Shield plugs in our CAD** (`drv`, order Z, X, Y), world x/y: X (82.9, 42.2), Y (82.9, 17.7), Z (57.2, 42.2). Order not re-checked on his board: go by its letters.
- **Mismatch, unsettled:** notes say stands 3 were printed 11-16, and his bar needs their top pockets; there is no newer approved stand
  design. The page says "To print" (his word) plus "two square pockets on top = you already have these".
- **CURRENT PRINT FILE, 2027-01-01: `build/print/plate22_stands_and_carriage.3mf`**, download:
  https://github.com/TimothyHadfield/polar-cnc-plotter/raw/main/build/print/plate22_stands_and_carriage.3mf . Tim wants to send it from home to UVU's printer
  (Bambu cloud): "fit as much as you can on a single print plate ... I haven't printed yet". = plate20's 13 parts + both stands 3 (from plate3).
  *Measured* with Bambu CLI: X1C, 0.20 Standard, PLA Basic, textured plate, settings saved inside, no supports, 7 h 10, 285 g; nothing in the front
  18 mm, about 7 mm between parts; first layer drawn from the G-code and looked at. **Not known: sent? finished? did he already have stands 3?**
  - Replaces plate21 (deleted, in git at 6277f95). Tim: "way to compact", parts on top of the test lines. True: the X1C draws lines over the front 12 mm
    (x 18-240) and the carriage frame sat on them; Bambu Studio gave no warning. Cover removed (his call); the 3 fit tests also had to go (Claude's
    call: with them nothing looser than 5-6 mm fitted). Still unprinted: board cover, switch mount (no switch owned), plate18 wheel (belt drive only), fit tests.
  - **The gate still FAILS for the carriage** (see below); he asked for the plate knowing that. Do not force the jaws on.
- **His rule (2027-01-01):** 3D print files are given as browser download links (GitHub `raw`), never local file links.
- **His feedback, relayed by the root manager chat:** the two-piece bar bends up because it is slightly longer than the gap between the stands; the left
  half's wire channel does nothing; channel lips trap supports; the rubber pad has "hardly any cushion and the pen spring idea is better anyways".
- **Gate check of plates 20 and 17:** `manager-data/ideas-2026-12-31/plotter-gate-check.md` at the root. Plate20: print the small tests first
  (`build/stl/carriage2_fit_sc8uu.stl`; `build/stl/carriage2_fit_stage_plate.stl` + `build/v4/stl/carriage_fit_frame.stl`).
  Measure: stand outside width (expect 340.0, belt tight, bar off), SC8UU height 34.0, slider top 16.1 from the motor end (max 16.3),
  pen line 55-61 from the base's front edge, spare motor shaft 23.5, belts 1.38 thick / 6.0 wide.
- **Then ONE redesign. NOT authorized by Tim yet** (the manager's message is not his go). Load `hardware-design` before any part.
- **Parts explainer (private artifact):** https://claude.ai/artifact/T4kiN3Dxv9LWLfZ3Arv6PR (slug d313c691-6270-449f-aaa6-d69806049040): 50 parts,
  13 build steps, 8 working mechanisms, single gear / belt drive. Source `docs/design-explainer/` (`parts.js` = all text and print status: update
  `st` as he prints; `index.html`; `model.json` made by `tools/make-explainer-model.py`, needs OpenSCAD + trimesh, `--check` = clashes).
  *Measured* in CAD: whole carriage clear of base 2, platter, stands, bar and cover at 6 positions; board cover touches base 2 only by 24 mm³ (its spring
  grip, reasoned). Page checked headless: iPhone 15 WebKit, 1280 and 1440 wide Chrome, dark. Wire routes and the pen are drawn by eye, not measured.
  Tim: the wiring "is not in the correct place". Found: X wire started 17 mm off its plug and ended at Y's, Y ended at Z's, pen at none, 12 V beside its terminal.
  Ends fixed to the CAD's plugs; routes still a sketch and marked so on the page. His real wiring is unknown: a photo would settle it.

## Audit 2026-12-01 (software only; nothing run on the machine)
- `tests/audit.test.mjs` (SVG-to-pen, Resume, serial, fake-port panel tests). Polar core was sound (0.055 mm
  worst in 6,000 random strokes); the SVG reader was not (a tiny shape on a big page was off 12 mm, now < 0.15).
- `flattenItems` (pathflat.js): tolerance from the drawing's own size. svg.js expands `<use>` and skips invisible
  shapes (fill + stroke none). `clipInner` decides by midpoints. `cleanSettings` (safe.js) on load.
- grbl.js: `close()`, `settle()`; a refused pen lift / travel / header line = `jobStop` (stop, then Resume); only
  a refused G1 may be skipped. Stop keeps the pen zero. Resume records carry `spu` and follow a new `$100`-`$102`.
- **Suspicions left alone (check by hand):** (a) GRBL 1.1 may not refresh its own parser position after a
  `$100`/`$101` change, so the next one-axis move could turn the other axis: after Calibrate, Disconnect + Connect
  + Set center before plotting. (b) Drawing width 180-200 goes past r 92 (clamp ring); app has no travel limit.
  (c) Pen up = Pen down is accepted and would drag. (d) A recoverable serial error is treated as unplugged.

## 2026-12-31 · A plot cut short: what the app knows and does (software only, NOT run on the machine)
From the code review (`manager-data/code-review-2026-12-31/plotter-app.md` at the root). `tests/loss.test.mjs` = the real panel with a
pretend plotter that keeps its real position across connections; 13 of its 14 tests failed on the old code (the 14th is a guard).
- **After any restart** (power, cable, page closed, Disconnect + Connect) the record is `lost`. The pen's zero goes back BEFORE anything moves
  (`restorePen`; `penZero` = the lowest height the pen may have: too high draws nothing, too low drags). First Resume press: pen up, Home,
  then over the last drawn spot ≥ 10 mm out (`checkPoint`), says "Check the angle before Resume." and stops. The ↺ ↻ arrows pressed then move
  the platter's zero (`checked.deg`). Second press goes on. Without a switch: Set center first. An X/Y jog while `lost` lifts a low pen first.
- When the last report said pen up but the lines already sent take it down: "Check the angle and pen height before Resume."
  (Claude's wording, from the manager's sentence.) Calibrate, Pen height puts it right (`follow` takes the new zero over).
- While no plot runs the record follows every move (`follow`): Stop, jog, Disconnect, Connect used to turn the rest or draw in the air.
- Record saved with every report (~4 a second). In a background tab the plotter's answers ask for reports, not only the timer.
- Page closed: `pagehide` sends `!` (pen stays down where it is). A crash can't; the moves GRBL holds run on, so the angle check matters most.
- Pause then a quick Resume: `Grbl.letGo` waits for `Hold:0`, then one `~`. Console during a plot: "Busy: plotting.", nothing sent.
- `FakeGrbl` has `holdMs` (slowing down; `?demo` 150). **Can't be seen by the app:** 12 V lost while USB stays on (GRBL keeps counting):
  Stop, then treat the position as lost: lift the pen by hand, Set center, plot again.
- **Seen in a browser 12-31 (later)**, headless Chrome, `?demo`, 393 x 659 and 1440 x 900: page left mid-plot -> "Unfinished plot at 10%. Set
  center, then Resume." -> "Put the pen over the center…" -> both "Check the angle…" questions (the short one at 393 only) with the pen over the last line -> goes on from
  the right line; Pause + quick Resume; Stop; the "?" help. All in view, no overflow, no page errors; sim.html v1 + v2 load. Nothing needed
  fixing. At 393 px the open "?" help pushes the message below the fold (scrolls; phones can't plot anyway, left alone).

## 2026-12-31 (later) · The computer stays awake while plotting (`js/awake.js`; software only, NOT run on the machine)
- Screen Wake Lock from Plot / Resume to the end of the plot, Pause and pen changes included; let go at done, Stop, disconnect, error (hangs on
  `refresh()`). Asked for again when the page is back on screen. Unsupported, refused or taken away: the plot goes on and the message place says
  "This browser can't keep the computer awake." (Claude's wording), never over another message, not in the simulator.
- `tests/awake.test.mjs`: 8 tests, all failed on the old code. *Measured*: headless Chrome really granted it, kept it through Pause, let go on Stop.
- **Can't prevent:** a closed lid, Sleep picked by hand or the power button, sleep while the tab is hidden or the window minimized (the browser
  lets go then), and on battery Windows or the browser may refuse or end it. Lid open, plugged in, plotter tab in front.
- **Not measured:** that Windows really stays awake for a whole plot. Test: screen-off and sleep at 1 minute, a `?demo` plot of ~5 minutes.

## 2026-12-30 · Text tool: letters a font lacks (software only)
- `js/text.js`: a letter the font lacks is drawn as its plain letter (ë as e, ß as ss, æ as ae); anything else is skipped
  and named under the text box ("Can’t be drawn: …", `#textErr` in index.html and sim.html). `missing(text, font)` lists
  them. Tests in `tests/text-patterns.test.mjs` (slow: over a minute when the laptop is busy).

## 2026-12-29 · Tim printing 2 plates now
- Tim has plate8 printed (tray "bar" + chain; count not confirmed), NOT plate15. "I'm able to print 2 full plates right now so give
  me the print plates. I know we redesigned the base and stands again so maybe that should be in one of them".
- **Given:** (1) `build/print/plate20_carriage_complete.3mf` = plate15 with plate16's locking frame + pen head swapped in, no fit
  coupons; X1C slice by Bambu CLI: 2 h 54, 80 g, no supports, no warnings. (2) `plate17_gear_base_2.3mf` (4 h 10, 183 g, supports ON).
- **Base 2 works as a single gear first:** middle motor plugged in, no belt, no second motor, his CURRENT wheel on the new hex (checked in
  CAD 12-29: `platter_wheel` vs `gb_collar`/`gb_base`/motor/screw heads all empty; control 0.35 lower collides). plate18 wheel only when
  going to the belt drive. His printed stands 3 stay (springs in the base's rails); no stand print.
- Next: ask what printed and how the plate snaps on the SC8UU blocks, frame, head lock and stands fit. Not verified: any real fit.

## 2026-12-21 · Tim at a printer (2 printers at once)
Tim: "top priority is everything connected to the carraige (bearing connector, pen holder, etc), anything
connected to the chain ... base plate or stand designs ... only if you think they're ready." -> plate15
(b455272, `build/print/plate15_v4_carriage_penhead_belt.3mf`: V4 carriage plate + frame, penhead body +
sleeve, 6 collets, penhead_fit_cap, carriage_fit_frame, belt bridge/slider/wedge; packed for a 256 bed by
scratchpad make_plates.py, no slicer run: Bambu CLI -17 preset mismatch; respaced to 10 mm gaps 495c648
after Bambu flagged plate8's chain_fixed_end vs chain_link_12 brims) + existing plate8 (V3 tray + chain; V4 keeps the I1 chain socket).
V4 bases/stands left out (not approved). Ask what printed / how the pegs + snaps fit.

**Review later on 12-21 (Tim: "see if there's any improvements you think we should make"; nothing built):**
- Bambu CLI -17 solved: flatten the BBL presets' `inherits` chain into one json each and set process/filament
  `compatible_printers` to the machine name. Measured (X1C, 0.20 Standard, PLA Basic): plate15 2 h 50, 84 g;
  plate8 2 h 20, 85 g; both "Success".
- **Weak spot: penhead_body's 4 pegs** print sideways in mid-air (2.5 mm, held at one end) and are the only thing
  holding the head on. Reasoned: spring 0.49 N/mm; at 1.5 mm press, upward push + drag tip the head with
  19-32 Nmm = ~1.3-2.1 N pull per lower peg (up to ~4 N at 3 mm). Proposed: T-shaped tongues that enter the
  frame's slots at the top of the travel and are captive below it (reprint frame + head only).
- **Proposed: get the first real drawing on the single gear he likes** (collar + cage), MS1+MS2 jumpers = 1/16
  ($101 8.889) or MS1 = 1/32 (17.778, 0.09 mm steps at r 90), then Fine test; gear drive only if that fails.
  Reverses the 12-15 "gear recommended". Unknown: which base is on the machine now.

**Go 12-21 (Tim: "yeah go ahead and make the recommended changes to the design. also take a look at the
double-gear plan and base plate system again ... Make the recommended changes to that aswell"):**
- **Locking pen head DONE, merged 7910b0a, NOT printed:** `cad/v4-carriage-2.scad` (header = full reasoning; includes
  the old file, which is unchanged), `carriage_frame_t` + `penhead_body_t` STLs, `build/print/plate16_v4_lock_frame_penhead.3mf`
  (1 h 24, 35.8 g, builder's slice), pictures `build/v4/img/tlock_*.png`. Replaces only plate15's frame + pen head body.
  On: jog slider fully up, push head straight on, hold, jog down 8+ mm. Off: fully up, pull forward.
  Not verified: real fit, spring arm strength (2 x 2 mm, 26 long), stage motor vs ~0.5-1.4 N extra rub, slider really
  reaching its calculated top; with the pen sticking out > ~20 mm (normal 12) the top catch passes an opening.
- **Gear base 2 DONE, merged, NOT printed:** decision + numbers `docs/v4-gear-base-2.md`, CAD `cad/v4-gear-base-2.scad`
  (new file), pictures `build/v4/gear_base_2_*.png` (`before_after` first). His hex collar with 60T belt teeth sits on an
  UNPLUGGED middle NEMA 17 (its ball bearings hold the platter); a second NEMA 17 drives it by belt. Two of his cages
  printed on the base, springs in the rails instead of the gib (his printed stands stay). plate17 base + hex 4 h 10
  183 g, plate18 wheel 3 h 58 173 g, plate19 = single-gear base instead of 17 + 18, 3 h 23 157 g.
  Supersedes the V4 pads base in `v4-platter.scad`. Open: spare third motor there and spinning freely; the 220 mm loop
  is 6 mm wide, not 9 (listing said "-9"); 8 M3x8 screws; spring grip; support removal; clearance to the carriage not run.
- **Advice given to Tim:** first drawing on the single gear (jumpers above), print 17 + 18 only if lines look stepped.
- The 3D viewer was NOT updated for either part (Tim found an earlier one "poor"); the pictures replace it.

## Goal right now
**2026-12-15: full design review done; V4 proposals waiting on Tim's approval.** Tim: "Don't make
permanent changes yet ... make sure our old design is kept until I approve something." Review:
`docs/design-review-2026-12-15.md` (pros/cons per part, past mistakes, caliper list, §10 = 4
decisions for Tim). New files only, nothing existing changed: `cad/v4-frame.scad` (stand gib lock +
belt bridge with wedge tensioner, STLs `build/v4/stl/`), `cad/v4-platter.scad` (base with motor
pocket printed in; `drive` gear|direct, `support` slide|bb|stops; direct defaults to stops).
"Single gear" was read as direct drive (told Tim). Decisions open: gear vs direct (Claude: gear +
slide pads), stand gib reprint, belt bridge, buy switch/fuse/XH cables (~$15–30). NOT verified: no
slice of the V4 bases (Bambu CLI refused presets), center_y 3.0 unmeasured, motor end play.
3D comparison viewer (today vs V4: platter gear/direct, stand gib, belt bridge; explode, cut, tilt):
artifact https://claude.ai/artifact/E58B9diLyUaf9LP1oGdG3n (private), source `docs/v4-viewer.html`,
scenes from `python tools/make-v4-viewer.py` (venv `C:/Users/timha/AppData/Local/Temp/claude/venv3d2`,
trimesh) then embedded glTF `.json` (artifact refuses `.glb`; the page repacks them to GLB because the
artifact CSP blocks `data:` fetches). 2026-12-16 Tim asked: wear/friction of gear platter on pads, and
what the gib is for (answered in chat; no change).
**2026-12-16 Tim rejected V4 direct + the wedge:** "Our old design with the solid little connector
piece to the motor and the hex indent was a great design and had virtually zero wobble. ... our old
motor cage design was great." -> single gear = today's V3 (collar + hex taper + cage), unchanged.
V4 gear reworked (builder, branch `design-v4cage`, worktree `C:/Users/timha/AppData/Local/Temp/claude/wt/polar-cnc-plotter-v4cage`):
wedge -> old-style cage (motor hangs from a roof by its 4 face screws, slides in slots for belt
tension), pads + spindle kept. MERGED 4d28ee8 (e7373a0 cage + separate roof `roof_gear.stl` on 4
pins, motor slides ±3; 1727a75 four 4.5 mm key slots through the gear wheel face over the roof screws
at one wheel angle + rim notch, since the heads sit under the wheel). All chk_* as required.
Viewer updated (version 1797477279-695f): "Single gear" tab = today's V3 (frame_base + collar),
V4 gear shows the roof. NOT verified: real screw head height, pads sliding over the key slots,
pin fit 3.0 in 3.4, no slicer run. Worktree folder left for the weekly sweep (Permission denied).
**2026-12-17 Tim:** "one thing we need to get down is the new carraige connector to the bearings and
the pen-holder spring thing. could you show me an artifact that covers that well?" -> DONE:
`cad/v4-carriage.scad` (162bc90, merged 09feccb; carriage-2 untouched) on Tim's 11-16 stage measurements:
V3 snap plate unchanged, stage holder redrawn for 17.3 deep stage, pen head = 10.4 cap with 4 octagon pegs
into the slider holes + V3 flexure (3.5 mm to stop) + 2 tongues in holder slots, pen reach 8.4 mm shorter.
All chk_* as designed. STLs carriage_/penhead_/collet_ in build/v4/stl. Viewer: "Carriage" topic in
https://claude.ai/artifact/E58B9diLyUaf9LP1oGdG3n (pull apart, cut open = section at x 0, Press the pen =
v4c_press 1 pose: slider + head 3.5 mm down, pen stays); export scene `carriage` in tools/make-v4-viewer.py.
NOT verified: peg grip (nothing clips the head; print penhead_fit_cap first), tongue stiffness gain (0.3 play),
head hits holder straps ~2 mm before stage ends, 29 mm cap bridge unsliced, SC8UU/nut-screw/motor sizes assumed.
Tim was annoyed it took ~2 h: next time show the current design first and redesign alongside.
**2026-12-11 (talk only), open questions:** (a) buy two 623ZZ bearings (3×10×4) to replace the toothed idler + pink
stand-in (money, his call; recommended over another idler 2-pack); (b) if the wheel is reprinted,
close the 6.5 mm push-out hole with a ~1 mm skin (recommended) or drop it in a 623ZZ hub redesign;
(c) rod cutting: hacksaw / rotary cut-off / bolt cutters + file; M3-bolt axle offered only as a
fallback. UVU Print Lab (CS bldg room 704, email STL, $2 min) posts fall hours only; UVU is closed
Dec 24–Jan 1 (uvu.edu/schedule/fall).
**2026-11-15:** everything asked for is live (ee40a77), incl. the layout redesign.

**TIM'S MONDAY LIST** (Tim 11-14: "I'm not gonna see my plotter until monday so keep track of all
the things I need to do when I'm back there as well as prints that need to be printed"). Tick as he
reports. V3 supersedes the 11-14 stands 2 / pen-holder plans (old list in the archive).
- **11-16 later: Tim printed sled 1 + roof 1 + base (plate12).** Problems → sled 2 (plate13 re-exported):
  rod hole 3.1 too tight → 3.3; motor cage open at the BACK (+y) with the plate cut away, walls front /
  outer / wheel side, motor plug points back; 4 printed M3 nuts in plate13 (Tim has only 1 real nut;
  printed ones only locate the sled). Tim's standing asks for any future reprint: **stands → full
  trapezoid groove that grips the rail** ("I was right ... it comes apart easily"; printability of
  the undercut must be solved, e.g. supports) and **base → wire guides for the Y (platter) motor cord**.
- **11-16 GEAR PLAN (supersedes the list below):** [x] plate3 stands printed · READY: plate12 gear
  base (floored pocket, 73cad63) · plate13 sled + roof (ca9bd24; all chk_* rerun 11-16 at final
  height: EMPTY, motor_sled = 0-thick face contact only) · plate5 clamp ring WITHOUT collar 3 ·
  READY: plate14 wheel + stand-in (a64512e). Idler OD 18 from the listing (Tim: "Just trust these
  measurements"; no test strip). **Only ONE spare idler** (the other is on the carriage belt; my
  "other order" reading was wrong). Fit order: stand-in pressed in FIRST (up to ceiling), real idler
  below it on the boss. 6.5 mm push-out hole at the platter centre (under the pad). Tim may order a
  2-pack ("if it's really useful") to swap in later. Fixed: gt2_plo undefined under `use` → the 60T
  ring's lower flange never rendered before a64512e (checks rerun with it: clean) ·
  BLOCKED: plate9/9t/10 (carriage2_frame hits the 17.3 frame; cap needs sl_h 10.3 + 4 pegs). Belt 6 mm.
  Base 2 superseded. Hardware: 4 M3x8 + nuts, 3 mm rod cut to 56.7.
- The old print order is superseded: see the print status section at the top (list kept in `docs/archive/progress-2027-01-01.md`).
- Measure (all ASSUMED in the scad files; fit tests cover most): [ ] SC8UU height 34 / length 30 /
  M4 spacing 18×24 / profile · [ ] stage depth 10, end caps 4, motor Ø15, bump 6×1.5 · [ ] slider
  25×14, 10 proud · [ ] every pen's diameter 10–20 mm above the tip (collets 8–16) · [ ] microswitch
  20×10×6.4, holes Ø2.3 9.5 apart · [ ] heatsink height ≤ 23.5 above the shield · [ ] idler width ·
  [ ] band thickness · [ ] motor shaft length (23.5 assumed).
- Buy (his call, $): microswitch (~$1–5) for homing.
- Assemble/test: follow build.html **V3** tab · homing switch to X− endstop pins (D9; C→GND,
  NO→signal), Settings → Homing switch on, Calibrate → Find center → Measure · Pen press ~1.5 mm then
  Pen height · Calibrate 6 Speed test, 7 Photo check · **Fine test** (decides microsteps / gear
  reduction) · first real drawing.

## Status
| Area | State | Notes |
|---|---|---|
| Plotter app | live d81d66e+ | Test drawing, Fine test, Stipple/Lines, Swing + Shuffle, Home, live progress, Resume, Calibrate 7 steps (6 Speed, 7 Photo check), spring pen press |
| App layout redesign | live ee40a77 | Tim: "make the app's layout and design much more improved"; `js/layout.js` = tab switching only; visual choices listed in chat.md 11-15 |
| Build guide | live | V1/V2 exact steps + fly-in animations + faster 3D (V2 23→12 ms/frame phone); **V3 tab** 19 steps, `build/plotter-v3.glb` |
| V3 hardware (cad) | tray + chain printed; stands 3 unsettled; rest not printed | stands 3 (wire clips, tray pockets), cable chain + tray, carriage 2 (snap, no screws), spring pen head + collets, switch mount, board cover |
| V2 | frozen | `cad/printed-frame-v2.scad`, `build/v2/stl/` |
| Machine | V2 built; all axes move | `$$` never read by Claude; nothing of 11-14/15 run on it |
| V4 proposals (cad) | designed, merged, NOT printed, awaiting Tim | `cad/v4-frame.scad` (stand gib, belt bridge), `cad/v4-platter.scad` (gear base with cage + roof; direct REJECTED), `cad/v4-carriage.scad` (snap plate, stage holder for the measured stage, peg-on spring pen head); STLs `build/v4/stl/`; review `docs/design-review-2026-12-15.md` |
| V4 3D viewer | private artifact | https://claude.ai/artifact/E58B9diLyUaf9LP1oGdG3n (Platter / Stand joint / Belt / Carriage); source `docs/v4-viewer.html`; scenes `tools/make-v4-viewer.py <scene>` (~6 min for carriage) |
| Ideas artifacts | private | upgrades https://claude.ai/artifact/McW2e5CAoqo8RtPp6u54a1 · more ideas (gear reduction, sand table deep-dive, WiFi) https://claude.ai/artifact/HBpKibNKhBnTWh7uVMuFcS |

## Authorized next steps
- 2026-11-15 · "you can build all the software improvements right now" + "make the app's layout and
  design much more improved" + exact build instructions per version + faster 3D + fine test (all
  built except the layout, which is running).
- 2026-11-15 · "make a V3 on the cite … keep all the content our V2 has with V2, and only add to the
  cite with V3" (done).
- Nothing new as of 2027-01-01: the redesign (holders, motor way in, carriage, bar) waits for his go and his caliper readings.
- 2026-10-27 · Moving the machine with tiny jogs from Claude's serial session, after a "ready" in
  the question box each time.

## Standing instructions (Tim's words)
- "Make sure that you consider that the multiple adjustments might adjust the design of multiple
  different prints … Consider everything you can to make the output perfect." (11-15, V3 hardware)
- "everything is able to easily come apart", "I don't really want to get any more bolts/screws" (11-14)
- "replace my current pen holder with the nicer one I desigend and bought" (micro linear stage, 10-26).
- "If I click "set center" after the center has been calibrated, automatically move the pen to the
  center, don't mess with or change any calibration settings. Calibration can only be changed if you
  re-do calibration." (11-16)
- Don't redesign parts that already work: "Our old design with the solid little connector piece to the
  motor and the hex indent was a great design and had virtually zero wobble. I also don't know why you
  did the motor wedge design. our old motor cage design was great." (12-16). New designs go in new files
  until he approves ("make sure our old design is kept until I approve something", 12-15).
- Show something fast: "why is this taking so long, your projects never take 2 hours to complete. it's
  just 2 artifact?" (12-17) -> show the existing design right away; run slow CAD redesign alongside.
- Global rules apply (`~/.claude/CLAUDE.md`).

## Traps
- **Power off = 12 V AND USB unplugged** before touching drivers or motor plugs (a driver died 10-27).
- A shorted driver pulls 5V–GND to a few Ω, trips the Uno's polyfuse, no COM port. Find it by adding
  drivers one at a time. Ω readings only mean something fully unpowered.
- Tim says "X motor"/"Y motor" for carriage/platter; confirm which when he says "swapped".
- Y axis is platter DEGREES (`$101` = steps/degree). World +x in the CAD = machine X− = app "Right"
  (motor side); the pen draws on the idler side.
- Homing switch sits at world x ≈ +74 (machine X ≈ −74, motor side), NOT at −74 world. Lever is
  pressed ~2.3 mm at the end of travel (c 78): check it survives (NOT verified).
- Board cover needs the wheel removed to fit (4.5 mm gap).
- At c = −95 the pen is over the clamp ring (inner radius 92): drawings end at r ≈ 92.
- sim.html runs app.js too: any control must exist in index.html AND sim.html or be null-checked;
  load sim.html?v=1 and ?v=2 headless after every app change.
- GRBL/plot tests use real timers and flake on a busy machine: rerun once before believing a fail.
  `check-calibrate` phone: sim.html's Calibrate panel can keep scrolling ("element is not stable").
- Rebuilding the model rewrites STLs/GLBs (vertex order only for V1/V2): `git checkout --` the ones
  you didn't mean to change. OpenSCAD from PowerShell needs `-D 'part=\"x\"'`.
- PowerShell `[IO.File]` with a relative path resolves against the original project folder, not a
  worktree: pass `(Resolve-Path f).Path`.
- Worktrees under `C:/Users/timha/AppData/Local/Temp/claude/wt/` often fail `git worktree remove`
  (Permission denied on `.git/worktrees/*`, OneDrive): leave for the weekly sweep. Stale: software,
  guide, draw, chain, carriage, misc, run, v3.
- Leave the untracked `build/stl/carriage_plate.3mf` alone (Tim's file).
- **Pen head cap is WRONG for the real slider** (Tim measured 11-16: 25.2 wide × **10.3 tall** along
  the travel; carriage-2.scad assumes sl_h 14 → 3.8 mm vertical slop). Fix sl_h (cap 10.4) before plate10
  is printed; stick-out still unmeasured. Slider = cream plastic block on 2 steel rods, front face has
  4 plain (unthreaded) holes Ø2.2, 3.0 deep, centres 4.9 apart along the travel × 19 apart across
  (Tim confirmed 11-16) + lead-screw nut screw in the middle. Plan: 4 printed pegs inside the cap.
  More 11-16 measurements (Tim's words: "linear motor" = stage, "frame", "block"): frame depth 17.3
  (st_d, was 10), block top 19.85 → sticks out 2.55 (sl_d, was 10): cap can only wrap 2.55 of the block
  sides, and **carriage2_frame (fr_y0 25.3, straps) collides** with the deeper frame → redesign it.
  End caps: top (motor end) 16.1, bottom 5.2 (st_cap was 4). Motor ~Ø16 with flats 12.6 wide, top 17.6
  above the frame's back (0.3 above the frame face), sits within the top end cap. Not changed yet (Tim: "just talk to me"). Explainer artifact:
  https://claude.ai/artifact/XfTWdPC4rFQRP3Wq4Gj32H (finger test, slot-guide idea).
- Claude can drive the plotter (COM3 115200, PowerShell SerialPort) only with the app disconnected,
  ~2.5 s after open, after Tim says "ready" in the question box.

## Decisions
- D1 · 2026-10-16 · sweep: hidden SVG layers not plotted; clamped number boxes; aria-labels.
- D2 · 2026-10-25 · build guide GLB nodes `<part>__<piece>`, materials in `MATS`.
- D3 · 2026-10-25 · X belt in the rod plane, lower run zip-tied round the carriage pegs.
- D4 · 2026-10-26 · carriage plate pocket for the micro stage, +0.3 mm clearance per side.
- D5 · 2026-10-26 · direct-drive platter (hub on the NEMA shaft); gear reduction revisited 11-15 (D11).
- D6 · 2026-10-27 · red A4988 on Z; TMC2209s on X/Y.
- D7 · 2026-11-14 · Calibrate never draws; defaults guarded by "Change your defaults?" (archive).
- D8 · 2026-11-15 · V2 frozen as snapshots; V3 = live printed-frame.scad + cable-chain + carriage-2
  + extras; only one file owner per scad (docs/upgrades-plan.md I5).
- D9 · 2026-11-15 · homing is app-side (jog to `Pn:X`, back off, re-touch, G92), no `$H`, `$21`=0.
- D10 · 2026-11-15 · spring pen head: press capped 3 mm (stop at 3.5); with a press, up = touch + 2.
- D11 · 2026-11-15 · gear reduction NOT built: Fine test decides; try 1/16 microsteps first.
  2026-11-16 designed in CAD `cad/gear-reduction.scad` (artifact card 6, 3D + to-scale section):
  spare metal 16T → 60T ring on the wheel hub = 3.75:1, 220 mm (110 T) belt → C 70.611 mm; Tim's two
  spare idlers stacked as the wheel bearings on a fixed 3 mm rod (55.5 mm) in a printed post; motor
  drops 5.5 mm through a base window on a drive sled (slides y, ±3 mm x belt tension, separate roof);
  wheel ribs notched for the pulley. Wheel underside still z 49.0 (same as collar 3). $101 → 16.667.
  4 prints (base, sled, roof, wheel ~6 h) slice clean, no supports; clash checks empty/contact only.
  Tim asked "1 bearing or 2?": 1 works, 2 ~3× steadier (reasoned). Not printed, not committed to build.
  **11-16: Tim chose gears before printing base 2** ("design a base plate print that supports the double
  gear system"). `build/print/plate12_gear_base.3mf` (b6f2287) = gr_base, window widened to also fit C20
  (printed 20T if the loop is 9 mm). Sled/roof/wheel prints wait on belt width + idler flange. With gears:
  collar 3 and wheel 2 not needed; $101 ×3.75 (re-run Calibrate turn test). Base 2 superseded.
- D13 · 2026-11-16 · centre gap auto-dodge (751658d): with offset ≠ 0, `dodgeGap` (polar.js) slides the
  drawing the smallest amount that puts the |offset| circle (+0.5 mm) on blank paper, shrink ≥ 0.85 only
  if the slide would cross R; null when no blank spot within min(20, 0.15R) mm (UVU logo at 5 mm).
  `place.auto` (app.js `autoPlace`) until a hand drag; Reset / Crop turn it back on; sketches skipped.
  Stats line says "moved X mm off the center gap". Tests `tests/dodge.test.mjs`.
- D14 · 2026-11-16 · Set center (617fe7d): once `grbl.center` is known, the button only lifts the pen and
  goes to X0 (`grbl.goCenter`), no G92. Center lost + homing measured → Home first. Neither → sets as before.
  Tim: "Calibration can only be changed if you re-do calibration." Label still "Set center" (his call).
- D12 · 2026-11-15 · ideas parked as artifact cards: sand table (V4, option B both motors fixed),
  WiFi brain (ESP32 bridge recommended, ~$6, NOT built: needs his OK to buy).

## NOT verified
- Anything about the real machine is Tim's report; Claude only sees GRBL's replies.
- Plate22 on the real printer, and that UVU's X1C is reachable from his home (online, cloud mode).
- **V3 parts** (tray + chain printed, no fit report): snap stiffness, spring feel, 0.25 mm thread clearance, collet grip,
  chain snap force and whether it holds itself up, switch click on real parts, wire lengths through
  the chain. Every ASSUMED size in cad/carriage-2.scad, cable-chain.scad, extras.scad.
- Homing on real GRBL (`Pn:X` timing, overshoot at his $120); the sim's 74 mm switch position.
- Resume after a real power cut (12-31: pen lift before Home, the angle check, turning with the arrows), `pagehide` reaching a
  real serial port before the browser closes it, Pause + quick Resume at his real slowing time; whether a skipped Speed-test run is obvious by ear; Photo check with
  a real camera photo; Fine test's 0.25 mm combs, Stipple and Lines on the real plotter.
- Build guide 3D speed on a real iPhone (measured only in headless WebKit; V3 4.05 vs V2 3.65 ms
  with a busy CPU).
- CALIBRATE 3/4 + SAFEGUARDS on the real plotter (details in the archive).
- Web Serial only exercised with `?demo` / stand-in `navigator.serial`.
- Centre-gap dodge and the new Set center are tested in node + headless `?demo` only, not on the plotter.
- Gear reduction (`cad/gear-reduction.scad`): idler flange Ø18 and belt width 6 are ASSUMED (belt
  listing says "-9"; a 9 mm belt needs a printed 20T instead); which two leftover parts are idlers is
  Claude's reading of Tim's words; wobble 0.14 vs 0.45 mm is reasoned from ~0.02 mm bearing play.

## Rejected / parked
- ~~Short NEMA motors~~ · 2026-10-25 · keep the 42 Ncm motors with direct drive.
- ~~Whiteboard loop, Showcase page~~ · 2026-11-15 · need a bought sheet / Tim's photos; not built.
- ~~V4 direct-drive platter + motor wedge~~ · 2026-12-16 · Tim: today's hex collar + motor cage have virtually zero wobble; single gear = today's V3.
- ~~Moving the X motor to the other side~~ · 2026-11-14 · only moves the stop; app draws on the idler side.

## Map
- App: `index.html`, `sim.html`, `css/app.css`, `js/*.js` (see CLAUDE.md). Build guide:
  `build.html`, `css/build.css`, `js/build*.js`; models via `python tools/make-build-model.py [v3]`.
- CAD: `cad/printed-frame.scad` (live/V3 frame), `cad/printed-frame-v2.scad` (frozen),
  `cad/cable-chain.scad`, `cad/carriage-2.scad`, `cad/extras.scad`, `cad/plotter-parts.scad`;
  plates `build/print/*.3mf`. Bambu CLI slice recipe: chat.md 11-15.
- Tests: `node --test tests/*.test.mjs` (from PowerShell pass `(Get-ChildItem tests\*.test.mjs | % FullName)`;
  piping through Select-String with 2>&1 loses the output) · last run 2027-01-01 (`--test-concurrency=4`, about 3 min): **241 passed / 0 failed**. With 2 files at once on a full CPU, 2 old timing tests failed and passed alone.
- Calibrate browser check: `node tools/check-calibrate.mjs phone|desktop <outdir> [baseUrl]`
  (Playwright WebKit on `sim.html?v=2`, ~3 min, background; 59 checks as of 11-15).
- Connect check: `node tools/check-connect.mjs <outdir> [baseUrl]` (5 checks).
- Simulator: `#simSpeed [data-speed="20"]`; `plotterSim.grbl` (`pos`, `real()`, `wco`, `received`).
- Live: https://timothyhadfield.github.io/polar-cnc-plotter/ (`build.html` = guide) · GitHub Pages
  from `main`; every push redeploys (a hook reports when the commit is live).
- Python venv for the model: `C:/Users/timha/AppData/Local/Temp/claude/venv3d` (if "No pyvenv.cfg",
  `python -m venv --clear` it and `pip install trimesh numpy`).
- Project path: `C:\Users\timha\OneDrive\Desktop\my-website\Code Projects\Electrical\polar-cnc-plotter`.
