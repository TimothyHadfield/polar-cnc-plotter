"""Export the CURRENT design (gear base 2, stands 3, V4 locking carriage, tray + chain, extras) for
docs/design-explainer/ : one mesh per selectable piece, carriage at c = 0, head in "pen touching" pose.
Writes docs/design-explainer/model.json (positions int16 in 0.01 mm, normals int8, indices; base64).
Nothing in cad/ is changed.  Usage: python tools/make-explainer-model.py   (add --check for clash checks)
Needs: OpenSCAD, pip install trimesh numpy scipy networkx fast_simplification manifold3d
"""
import base64, importlib.util, json, os, re, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
import numpy as np
import trimesh

HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("bm", os.path.join(HERE, "make-build-model.py"))
bm = importlib.util.module_from_spec(spec); spec.loader.exec_module(bm)
ROOT = bm.ROOT
OUT = os.path.join(ROOT, "docs", "design-explainer", "model.json")
p = lambda f: f.replace(os.sep, "/")
CAR = p(os.path.join(ROOT, "cad", "v4-carriage-2.scad"))
GB = p(os.path.join(ROOT, "cad", "v4-gear-base-2.scad"))

SCREW = """
module m3(l = 8, head = 2.4) { cylinder(d = 5.6, h = head, $fn = 24); translate([0, 0, -l]) cylinder(d = 3, h = l + 0.1, $fn = 16); }
"""
# ---- V4 carriage (new locking frame + head); threads drawn coarser for the view
CAR_PARTS = {
    "blocks": "v4c_show_blocks();", "plate": "v4c_show_plate();", "stage": "v4c_show_stage();",
    "slider": "v4c_show_slider();", "cframe": "v4c_show_frame();", "head": "v4c_show_head();",
    "headp": "v4c_press = 1; v4c_show_head();",                     # pressed: same pen height, slider 3.5 lower
    **{f"collet{i}": f"v4c_pen_d = ph_pens[{i}]; v4c_show_collet();" for i in range(6)},
    "sleeve": "v4c_show_sleeve();",
    "bridge": "belt_bridge();", "bslider": "belt_slider(slider_xs(wedge_in));", "bwedge": "belt_wedge(wedge_in);",
}
CAR_SRC = """include <%s>
part = "none";
module thread_solid(rmin, d, P, h, n = 32)
  linear_extrude(h, twist = -360 * h / P, slices = ceil(h / P * 8), convexity = 8)
    polygon([for (i = [0 : n - 1]) let(t = 360 * i / n, r = thr_r(P * i / n, rmin, d, P)) [r * cos(t), r * sin(t)]]);
v4c_c = 0;
""" % CAR
# ---- gear base 2
GB_PARTS = {
    "base": "gb_base();", "hex": "gb_at_wheel() gb_collar();",
    "wheel": "gb_at_wheel() platter_wheel();", "wheel2": "gb_at_wheel() gb_wheel();",
    "ring": "gb_at_wheel(0, w_h + disc_t + pad_t + paper_t + 0.1) clamp_ring();",
    "pad": "gb_at_wheel(0, w_h + disc_t) cylinder(d = disc_d, h = pad_t, $fn = 128);",
    "paper": "gb_at_wheel(0, w_h + disc_t + pad_t + 0.05) cylinder(d = disc_d - 4, h = paper_t, $fn = 128);",
    "cscrews": "for (x = [-15.5, 15.5], y = [-15.5, 15.5]) translate([x, center_y + y, gb_ztop - gb_sink]) m3();",
    "dscrews": "for (x = [-15.5, 15.5], y = [-15.5, 15.5]) translate([gb_xd + x, gb_yd + y, gb_ztop - gb_sink]) m3();",
    "dpulley": "gb_pulley();",
}
GB_SRC = 'include <%s>\npart = "none";\n' % GB + SCREW
# ---- everything unchanged, through make-build-model's V3 wrapper (gives the coloured pieces)
V3_NAMES = {"standR": "stand_right", "standL": "stand_left", "rods": "rods", "idler": "idler", "spacers": "idler_spacers",
            "ibolt": "idler_bolt", "xpulley": "x_pulley", "trayL": "tray_left", "trayR": "tray_right",
            "cfixed": "chain_fixed", "cmoving": "chain_moving", "mount": "switch_mount", "cover": "board_cover",
            "switch__body": "switch__body", "switch__lever": "switch__lever"}
NEMA = ["caps", "body", "core", "screws", "plug", "label", "shaft"]
for m in ("xmotor", "cmotor", "dmotor"):
    for s in NEMA: V3_NAMES[f"{m}__{s}"] = f"{m}__{s}"
