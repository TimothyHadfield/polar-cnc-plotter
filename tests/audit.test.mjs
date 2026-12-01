// The 2026-12-01 audit: each of these failed on the code before it.
import { test, after } from 'node:test';
import assert from 'node:assert/strict';
import * as polar from '../js/polar.js';
import * as flat from '../js/pathflat.js';
import * as safe from '../js/safe.js';
import * as res from '../js/resume.js';
import { pack, unpack } from '../js/handoff.js';
import { Grbl, gcodeLines, resumePoint } from '../js/grbl.js';
import { FakeGrbl } from '../js/fakegrbl.js';

const { DEFAULTS, clipInner, prepare, toGcode } = polar;
const DEG = Math.PI / 180;
const wait = ms => new Promise(r => setTimeout(r, ms));
const until = async (f, ms = 8000) => { for (const t = Date.now() + ms; Date.now() < t; await wait(5)) if (f()) return; throw new Error('timed out'); };
const within = (p, ms = 3000) => Promise.race([p, wait(ms).then(() => { throw new Error('still waiting'); })]);
const fakes = [];
after(() => fakes.forEach(f => f.close()));
async function connect(opts) {
  const fake = new FakeGrbl(opts);
  fakes.push(fake);
  const events = [];
  const g = new Grbl(fake, { onEvent: (...e) => events.push(e) });
  await g.ready();
  return { fake, g, events };
}

// ---------- G-code ----------
// The pen's path from the G-code, by its own arithmetic (nothing from polar.js), sampled finely.
// Also: no letter but numbers, inside the rail's range, pen up on every travel move.
function penPath(gcode, o) {
  let x = 0, y = 0, z = null;
  const out = [];
  for (const l of gcodeLines(gcode)) {
    assert.ok(!/NaN|Infinity|undefined/.test(l), l);
    const w = {};
    for (const [, k, v] of l.matchAll(/([XYZF])(-?[\d.]+)/g)) w[k] = +v;
    const nx = w.X ?? x, ny = w.Y ?? y;
    assert.ok(nx >= 0 && nx <= o.diameter / 2 + 0.001, `out of travel: ${l}`);
    if (l.startsWith('G0') && w.X !== undefined) assert.equal(z, o.penUp, `travel with the pen down: ${l}`);
    if (l.startsWith('G1')) {
      assert.ok(w.F > 0, l);
      const n = Math.max(2, Math.ceil(Math.max(Math.abs(nx - x), Math.abs(ny - y) * DEG * Math.hypot(Math.max(x, nx), o.offset)) / 0.1));
      for (let i = 0; i <= n; i++) {
        const s = x + (nx - x) * i / n, t = (o.flip ? -1 : 1) * (y + (ny - y) * i / n) * DEG;
        out.push([s * Math.cos(t) - o.offset * Math.sin(t), s * Math.sin(t) + o.offset * Math.cos(t)]);
      }
    }
    if (w.Z !== undefined) z = w.Z;
    x = nx; y = ny;
  }
  assert.equal(z, o.penUp, 'ends with the pen up');
  return out;
}
const I = { a: 1, b: 0, c: 0, d: 1, e: 0, f: 0 };
// what js/svg.js did before: page-sized tolerance, divided by the x scale only
const flatten = (items, page) => flat.flattenItems ? flat.flattenItems(items)
  : items.flatMap(({ d, m }) => flat.flattenPath(d, page / 1e4 / Math.hypot(m.a, m.b)).map(s => s.map(([x, y]) => [m.a * x + m.c * y + m.e, m.b * x + m.d * y + m.f])));
const CIRCLE = 'M1 0A1 1 0 0 1 -1 0A1 1 0 0 1 1 0';

