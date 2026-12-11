// SVG path "d" string -> polylines (one per sub-path), curves flattened to within `tol` units.
// Handles M L H V C S Q T A Z, absolute and relative, with implicit repeats.

const NUM = /[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?/y;

// Arc flags may be written without separators ("a5 5 0 015 5"), so inside an arc the 4th and
// 5th numbers of each group are read as a single 0/1 character.
function tokenize(d) {
  const out = [];
  let i = 0, inArc = false, argi = 0;
  while (i < d.length) {
    const c = d[i];
    if (/[MmLlHhVvCcSsQqTtAaZz]/.test(c)) { out.push(c); i++; inArc = c === 'a' || c === 'A'; argi = 0; continue; }
    if (/[\s,]/.test(c)) { i++; continue; }
    if (inArc && (argi % 7 === 3 || argi % 7 === 4) && (c === '0' || c === '1')) {
      out.push(+c); i++; argi++; continue;
    }
    NUM.lastIndex = i;
    const m = NUM.exec(d);
    if (!m) { i++; continue; }  // skip junk
    out.push(+m[0]);
    i = NUM.lastIndex;
    argi++;
  }
  return out;
}

function cubic(out, p0, p1, p2, p3, tol, least) {
  const dd = Math.hypot(p1[0] - p0[0], p1[1] - p0[1]) + Math.hypot(p2[0] - p1[0], p2[1] - p1[1]) + Math.hypot(p3[0] - p2[0], p3[1] - p2[1]);
  const n = Math.max(least, Math.min(1000, Math.ceil(Math.sqrt(dd / tol) * 1.2)));
  for (let i = 1; i <= n; i++) {
    const t = i / n, u = 1 - t;
    out.push([
      u * u * u * p0[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t * t * t * p3[0],
      u * u * u * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t * t * t * p3[1],
    ]);
  }
}

function quad(out, p0, p1, p2, tol, least) {
  cubic(out, p0, [p0[0] + 2 / 3 * (p1[0] - p0[0]), p0[1] + 2 / 3 * (p1[1] - p0[1])],
    [p2[0] + 2 / 3 * (p1[0] - p2[0]), p2[1] + 2 / 3 * (p1[1] - p2[1])], p2, tol, least);
}

// Endpoint arc -> centre form (SVG spec F.6.5), then sampled.
function arc(out, p0, rx, ry, phiDeg, large, sweep, p1, tol, least) {
  if (p0[0] === p1[0] && p0[1] === p1[1]) return;
  rx = Math.abs(rx); ry = Math.abs(ry);
  if (!rx || !ry) { out.push(p1); return; }
  const phi = phiDeg * Math.PI / 180, cs = Math.cos(phi), sn = Math.sin(phi);
  const dx = (p0[0] - p1[0]) / 2, dy = (p0[1] - p1[1]) / 2;
  const x1 = cs * dx + sn * dy, y1 = -sn * dx + cs * dy;
  const lam = (x1 * x1) / (rx * rx) + (y1 * y1) / (ry * ry);
  if (lam > 1) { rx *= Math.sqrt(lam); ry *= Math.sqrt(lam); }
  const num = rx * rx * ry * ry - rx * rx * y1 * y1 - ry * ry * x1 * x1;
  const den = rx * rx * y1 * y1 + ry * ry * x1 * x1;
  let co = Math.sqrt(Math.max(0, num / den));
  if (large === sweep) co = -co;
  const cxp = co * rx * y1 / ry, cyp = -co * ry * x1 / rx;
  const cx = cs * cxp - sn * cyp + (p0[0] + p1[0]) / 2, cy = sn * cxp + cs * cyp + (p0[1] + p1[1]) / 2;
  const ang = (ux, uy, vx, vy) => Math.atan2(ux * vy - uy * vx, ux * vx + uy * vy);
  const t1 = ang(1, 0, (x1 - cxp) / rx, (y1 - cyp) / ry);
  let dt = ang((x1 - cxp) / rx, (y1 - cyp) / ry, (-x1 - cxp) / rx, (-y1 - cyp) / ry);
  if (!sweep && dt > 0) dt -= 2 * Math.PI;
  if (sweep && dt < 0) dt += 2 * Math.PI;
  const r = Math.max(rx, ry);
  const stepAng = 2 * Math.acos(Math.max(-1, Math.min(1, 1 - tol / r)));
  const n = Math.max(least, Math.min(1000, Math.ceil(Math.abs(dt) / (stepAng || 0.1))));
  for (let i = 1; i <= n; i++) {
    const t = t1 + dt * i / n;
    const ex = rx * Math.cos(t), ey = ry * Math.sin(t);
    out.push([cs * ex - sn * ey + cx, sn * ex + cs * ey + cy]);
  }
  out[out.length - 1] = [p1[0], p1[1]];
}

const ARGS = { M: 2, L: 2, H: 1, V: 1, C: 6, S: 4, Q: 4, T: 2, A: 7 };

// least: every curve gets at least this many pieces.
export function flattenPath(d, tol = 0.05, least = 1) {
  const tok = tokenize(d);
  const paths = [];
  let cur = null, x = 0, y = 0, sx = 0, sy = 0, cmd = null;
  let lastC = null, lastQ = null;  // reflected control points for S and T
  let k = 0;
  const num = () => tok[k++];
  const has = () => k < tok.length && typeof tok[k] === 'number';
  const start = () => { cur = [[x, y]]; paths.push(cur); };
  while (k < tok.length) {
    if (typeof tok[k] === 'string') cmd = tok[k++];
    else if (!cmd) { k++; continue; }
    const rel = cmd === cmd.toLowerCase();
    const C = cmd.toUpperCase();
    if (C === 'Z') {
      if (cur) cur.push([sx, sy]);
      x = sx; y = sy; cur = null; lastC = lastQ = null;
      cmd = null;  // numbers straight after Z are invalid and get skipped
      continue;
    }
    if (!has()) { continue; }
    // too few numbers for this command: the path is broken here, and browsers draw only up to it
    for (let j = 0; j < ARGS[C]; j++) if (typeof tok[k + j] !== 'number') return paths.filter(p => p.length > 1);
    const ox = rel ? x : 0, oy = rel ? y : 0;
    if (C === 'M') {
      x = ox + num(); y = oy + num(); sx = x; sy = y; start();
      cmd = rel ? 'l' : 'L';  // implicit repeats are line-tos
      lastC = lastQ = null;
      continue;
    }
    if (!cur) start();
    const p0 = [x, y];
    if (C === 'L') { x = ox + num(); y = oy + num(); cur.push([x, y]); lastC = lastQ = null; }
    else if (C === 'H') { x = ox + num(); cur.push([x, y]); lastC = lastQ = null; }
    else if (C === 'V') { y = oy + num(); cur.push([x, y]); lastC = lastQ = null; }
    else if (C === 'C') {
      const p1 = [ox + num(), oy + num()], p2 = [ox + num(), oy + num()];
      x = ox + num(); y = oy + num();
      cubic(cur, p0, p1, p2, [x, y], tol, least); lastC = p2; lastQ = null;
    } else if (C === 'S') {
      const p1 = lastC ? [2 * x - lastC[0], 2 * y - lastC[1]] : [x, y];
      const p2 = [ox + num(), oy + num()];
      x = ox + num(); y = oy + num();
      cubic(cur, p0, p1, p2, [x, y], tol, least); lastC = p2; lastQ = null;
    } else if (C === 'Q') {
      const p1 = [ox + num(), oy + num()];
      x = ox + num(); y = oy + num();
      quad(cur, p0, p1, [x, y], tol, least); lastQ = p1; lastC = null;
    } else if (C === 'T') {
      const p1 = lastQ ? [2 * x - lastQ[0], 2 * y - lastQ[1]] : [x, y];
      x = ox + num(); y = oy + num();
      quad(cur, p0, p1, [x, y], tol, least); lastQ = p1; lastC = null;
    } else if (C === 'A') {
      const rx = num(), ry = num(), rot = num(), large = num(), sweep = num();
      x = ox + num(); y = oy + num();
      arc(cur, p0, rx, ry, rot, !!large, !!sweep, [x, y], tol, least); lastC = lastQ = null;
    } else { k++; }
  }
  return paths.filter(p => p.length > 1);
}

// ---------- whole drawings ----------

// items: [{ d, m: { a, b, c, d, e, f }, color }], m = the element's transform to root units.
// The plotter blows a drawing up until it fills the circle, so "fine enough" is measured on the
// drawing itself (1/20000 of its diagonal, about 0.01 mm on paper), not on the page around it, and
// after the transform, whichever way that stretches.
export function flattenItems(items) {
  const pass = (tolOf, least) => {
    const out = [];
    for (const { d, m, color } of items) {
      // squashed flat (scale 0): browsers draw nothing, so no stray dot either
      if (!(Math.abs(m.a * m.d - m.b * m.c) > 1e-12 * (m.a ** 2 + m.b ** 2 + m.c ** 2 + m.d ** 2))) continue;
      for (const s of flattenPath(d, tolOf(Math.max(1e-12, Math.hypot(m.a, m.b, m.c, m.d))), least)) {
        const t = s.map(([x, y]) => [m.a * x + m.c * y + m.e, m.b * x + m.d * y + m.f]);
        if (!t.every(p => Number.isFinite(p[0]) && Number.isFinite(p[1]))) continue;
        t.color = color;
        out.push(t);
      }
    }
    return out;
  };
  const rough = pass(() => Infinity, 8);
  let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
  for (const s of rough) for (const [x, y] of s) {
    x0 = Math.min(x0, x); x1 = Math.max(x1, x); y0 = Math.min(y0, y); y1 = Math.max(y1, y);
  }
  const tol = Math.hypot(x1 - x0, y1 - y0) / 20000;
  return tol > 0 ? pass(k => tol / k, 1) : rough;
}

// A basic shape as a path, so its corners are exact. v(name) = the attribute's value in user units.
export function shapePath(kind, v, points = '') {
  if (kind === 'line') return `M${v('x1')} ${v('y1')}L${v('x2')} ${v('y2')}`;
  if (kind === 'polyline' || kind === 'polygon') return points.trim() ? `M${points}${kind === 'polygon' ? 'Z' : ''}` : '';
  if (kind === 'circle' || kind === 'ellipse') {
    const cx = v('cx'), cy = v('cy'), rx = kind === 'circle' ? v('r') : v('rx'), ry = kind === 'circle' ? v('r') : v('ry');
    if (!(rx > 0 && ry > 0)) return '';
    return `M${cx + rx} ${cy}A${rx} ${ry} 0 0 1 ${cx - rx} ${cy}A${rx} ${ry} 0 0 1 ${cx + rx} ${cy}Z`;
  }
  if (kind === 'rect') {
    const x = v('x'), y = v('y'), w = v('width'), h = v('height');
    if (!(w > 0 && h > 0)) return '';
    const r = [v('rx'), v('ry')], rx = Math.min(r[0] || r[1] || 0, w / 2), ry = Math.min(r[1] || r[0] || 0, h / 2);
    if (!(rx > 0 && ry > 0)) return `M${x} ${y}h${w}v${h}H${x}Z`;
    const a = `A${rx} ${ry} 0 0 1 `;
    return `M${x + rx} ${y}H${x + w - rx}${a}${x + w} ${y + ry}V${y + h - ry}${a}${x + w - rx} ${y + h}H${x + rx}${a}${x} ${y + h - ry}V${y + ry}${a}${x + rx} ${y}Z`;
  }
  return '';
}