for s in [k.split("__")[1] for k in bm.MATS if k.startswith("electronics__")]: V3_NAMES[f"el__{s}"] = f"electronics__{s}"
for s in ("body", "cap", "tip"): V3_NAMES[f"pen__{s}"] = f"pen2__{s}"
V3_NAMES["xscrews"] = "xscrews"; V3_NAMES["link"] = "link"

COL = {"orange": ("#e07a35", 0, .55), "blue": ("#2f8fb3", 0, .55), "green": ("#3a9d5d", 0, .55), "amber": ("#e0a020", 0, .55),
       "violet": ("#7b5cd6", 0, .55), "olive": ("#8b9d48", 0, .55), "teal": ("#2a7f86", 0, .55)}
MATS = {"base": COL["orange"], "standR": COL["orange"], "standL": COL["orange"], "hex": COL["amber"], "wheel": COL["blue"],
        "wheel2": COL["blue"], "ring": ("#1f5f7a", 0, .5), "pad": ("#3a3c40", 0, .9), "paper": ("#ffffff", 0, .9),
        "plate": COL["green"], "cframe": COL["amber"], "head": COL["violet"], "headp": COL["violet"], "sleeve": COL["orange"],
        **{f"collet{i}": ("#d9578a", 0, .55) for i in range(6)},
        "bridge": COL["teal"], "bslider": COL["violet"], "bwedge": COL["amber"], "blocks": bm.BEAD_BLAST, "rods": bm.STEEL,
        "stage": ("#b5b9be", .9, .4), "slider": ("#8e939a", .9, .4), "idler": bm.ALU, "spacers": COL["orange"], "ibolt": bm.STEEL,
        "xpulley": bm.ALU, "dpulley": bm.ALU, "cscrews": bm.STEEL, "dscrews": bm.STEEL, "xscrews": bm.STEEL,
        "trayL": COL["olive"], "trayR": COL["olive"], "cfixed": ("#b8862b", 0, .5), "cmoving": ("#b8862b", 0, .5),
        "link": ("#3c4147", 0, .5), "mount": COL["green"], "cover": COL["green"], "switch__body": bm.BLACK,
        "switch__lever": ("#d8d8d8", 1, .3)}
for m in ("xmotor", "cmotor", "dmotor"): MATS.update(bm.NEMA(m))
MATS.update({k.replace("electronics__", "el__"): v for k, v in bm.MATS.items() if k.startswith("electronics__")})
MATS.update({f"pen__{s}": bm.MATS[f"pen__{s}"] for s in ("body", "cap", "tip")})
CLUSTER = {"link": .3, "cfixed": .3, "cmoving": .3}
MAXF = 16000


def scad(src, out, defs=()):
    r = subprocess.run([bm.OPENSCAD, "-o", out, *[a for d in defs for a in ("-D", d)], src], capture_output=True, text=True)
    if not os.path.exists(out): print("FAIL", out, r.stderr[-600:]); return None
    return out


def b64(a): return base64.b64encode(a.tobytes()).decode()