for (const [name, d, m, page, r] of [
  ['a 2-unit circle on a 1000-unit page', CIRCLE, I, 1414, 1],
  ['a huge circle on a small page', 'M9e6 0A9e6 9e6 0 0 1 -9e6 0A9e6 9e6 0 0 1 9e6 0', I, 24, 9e6],
  ['nested, stretched and turned transforms', 'M100 0A100 1 0 0 1 -100 0A100 1 0 0 1 100 0', { a: 0.006, b: 0.008, c: -0.8, d: 0.6, e: 300, f: -70 }, 1414, 1],
  ['a unit circle in four curves', 'M1 0C1 .5523 .5523 1 0 1S-1 .5523 -1 0 -.5523 -1 0 -1 1 -.5523 1 0', I, 14140, 1],
]) for (const o of [{ ...DEFAULTS }, { ...DEFAULTS, offset: 4, flip: true }]) {
  test(`svg to pen: ${name}${o.offset ? ', gap and flip' : ''}`, () => {
    const strokes = flatten([{ d, m, color: '#000000' }], page);
    const path = penPath(toGcode(prepare(strokes, o), o).gcode, o);
    const worst = Math.max(...path.map(p => Math.abs(Math.hypot(...p) - 90)));
    assert.ok(worst < 0.15, `pen strayed ${worst.toFixed(3)} mm from the circle`);
  });
}

test('basic shapes keep exact corners', () => {
  const at = o => n => o[n] ?? 0;
  assert.ok(flat.shapePath, 'shapePath');
  assert.deepEqual(flat.flattenPath(flat.shapePath('rect', at({ x: 1, y: 2, width: 10, height: 5 }))), [[[1, 2], [11, 2], [11, 7], [1, 7], [1, 2]]]);
  assert.deepEqual(flat.flattenPath(flat.shapePath('polygon', at({}), '0,0 4,0 4,4')), [[[0, 0], [4, 0], [4, 4], [0, 0]]]);
  const [r] = flat.flattenPath(flat.shapePath('rect', at({ width: 10, height: 6, rx: 2 })), 0.001);
  for (const [x, y] of r) {                                          // rounded: every point is on a side or a corner circle
    const cx = Math.min(Math.max(x, 2), 8), cy = Math.min(Math.max(y, 2), 4);
    assert.ok(Math.abs(Math.hypot(x - cx, y - cy) - 2) < 0.002, `${x},${y}`);
  }
  const [e] = flat.flattenPath(flat.shapePath('ellipse', at({ cx: 5, cy: 5, rx: 4, ry: 2 })), 0.001);
  for (const [x, y] of e) assert.ok(Math.abs(((x - 5) / 4) ** 2 + ((y - 5) / 2) ** 2 - 1) < 0.002);
});

test('a line that starts exactly on the center gap circle is drawn outside it, not inside', () => {
  assert.deepEqual(clipInner([[[5, 0], [-10, 0]]], 5), [[[-5, 0], [-10, 0]]]);
  assert.deepEqual(clipInner([[[10, 0], [5, 0], [0, 0], [-5, 0], [-10, 0]]], 5), [[[10, 0], [5, 0]], [[-5, 0], [-10, 0]]]);
});

test('points that are not numbers never reach the G-code', () => {
  for (const bad of [[Infinity, 0], [NaN, 3], [0, -Infinity]]) {
    const o = { ...DEFAULTS };
    const path = penPath(toGcode(prepare([[[0, 0], [40, 0], [40, 40]], [bad, [1, 1], [2, 2]]], o), o).gcode, o);
    assert.ok(Math.max(...path.map(p => Math.hypot(...p))) > 89, 'the rest still fills the circle');
  }
  assert.throws(() => toGcode([[[1, 1], [2, 2]]], { ...DEFAULTS, speed: NaN }), /not a number/);
});

test('random strokes near, through and around the center: within 0.1 mm, pen up on travel', () => {
  let seed = 11;
  const R = () => (seed = (seed * 1664525 + 1013904223) >>> 0) / 2 ** 32;
  for (let i = 0; i < 400; i++) {
    const o = { ...DEFAULTS, offset: [0, 0.1, 3, -5][i % 4], flip: i % 3 === 0 };
    const c = Math.abs(o.offset) + (R() - 0.3) * 10 ** (-R() * 6), q = R() * 7;
    const at = (x, y) => [x * Math.cos(q) - y * Math.sin(q), x * Math.sin(q) + y * Math.cos(q)];
    const a = at(-R() * 60, c), b = at(R() * 60, c);
    for (const s of clipInner([[a, b]], Math.abs(o.offset) + 1e-6)) {
      for (const p of penPath(toGcode([s], o).gcode, o)) assert.ok(polar.distToSegment(p, a, b) < 0.1);
    }
  }
});

