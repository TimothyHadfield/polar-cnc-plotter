# V4 gear base 2: how the platter is held (2026-12-21)

Design only, nothing printed. CAD: `cad/v4-gear-base-2.scad` (new file; `v4-platter.scad` and
`printed-frame.scad` untouched). Tim: "take a look at the double-gear plan and base plate system
again because I wasn't too happy with that our recent few times around."

**The choice, in one sentence: your hex connector gets belt teeth around its foot and sits on a motor
shaft exactly as before, but that middle motor is not plugged in (it is just a very good ball bearing),
and a second motor beside it turns the connector with the belt.**

## What is wrong with today's V4 gear base
| His words | V4 gear base (`v4-platter.scad`) |
|---|---|
| "solid little connector piece ... hex indent ... virtually zero wobble" | Hex gone. The platter lies loose on 3 pads; only its weight (~3 N) holds it down |
| "isn't solidly level and wiggles easily" | Pressing the front rim with ~1 N tips it 1.2 mm at r 90 (the backup stop is 0.5 mm low) |
| "friction ... too much or make it wear over time?" | Yes, it is a plastic-on-plastic slide: ~95 Nmm dry, and the pads and track wear |
| "our old motor cage design was great" | Half back: a cage with a loose roof on 4 pins; the screws are reached through 4 slots in the platter |
| "purpose of the gib thing" | Still an extra part, and it needs both stands reprinted |

## Candidates (platter face stays at 68.0)
| | Wobble at r 90, 1 N pen | Friction at the platter | Wear | Buy | Prints | Verdict |
|---|---|---|---|---|---|---|
| (a) hex on a printed turning journal | ~0.5 mm (0.1 a side over ~35 mm) | ~20 Nmm greased | slow | $0 | 4 | loses to (c) |
| (b) fat, tall printed spindle, no pads | ~0.6 mm (0.15 a side over 45 mm: the space under the wheel ends there) | ~20 Nmm greased | slow | $0 | 3 | play grows as it wears |
| **(c) unplugged NEMA 17 as the bearing, hex on its shaft** | **~0.1 mm, same as the single gear** | **~12-25 Nmm (magnet cogging)** | **none (ball bearings)** | **$0** | **3** | **chosen** |
| (d) pads kept, lighter load | 1.2 mm at the front rim | less | yes | $0 | 3 | platter still loose |
| (e) single gear, finer microsteps | ~0.1 mm | none | none | $0 | 0 | the baseline: still the first thing to try |

Why (c): he owns it. `docs/components.md` lists 3 NEMA 17s (carriage, platter, +1 spare); 5 pulleys
(one used); 2 closed loops. Everything he liked is kept: shaft fit, hex taper, cage, 4 screws on top.

## Numbers
All loads and stiffnesses are **reasoned**; the clearances they use are read from the CAD.
- **Wobble at r 90** (platter tilt from play x 90, 1 N pen):
  - this design and the hex single gear: motor bearing play 0.02 mm over ~28 mm = 0.06, + 5 mm shaft
    bending 0.03 = **~0.1 mm**. The hex taper itself has no play. The two share the same bearing, so
    whatever he saw on the single gear ("virtually zero") is what he gets here.
  - today's V4: 0 while the pen is over pad A, **1.2 mm** when the front rim is pushed.
  - rod version (idler + stand-in, 17 mm apart): 0.1 a side -> **~1.0 mm** (he saw it wiggle).
- **Torque**: cogging ~12-25 Nmm (typical NEMA 17 figure, not from this motor's datasheet) + pen drag
  27 Nmm = ~50 Nmm at the platter = **1.4 Ncm at the drive motor**, which has ~15-20 at 0.7 A: >10x spare.
- **Cogging ripple**: ~25 Nmm against ~60 Nm/rad of belt + motor = 0.04 mm at r 90, under a pen line.
- **Resolution**: 3.75x finer than single; `$101` = 16.667 at 1/8, 33.333 at 1/16. Same as the V4 gear plan.
- **Belt height** is set by the shaft tip, not by the taper, so it stays level however the taper seats.

## Rest of the base
- **Two of his cages side by side**, roof printed on, like his old one: slide the motor in from the open
  back, 4 screws from the top. Drive motor: slide it back to tighten the belt. Centre motor: +-3 mm for
  the pen line (tick marks = the model's place). No wedge, no loose roof, no slots in the platter.
- 1.2 mm of base stays under both motors: nothing falls through. Both plugs face the back; 3 clips lead
  the drive cord to the Uno. The centre motor gets no cable (leave its plug empty: shorted wires brake it).
- **Stand joint, base only**: two springs cut into each rail push the stand's hook tight against the
  rail. Works on his printed stands, no gib, no new screws. Reasoned: ~18 N per spring, two per side;
  absorbs +-0.25 mm of print error (today's play is 0.25 a face).
  The slits beside each spring go right through the rail (they must, or the spring cannot bend). They sit
  under the stands, 1 mm wide or so, not under the motors.
- **Single-gear sibling**: `mode = "single"` = his cage, collar and wheel unchanged, on this base plate.
- The gear base can also run as a single gear: leave the belt off and plug in the middle motor.

## Checked (12-21, computer only)
- Print files (sliced for the X1C, 0.20 mm, PLA, 15%, no warnings):
  | Plate in `build/print/` | Holds | Time | Plastic |
  |---|---|---|---|
  | `plate17_gear_base_2.3mf` | base + geared hex (supports under the cage roofs) | 4 h 10 | 183 g |
  | `plate18_gear_wheel_2.3mf` | wheel | 3 h 58 | 173 g |
  | `plate19_single_base_2.3mf` | single-gear base (instead of plate 17; his collar and wheel stay) | 3 h 23 | 157 g |
- Clash checks (`chk_*` in the .scad) are empty: turning wheel, ring and belt against base, motors and screw
  heads at every slide position; both motors' way in; screwdriver; stands; Uno. The controls that must
  touch do. The carriage was not run against it: height, outline and wheel size did not change.
- All 4 meshes are watertight, one body each, and fit the 256 mm bed.

## Costs and open points
- New prints: base, geared hex, wheel (the hex socket is the same, but the drive pulley needs a groove
  under the platter, so his current wheel does not fit the gear version).
- 8 M3x8 screws instead of 4 (the extra 4 are the ones from the old sled/collar, if he still has them).
- The middle motor's 4 screws go in before the belt. With the belt on, a 5 mm screwdriver touches it at 3 of
  them (measured, 0.5 mm), so nudging the pen line later means belt and hex off first.
- Check first: is the third NEMA 17 still there and does it spin freely? If not, build the single-gear
  sibling; a replacement costs money, so it is his call.