def main():
    tmp = tempfile.mkdtemp()
    v, _ = bm.echo_numbers(tmp, bm.LIVE_FRAME, bm.V2_VARS, "V3F", "echo(P = platter);\n")
    c2, c2t = bm.echo_numbers(tmp, bm.CARRIAGE2, bm.V3_C2_VARS, "V3C", "echo(SB = c2_sb_touch(ph_stick));\n")
    g, _ = bm.echo_numbers(tmp, GB, ["v4_mface", "gb_mz", "shaft_len", "gb_xd", "gb_yd", "center_y", "v4_zb", "v4_belt_w", "v4_C", "v4_W", "gb_ztop"], "GBN")
    a, _ = bm.echo_numbers(tmp, CAR, ["v4c_Sw", "v4c_sb", "v4c_stick", "ph_trav", "belt_t", "br_x", "bf", "sl_y0", "belt_w", "pen_y",
                                      "paper_z", "v4c_run_z0", "tl_top", "ph_pens[0]", "ph_pens[5]", "ph_grip", "slider_xs(wedge_in)"], "CARN")
    ch, _ = bm.echo_numbers(tmp, bm.CHAIN, ["ch_p", "ch_n", "ch_y", "ch_zlo", "ch_R", "ch_xf", "ch_mx", "drop_x", "drop_y", "tr_z0", "gut_y0", "gut_y1", "wire_x_y"], "CHN")
    nums = {**v, **g, **a, **ch}
    pen_z = a["v4c_Sw"] - a["v4c_sb"] - a["v4c_stick"] + 8
    sb = float(re.search(r"SB = ([-\d.e]+)", c2t).group(1))
    src3 = os.path.join(tmp, "v3.scad")
    with open(src3, "w") as f:
        f.write(bm.V3_SCAD.format(chain=p(bm.CHAIN), carriage2=p(bm.CARRIAGE2), extras=p(bm.EXTRAS), frame=p(bm.LIVE_FRAME),
                                  assembly=p(bm.ASSEMBLY), pz=v["plate_top"] + v["pad_t"], c=0, sb=sb, collet=11,
                                  **{**v, **{k: c2[k] for k in bm.V3_C2_VARS}}) + SCREW + f"""
v3show("xmotor") translate([{v['mx']}, {v['col_y0']}, {v['belt_z']}]) rotate([-90, 0, 0]) nema17();
v3show("cmotor") translate([0, {g['center_y']}, {g['gb_mz']}]) nema17({g['shaft_len']});
v3show("dmotor") translate([{g['gb_xd']}, {g['gb_yd']}, {g['v4_mface']}]) nema17({g['shaft_len']});
v3show("pen2") translate([0, {a['pen_y']}, {pen_z}]) pen();
v3show("link") chain_link();
v3show("xscrews") for (x = [-15.5, 15.5], z = [-15.5, 15.5]) translate([{v['mx']} + x, {v['col_y0']} + 4, {v['belt_z']} + z]) rotate([-90, 0, 0]) m3();
""")
    jobs = []
    for n, e in {**CAR_PARTS}.items():
        f = os.path.join(tmp, f"c_{n}.scad"); open(f, "w").write(CAR_SRC + e); jobs.append((n, f, ()))
    for n, e in GB_PARTS.items():
        f = os.path.join(tmp, f"g_{n}.scad"); open(f, "w").write(GB_SRC + e); jobs.append((n, f, ()))
    for n, full in V3_NAMES.items():
        part, _, sub = full.partition("__"); jobs.append((n, src3, (f'v3="{part}"', f'sub="{sub}"')))
    with ThreadPoolExecutor(6) as ex:
        stls = dict(zip([j[0] for j in jobs], ex.map(lambda j: scad(j[1], os.path.join(tmp, "o_" + j[0] + ".stl"), j[2]), jobs)))
    meshes = {n: trimesh.load(s, force="mesh") for n, s in stls.items() if s}
    parts, total = {}, 0
    for n, m in meshes.items():
        m = m.copy(); m.merge_vertices()
        if n in CLUSTER: m = bm.cluster(m, CLUSTER[n])
        if len(m.faces) > MAXF: m = m.simplify_quadric_decimation(face_count=MAXF)
        s = trimesh.graph.smooth_shade(m, angle=np.radians(32))
        pos = np.round(s.vertices * 100).astype("<i2"); nor = np.round(s.vertex_normals * 127).astype("i1")
        idx = s.faces.reshape(-1).astype("<u2" if len(pos) < 65536 else "<u4")
        col, metal, rough = MATS[n]
        parts[n] = {"c": col, "m": metal, "r": rough, "w": 2 if idx.dtype.itemsize == 2 else 4, "p": b64(pos), "n": b64(nor), "i": b64(idx)}
        total += len(s.faces); print(n, len(s.faces), np.round(m.bounds, 1).tolist())
    json.dump({"nums": nums, "parts": parts}, open(OUT, "w"), separators=(",", ":"))
    print("faces", total, "bytes", os.path.getsize(OUT), json.dumps(nums))
    if "--check" in sys.argv: check(meshes, nums)


def vol(a, b):
    try:
        r = trimesh.boolean.intersection([a, b], engine="manifold")
        return round(float(abs(r.volume)), 2) if len(r.faces) else 0.0
    except Exception as e: return f"ERR {e}"


def check(M, nums):
    """Overlap volumes (mm3) the older checks did not cover. 0 = clear."""
    print("--- clash checks; not watertight:", [n for n, m in M.items() if not m.is_watertight])
    j = lambda *k: trimesh.util.concatenate([M[x] for x in k])
    print("control: cover moved 12 mm toward the motors", [vol(M["cover"].copy().apply_translation([-12, 0, 0]), M[k]) for k in ("base",)])
    for k in ("base", "wheel", "wheel2", "hex", "standR", "dpulley"): print("cover vs", k, vol(M["cover"], M[k]))
    for s in ("caps", "body", "shaft", "plug"): print("cover vs dmotor", s, vol(M["cover"], M["dmotor__" + s]))
    for c in (-95, -60, -30, 0, 40, 78):
        for a in ("plate", "cframe", "head", "bridge", "bwedge", "blocks", "stage"):
            A = M[a].copy().apply_translation([c, 0, 0])
            for b in ("base", "wheel", "ring", "dpulley", "dmotor__shaft", "standL", "standR", "trayR", "trayL", "cover"):
                x = vol(A, M[b])
                if x: print("  c", c, a, "x", b, x)
    print("carriage sweep done (only overlaps are listed)")


main()