// ---------- saved settings ----------
test('old or damaged saved settings load as something the plotter can run', () => {
  const c = safe.cleanSettings;
  assert.ok(c, 'cleanSettings');
  const old = { diameter: 180, size: 80, speed: 600, penUp: 0, penDown: -2, offset: 1.5, flip: true, center: true, homeX: null, zFlip: false };
  assert.deepEqual(c(old), old);                                     // a good old one is left alone
  assert.deepEqual(c({ speed: 0, diameter: 500, size: '60', penUp: null, offset: 'x', penPress: 9, tol: 0 }), { speed: 50, diameter: 200, size: 60, penPress: 3, tol: 0.01 });
  for (const junk of [null, 'x', 7, [1]]) assert.deepEqual(c(junk), {});
});

test('Simulate keeps a hand move and the shrink', () => {
  const place = { turn: 5, dx: 12, dy: -3, crop: null, scale: 0.9, auto: false };
  assert.deepEqual(unpack(pack([[[0, 0], [1, 1]]], 'x', place)).place, place);
});

// ---------- Resume ----------
test('Resume after a new $101: the platter zero stays on the same spot', () => {
  assert.ok(res.rescale, 'rescale');
  const rec = res.makeRecord('k', 5, 10, { mpos: [10, 100, 0], wpos: [4, 80, 0] }, { 100: 40, 101: 4, 102: 250 });
  const now = res.rescale(rec, { 100: 40, 101: 8, 102: 250 });
  assert.deepEqual(res.offsets(now), [6, 10, 0]);
  const old = { key: 'k', from: 5, total: 10, mpos: [1, 2, 3], wpos: [0, 0, 0], lost: true };   // kept by an older version
  assert.deepEqual(res.offsets(res.rescale(old, { 100: 40, 101: 8, 102: 250 })), [1, 2, 3]);
});
test('stopped at a pen change: Resume asks for the pen again', () => {
  const l = ['a', 'b', 'G0 Z2', 'M0', 'G0 X1 Y1', 'G0 Z0', 'G1 X2 F1'];
  assert.equal(resumePoint(l, 4), 3);
  assert.equal(resumePoint(l, 5), 4);                                // past it: the new pen is in
});

// ---------- streaming ----------
test('a refused pen lift ends the plot: skipping it would drag the pen', async () => {
  const { fake, g, events } = await connect({ failIf: l => l === 'G0 Z2' });
  const job = g.stream(['G21 G90 G93', 'G0 X5 Y5', 'G0 Z0', 'G1 X6 Y6 F9', 'G0 Z2', 'G0 X20 Y90', 'G1 X7 Y7 F9', ...Array(200).fill('G1 X8 Y8 F9')]);
  job.catch(() => {});
  await until(() => events.some(e => /^job/.test(e[0])));
  assert.equal(events.find(e => /^job/.test(e[0]))[0], 'jobStop');
  await g.stop();
  await assert.rejects(job);
  assert.ok(g.lastJob.drawn <= 4, `resumes before the refused line, not at ${g.lastJob.drawn}`);
  assert.ok(fake.received.length < 60);
});
test('lines refused after an alarm do not pause a plot that has already ended', async () => {
  const { fake, g, events } = await connect({ moveTicks: 2 });
  const job = g.stream(Array(100).fill('G1 X1 F9'));
  job.catch(() => {});
  await wait(20);
  g.line('ALARM:1'); g.line('error:9'); g.line('error:9');
  assert.ok(!events.some(e => /^job/.test(e[0])));
  fake.close();
});
test('unplugged: everything still waiting ends', async () => {
  const { fake, g } = await connect();
  fake.write = () => Promise.resolve();
  const p = g.send('G0 X1'), j = g.stream(['G0 X1']), s = g.nextStatus(60000);
  [p, j, s].forEach(x => x.catch(() => {}));
  assert.ok(g.close, 'close');
  g.close();
  for (const x of [p, j, s, g.send('?'), g.nextStatus()]) await assert.rejects(within(x), /Not connected/);
});
test('after an alarm on Stop the pen zero is still put back, so lifting the pen lifts it', async () => {
  const { fake, g } = await connect({ moveTicks: 0 });
  await g.send('G0 Z7'); await g.setPenZero(); await g.setCenter();
  const soft = fake.softReset.bind(fake);
  fake.softReset = () => { soft(); fake.state = 'Alarm'; };
  assert.equal(await g.stop(), false);
  await g.send('G90 G0 Z0');
  assert.equal(fake.pos[2], 7);
});
test('a pen zero typed in the console (G92 Z0) survives Stop', async () => {
  const { fake, g } = await connect({ moveTicks: 0 });
  await g.send('G0 Z4'); await g.send('G92 X0 Y0 Z0'); await g.nextStatus();
  await g.stop();
  await g.send('G90 G0 Z2');
  assert.equal(fake.pos[2], 6);
});

