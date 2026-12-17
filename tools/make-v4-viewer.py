"""Export the V4 comparison scenes as GLB files (one node per part) for the artifact viewer."""
import os, subprocess, sys, json, tempfile
from concurrent.futures import ThreadPoolExecutor
import numpy as np, trimesh

ROOT = r"C:/Users/timha/OneDrive/Desktop/my-website/Code Projects/Electrical/polar-cnc-plotter/cad"
OUT = os.path.dirname(os.path.abspath(__file__))
OPENSCAD = r"C:\Program Files\OpenSCAD\openscad.exe"
TMP = os.path.join(OUT, "tmp"); os.makedirs(TMP, exist_ok=True)

GR, PL, FR, PF = "gear-reduction.scad", "v4-platter.scad", "v4-frame.scad", "printed-frame.scad"
paper = "translate([0, %s, %s + w_h + disc_t + pad_t + 0.05]) cylinder(d = disc_d - 4, h = paper_t, $fn = 160);"
ring = "translate([0, %s, %s + w_h + disc_t + pad_t + paper_t + 0.1]) clamp_ring();"
frame = [("stands", "stand_right(); stand_left();"),
         ("rods", "for (z = [rod_lo, rod_hi]) translate([-rod_len / 2, rod_y, z]) rotate([0, 90, 0]) cylinder(d = 8, h = rod_len, $fn = 32);")]
v4p = [("base", "v4_base();"),
       ("wheel", "translate([0, center_y, v4_W]) v4_wheel();"),
       ("paper", paper % ("center_y", "v4_W")), ("ring", ring % ("center_y", "v4_W")),
       ("motor", "v4_motor();")]
SCENES = {
  "today": (GR, {}, [("base", "gr_base();"),
      ("sled", "translate([0, sy, 0]) { gr_sled(); gr_roof(); }"),
      ("wheel", "translate([0, sy, W]) gr_wheel();"),
      ("paper", paper % ("sy", "W")), ("ring", ring % ("sy", "W")),
      ("motor", "translate([0, sy, 0]) gr_motor();"), ("pulley", "translate([0, sy, 0]) gr_pulley();"),
      ("belt", "translate([0, sy, 0]) belt();"), ("idlers", "translate([0, sy, 0]) gr_idlers();"),
      ("axle", "translate([0, sy, 0]) gr_axle();")] + frame),
  "gear": (PL, {"drive": "gear"}, v4p + [("roof", "v4_roof();"), ("pulley", "v4_pulley();"), ("belt", "v4_belt();")] + frame),
  # direct = TODAY's single-gear design, unchanged (Tim 12-16 rejected the V4 direct + wedge)
  "direct": (PF, {}, [("base", "frame_base();"),
      ("wheel", "translate([0, pen_y, wheel_z0]) platter_wheel();"),
      ("collar", "translate([0, pen_y, wheel_z0]) shaft_collar();"),
      ("paper", paper % ("pen_y", "wheel_z0")), ("ring", ring % ("pen_y", "wheel_z0")),
      ("motor", "translate([0, pen_y, face_z]) nema17();")] + frame),
  "standold": (FR, {}, [("base", "frame_base();"), ("stand", "stand_right();")]),
  "standnew": (FR, {}, [("base", "frame_base();"), ("stand", "stand_right_v4();"), ("gib", "gib_right();")]),
  "belt": (FR, {}, [("blocks", "c2_blocks(0);"), ("plate", "v4_plate_at(0);"),
      ("rods", "for (z = [rod_lo, rod_hi]) translate([-45, rod_y, z]) rotate([0, 90, 0]) cylinder(d = 8, h = 90, $fn = 32);"),
      ("bridge", "belt_bridge();"),
      ("slider", "belt_slider(slider_xs(0));"), ("slider_end", "belt_slider(slider_xs(1));"),
      ("wedge", "belt_wedge(0);"), ("wedge_end", "belt_wedge(1);"),
      ("belt", "intersection() { v4_belt(0, 0.5); translate([-45, 0, 0]) cube([90, 200, 300]); }")]),
  # V4 carriage + spring pen head (cad/v4-carriage.scad); *_end = pressed (v4c_press = 1: slider 3.5 mm lower, pen stays on the paper)
  "carriage": ("v4-carriage.scad", {}, [(n, f"v4c_show_{n}();") for n in
      ["blocks", "plate", "stage", "slider", "frame", "head", "collet", "sleeve", "pen", "bridge"]]
      + [("rods", "for (z = [rod_lo, rod_hi]) translate([-45, rod_y, z]) rotate([0, 90, 0]) cylinder(d = 8, h = 90, $fn = 32);")]
      + [(n + "_end", f"v4c_press = 1; v4c_show_{n}();") for n in ["head", "slider"]]),
}

def run(job):
    scene, name, src, defs, expr = job
    w = os.path.join(TMP, f"{scene}_{name}.scad"); stl = w[:-5] + ".stl"
    with open(w, "w") as f: f.write(f'include <{ROOT}/{src}>\npart = "__none__";\n{expr}\n')
    args = [OPENSCAD, "-o", stl, w]
    for k, v in defs.items(): args[1:1] = ["-D", f'{k}="{v}"']
    r = subprocess.run(args, capture_output=True, text=True)
    if not os.path.exists(stl): return job, None, r.stderr[-400:]
    return job, stl, ""

jobs = [(s, n, src, d, e) for s, (src, d, parts) in SCENES.items() for n, e in parts
        if len(sys.argv) < 2 or s in sys.argv[1:]]
meta = {}
with ThreadPoolExecutor(8) as ex:
    res = list(ex.map(run, jobs))
scenes = {}
for (s, n, *_), stl, err in res:
    if not stl: print("FAIL", s, n, err); continue
    m = trimesh.load(stl)
    if len(m.faces) > 60000:
        try: m = m.simplify_quadric_decimation(face_count=60000)
        except Exception as e: print("no decimate", s, n, e)
    m.apply_transform(trimesh.transformations.rotation_matrix(-np.pi / 2, [1, 0, 0]))  # z-up -> y-up
    m.apply_scale(0.001)  # mm -> m
    scenes.setdefault(s, trimesh.Scene()).add_geometry(m, node_name=n, geom_name=n)
    meta.setdefault(s, {})[n] = [round(float(x), 5) for x in m.bounds.mean(axis=0)]
    print(s, n, len(m.faces))
for s, sc in scenes.items():
    sc.export(os.path.join(OUT, f"{s}.glb"))
    print("wrote", s, os.path.getsize(os.path.join(OUT, f"{s}.glb")) // 1024, "KB")
json.dump(meta, open(os.path.join(OUT, "centers.json"), "w"), indent=1)