// ---------- the plotter panel, with a pretend page and a pretend port ----------
const els = new Map();
function el(id) {
  if (!els.has(id)) els.set(id, { id, hidden: false, disabled: false, textContent: '', value: '', style: {}, dataset: {}, on: {}, classList: { toggle() {}, remove() {} }, scrollHeight: 0,
    addEventListener(t, f) { this.on[t] = f; }, querySelectorAll: () => [], replaceChildren() {}, click() { return this.on.click?.({ target: this }); } });
  return els.get(id);
}
async function panel(opts = {}) {
  els.clear();
  const serial = {}, ports = [];
  const uno = { name: 'uno', opens: 0, async open() {
    if (this.opened) throw new Error("Failed to execute 'open': already open");
    this.opened = true; this.opens++;
    const fake = this.fake = new FakeGrbl({ bootMs: 60, ...opts }); fakes.push(fake); ports.push(fake);
    fake.settings[100] = '40.000'; fake.settings[101] = '4.444';
    let ctl;
    this.readable = new ReadableStream({ start(c) { ctl = c; } });
    fake.onLine = l => { try { ctl.enqueue(new TextEncoder().encode(l + '\r\n')); } catch {} };
    this.writable = new WritableStream({ write: b => fake.write(String.fromCharCode(...b)) });
  }, async close() { this.opened = false; this.fake.close(); } };
  Object.defineProperty(globalThis, 'navigator', { configurable: true, value: { serial: { getPorts: async () => [uno], requestPort: async () => uno, addEventListener(t, f) { serial[t] = f; } } } });
  globalThis.window = { addEventListener() {} };
  globalThis.location = { search: '' };
  globalThis.document = { getElementById: el, querySelector: () => el('panel'), querySelectorAll: () => [] };
  const settings = { ...DEFAULTS, zFlip: true };
  let gcode = toGcode([Array.from({ length: 300 }, (_, i) => [10 + i / 10, Math.sin(i) * 5])], settings).gcode;
  const { initMachine } = await import('../js/machine.js');
  const m = initMachine({ getJob: () => ({ gcode, minutes: 1 }), getSettings: () => settings, onPen() {}, api: { draw() {}, setSettings() {} } });
  return { m, uno, serial, settings, setGcode: g => { gcode = g; }, ready: async () => { el('connect').click(); await until(() => m.getGrbl()?.status && !el('live').hidden && el('mMsg').textContent !== 'Connecting…'); await wait(50); } };
}

test('panel: double click on Connect opens the port once and stays connected', async () => {
  const p = await panel();
  el('connect').click(); el('connect').click();
  await wait(1500);
  assert.equal(p.uno.opens, 1);
  assert.ok(p.m.getGrbl()?.status, 'connected');
  el('disconnect').click();
});
test('panel: another board unplugged does not drop the plotter; its own does', async () => {
  const p = await panel();
  await p.ready();
  p.serial.disconnect({ target: { open() {} } });
  assert.ok(p.m.getGrbl());
  p.serial.disconnect({ target: p.uno });
  assert.equal(p.m.getGrbl(), null);
});
test('panel: unplugged while homing, then connected again: Home and Plot work again', async () => {
  const p = await panel({ switchX: -5000 });
  Object.assign(p.settings, { homing: true, homeX: -74 });
  await p.ready();
  await p.m.getGrbl().setCenter();
  el('home').click();
  await until(() => p.uno.fake.received.some(l => l.startsWith('$J')));
  p.uno.fake.alive = false;
  p.serial.disconnect({ target: p.uno });
  await wait(300);
  await p.ready();
  assert.equal(el('home').textContent, 'Home');
  assert.equal(el('home').disabled, false);
  el('disconnect').click();
});
test('panel: Plot pressed while a jog is still moving waits for it', async () => {
  const p = await panel({ switchX: -5000 });                          // (with a switch the pretend jogs take real time)
  await p.ready();
  const g = p.m.getGrbl(), fake = p.uno.fake;
  await g.setCenter();
  const exec = fake.write.bind(fake);
  let early = false;
  fake.write = s => { if (/G93/.test(s) && fake.state === 'Jog') early = true; return exec(s); };
  g.send('$J=G91 G21 X10.000 F1000');
  await until(() => fake.state === 'Jog');
  el('plot').click();
  await until(() => fake.received.some(l => /G93/.test(l)) || early);
  assert.equal(early, false, 'real GRBL refuses G-code while a jog moves: the header would be lost');
  el('disconnect').click();
});
test('panel: Disconnect in the middle of a plot stops it and lifts the pen first', async () => {
  const p = await panel({ moveTicks: 2 });
  await p.ready();
  await p.m.getGrbl().setCenter();
  el('plot').click();
  await until(() => p.uno.fake.received.some(l => /^G1/.test(l)));
  el('disconnect').click();
  await until(() => p.m.getGrbl() === null);
  assert.equal(p.uno.fake.received.at(-1), 'G90 G0 Z2');
});
test('panel: Plot stays off until Stop has finished', async () => {
  const p = await panel({ moveTicks: 2 });
  await p.ready();
  await p.m.getGrbl().setCenter();
  el('plot').click();
  await until(() => p.uno.fake.received.some(l => /^G1/.test(l)));
  el('stop').click();
  let early = false;
  await until(() => {
    if (!el('plot').disabled && p.uno.fake.received.at(-1) !== 'G90 G0 Z2') early = true;
    return p.uno.fake.received.at(-1) === 'G90 G0 Z2';
  });
  assert.equal(early, false);
  el('disconnect').click();
});
test('panel: a drawing opened while Resume gets ready is not resumed half way', async () => {
  globalThis.localStorage = (m => ({ getItem: k => m.get(k) ?? null, setItem: (k, v) => m.set(k, v), removeItem: k => m.delete(k) }))(new Map());
  const p = await panel({ switchX: -3 });
  await p.ready();
  const g = p.m.getGrbl();
  await g.setCenter();
  const lines = 300;
  el('plot').click();
  await until(() => p.uno.fake.received.length > 60);
  el('stop').click();
  await until(() => !el('resumePlot').hidden && !el('resumePlot').disabled);
  Object.assign(p.settings, { homing: true, homeX: -74 });
  p.uno.fake.received.length = 0;
  el('resumePlot').click();
  p.setGcode(toGcode([Array.from({ length: lines }, (_, i) => [50 - i / 10, 3])], p.settings).gcode);
  await until(() => /Resume again/.test(el('mMsg').textContent) || p.uno.fake.received.some(l => /^G1/.test(l)), 20000);
  assert.ok(!p.uno.fake.received.some(l => /^G1/.test(l)), 'nothing of the other drawing was run');
  el('disconnect').click();
  delete globalThis.localStorage;
});
