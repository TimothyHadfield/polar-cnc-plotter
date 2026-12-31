// What the app does when a plot is cut short: power or cable lost, the plotter restarted, the page
// closed or crashed, the tab asleep. Plus a quick Pause / Resume and the console during a plot.
// The real panel (js/machine.js) with a pretend page, a pretend port and the pretend plotter. The
// pretend machine keeps where it REALLY is (`uno.real()`) while every new connection counts from 0.
// 2026-12-31 review: every test here failed on the code before it, unless its name says "guard".
import { test, after, afterEach } from 'node:test';
import assert from 'node:assert/strict';
import { DEFAULTS, toGcode } from '../js/polar.js';
import { gcodeLines, Grbl } from '../js/grbl.js';
import { FakeGrbl } from '../js/fakegrbl.js';
import { initMachine } from '../js/machine.js';

const wait = ms => new Promise(r => setTimeout(r, ms));
const until = async (f, what = 'timed out', ms = 15000) => { for (const t = Date.now() + ms; Date.now() < t; await wait(4)) if (f()) return; throw new Error(what); };
const near = (a, b, eps, what = '') => assert.ok(Math.abs(a - b) <= eps, `${what} ${a} is not ${b} (±${eps})`);
const fakes = [];
let panels = [];
afterEach(() => { for (const p of panels) p.leave(); panels = []; });
after(() => fakes.forEach(f => f.close()));

// heights as Calibrate saves them: pen up is 0, the paper 2 mm below
const HEIGHTS = { penUp: 0, penDown: -2 };
const LIFT = 2;
const SWITCH = -74;                       // the homing switch, real mm from the platter center
const wave = (n = 300) => Array.from({ length: n }, (_, i) => [10 + i / 5, Math.sin(i / 3) * 5]);
const strokes = n => Array.from({ length: n }, (_, k) => [[20 + k % 40, 0], [20 + k % 40, 6]]);

function panel({ drawing = [wave()], homing = true, settings: more = {}, fakeOpts = {} } = {}) {
  const els = new Map(), win = {}, store = new Map(), gone = [];
  const el = (id, data = {}) => {
    if (!els.has(id)) els.set(id, { id, hidden: false, disabled: false, textContent: '', value: '', style: {}, dataset: data, on: {}, classList: { toggle() {}, remove() {} }, scrollHeight: 0,
      addEventListener(t, f) { this.on[t] = f; }, querySelectorAll: () => [], replaceChildren(...a) { this.textContent = a.map(x => x.textContent ?? x).join(''); }, click() { if (!this.disabled) return this.on.click?.({ target: this }); } });
    return els.get(id);
  };
  const jogs = ['X-', 'X+', 'Y-', 'Y+', 'Z-', 'Z+'].map(j => el('jog' + j, { jog: j }));
  const pens = ['up', 'down'].map(d => el('pen' + d, { pen: d }));
  const uno = { name: 'uno', base: [0, 0, 0], moves: [], opens: 0,
    real() { return this.base.map((b, i) => b + (this.fake?.pos[i] ?? 0)); },
    async open() {
      if (this.opened) throw new Error("Failed to execute 'open': already open");
      this.base = this.real();                      // the motors stay; the counts begin again at 0
      this.opened = true; this.opens++;
      const fake = this.fake = new FakeGrbl({ bootMs: 20, jogSpeed: 8, switchX: homing ? SWITCH - this.base[0] : null, ...fakeOpts });
      fakes.push(fake);
      fake.settings[100] = '40.000'; fake.settings[101] = '4.444'; fake.settings[102] = '250.000'; fake.true0 = 40;
      const exec = fake.exec.bind(fake), n = this.opens;
      fake.exec = line => {
        const from = this.real(), r = exec(line), to = fake.timed ? fake.timed.to.map((v, i) => v + this.base[i]) : this.real();
        this.moves.push({ n, line, from, to });
        return r;
      };
      let ctl;
      this.readable = new ReadableStream({ start(c) { ctl = c; } });
      fake.onLine = l => { try { ctl.enqueue(new TextEncoder().encode(l + '\r\n')); } catch {} };
      this.writable = new WritableStream({ write: b => fake.write(String.fromCharCode(...b)) });
    },
    async close() { this.opened = false; if (!this.runsOn) this.fake.close(); } };
  Object.defineProperty(globalThis, 'navigator', { configurable: true, value: { serial: { getPorts: async () => [uno], requestPort: async () => uno, addEventListener(t, f) { win['serial:' + t] = f; } } } });
  globalThis.window = { addEventListener(t, f) { win[t] = f; } };
  globalThis.location = { search: '' };
  globalThis.localStorage = { getItem: k => store.get(k) ?? null, setItem: (k, v) => store.set(k, v), removeItem: k => store.delete(k) };
  globalThis.document = { getElementById: id => el(id), querySelector: () => el('panel'), createElement: () => ({ style: {} }),
    querySelectorAll: q => [...(q.includes('data-jog') ? jogs : []), ...(q.includes('data-pen') ? pens : [])] };
  const settings = { ...DEFAULTS, zFlip: true, ...HEIGHTS, homing, homeX: homing ? SWITCH : null, ...more };
  let gcode = toGcode(drawing, settings).gcode;
  const start = () => initMachine({ getJob: () => ({ gcode, minutes: 1 }), getSettings: () => settings, onPen() {}, api: { draw() {}, setSettings() {} } });
  const p = {
    el, uno, win, settings, m: start(), rec: () => JSON.parse(store.get('polar-plotter-resume') || 'null'),
    get g() { return p.m.getGrbl(); },
    msg: () => el('mMsg').textContent,
    setGcode(v) { gcode = v; },
    // a new page: only the browser's storage is left (the old one's timers end with the test)
    reload() { const old = win['serial:disconnect']; gone.push(() => { const s = globalThis.localStorage; globalThis.localStorage = undefined; old({ target: uno }); globalThis.localStorage = s; }); p.m = start(); },
    async connect() { await until(() => !uno.opened, 'port closed'); el('connect').click(); await until(() => p.g?.status && !el('live').hidden && !/Connecting/.test(p.msg()) && !el('connect').disabled, 'connect'); await wait(60); },
    // the power goes with the pen on the paper, right after a report (a real one is at most 0.25 s old)
    async powerLoss() {
      const f = uno.fake, report = f.report.bind(f);
      let off = false;
      f.report = () => { if (off) return; report(); if (uno.real()[2] === -2) { off = true; f.tick = () => {}; } };
      await until(() => off && f.pos.every((v, i) => Math.abs(v - p.g.status.mpos[i]) < 0.002), 'a report with the pen down');
      p.unplug();
    },
    unplug() { uno.fake.close(); win['serial:disconnect']({ target: uno }); },
    // plot until the pen has really drawn `n` moves and `when()` holds
    async draw(n = 60, when = () => true) {
      el('plot').click();
      await until(() => uno.moves.filter(m => /^G1/.test(m.line)).length >= n && when() && p.rec(), 'drawing');
    },
    leave() { try { uno.fake?.close(); p.unplug(); } catch {} gone.splice(0).forEach(f => f()); },
  };
  panels.push(p);
  return p;
}
// moves across the platter while the pen is lower than `z` (real height)
const drags = (moves, z) => moves.filter(m => !/^G1/.test(m.line) && !/G92/.test(m.line) && (Math.abs(m.to[0] - m.from[0]) > 1e-6 || Math.abs(m.to[1] - m.from[1]) > 1e-6) && m.from[2] < z - 1e-6);
const drawn = moves => moves.filter(m => /^G1/.test(m.line));
const question = (p, orElse) => until(() => /before Resume/.test(p.msg()) || orElse(), 'the question')
  .catch(e => { throw new Error(`${e.message}: "${p.msg()}" ${p.uno.fake.state} at ${p.uno.real()}, switch ${p.uno.fake.switchX}: ${p.uno.moves.slice(-8).map(m => m.line).join(' | ')}`); });
const readyToPlot = async p => { await p.connect(); await p.g.setCenter(); await wait(300); p.m.refresh(); };   // the pen is at pen up, over the center, 0,0,0

// ---------- power or cable lost ----------
test('power lost in the middle of a line: Resume lifts the pen first, asks, then draws on where it was', async () => {
  const p = panel({ fakeOpts: { moveTicks: 1 } });
  await readyToPlot(p);
  await p.draw(80);
  await p.powerLoss();
  const stop = p.uno.real();
  near(stop[2], -2, 1e-9, 'the pen is on the paper');
  await p.connect();
  const before = p.uno.moves.length;
  p.el('resumePlot').click();
  await question(p, () => drawn(p.uno.moves.slice(before)).length);
  const travel = p.uno.moves.slice(before);
  assert.deepEqual(drags(travel, stop[2] + LIFT).map(m => m.line), [], 'dragged across the drawing');
  assert.equal(p.msg(), 'Check the angle before Resume.');
  assert.equal(drawn(travel).length, 0, 'waits for the answer');
  // it waits pen up over a spot that is already drawn, away from the center, so the angle shows
  const at = p.uno.real();
  near(at[2], 0, 1e-6, 'pen height');
  assert.ok(drawn(p.uno.moves.slice(0, before)).some(m => Math.abs(m.to[0] - at[0]) < 1.5 && Math.abs(m.to[1] - at[1]) < 0.01), `over the last line, not at ${at}`);
  await wait(300);
  const go = p.uno.moves.length;
  assert.equal(p.el('resumePlot').disabled, false);
  p.el('resumePlot').click();
  await until(() => drawn(p.uno.moves.slice(go)).length > 40, 'the rest');
  const rest = p.uno.moves.slice(go);
  assert.ok(!rest.some(m => /\$J/.test(m.line)), 'not homed a second time');
  assert.deepEqual(drags(rest, 0).map(m => m.line), []);
  // same G-code line, same real place (the wave crosses each place once); homing here is good to about 1 mm
  const want = gcodeLines(toGcode([wave()], p.settings).gcode).filter(l => /^G1/.test(l));
  for (const m of drawn(rest)) {
    const w = Object.fromEntries([...m.line.matchAll(/([XY])(-?[\d.]+)/g)].map(a => [a[1], +a[2]]));
    assert.ok(want.includes(m.line));
    if ('Y' in w) near(m.to[1], w.Y, 0.01, 'platter angle');
    if ('X' in w) near(m.to[0], w.X, 1.5, 'carriage');
    near(m.to[2], -2, 1e-6, 'pen on the paper, no deeper');
  }
});

test('no homing switch: after a power loss Pen up lifts the pen, and a jog lifts it before it moves', async () => {
  for (const first of ['pen', 'jog']) {
    const p = panel({ homing: false, fakeOpts: { moveTicks: 1 } });
    await readyToPlot(p);
    await p.draw(60);
    await p.powerLoss();
    const stop = p.uno.real();
    near(stop[2], -2, 1e-9);
    await p.connect();
    const before = p.uno.moves.length;
    if (first === 'pen') {
      p.el('penup').click();
      await wait(200);
      near(p.uno.real()[2], 0, 1e-6, 'pen lifted');
    }
    p.el('jogX-').click();
    await until(() => p.uno.moves.slice(before).some(m => /\$J.*X/.test(m.line)), 'the jog');
    assert.deepEqual(drags(p.uno.moves.slice(before), 0).map(m => m.line), [], first);
    p.leave();
  }
});

test('a new plot after a power loss does not push the pen below the paper', async () => {
  const p = panel({ homing: false, fakeOpts: { moveTicks: 1 } });
  await readyToPlot(p);
  await p.draw(60);
  await p.powerLoss();
  await p.connect();
  await p.g.setCenter();
  await wait(300);
  p.m.refresh();
  const before = p.uno.moves.length;
  p.el('plot').click();
  await until(() => drawn(p.uno.moves.slice(before)).length > 5, 'the new plot');
  near(Math.min(...p.uno.moves.slice(before).map(m => m.to[2])), -2, 1e-6, 'lowest pen height');
});

test('the pen went down after the last report: it is still lifted before any travel, and the app asks about its height', async () => {
  const p = panel({ drawing: strokes(300), fakeOpts: { moveTicks: 1 } });
  await readyToPlot(p);
  await p.draw(20);
  // the reports stop while the last one says "pen up"; the pen goes down before the power is lost
  const report = p.uno.fake.report.bind(p.uno.fake);
  let deaf = false;
  p.uno.fake.report = () => { if (!deaf) { report(); if (p.uno.fake.pos[2] - p.uno.fake.wco[2] === 0) deaf = true; } };
  await until(() => deaf && p.g.status.wpos[2] === 0 && p.uno.real()[2] === -2, 'pen up, then down');
  p.unplug();
  near(p.uno.real()[2], -2, 1e-9);
  await p.connect();
  const before = p.uno.moves.length;
  p.el('resumePlot').click();
  await question(p, () => drawn(p.uno.moves.slice(before)).length);
  assert.deepEqual(drags(p.uno.moves.slice(before), 0).map(m => m.line), []);
  assert.equal(p.msg(), 'Check the angle and pen height before Resume.');
});

test('the platter was turned while the power was off: turning it back with the arrows before Resume counts', async () => {
  const p = panel({ fakeOpts: { moveTicks: 1 } });
  await readyToPlot(p);
  await p.draw(80);
  await p.powerLoss();
  p.uno.fake.pos[1] += 10;                              // by hand
  await p.connect();
  p.el('resumePlot').click();
  await question(p, () => p.g?.job);
  assert.equal(p.msg(), 'Check the angle before Resume.');
  await wait(300);
  for (let i = 0; i < 10; i++) { p.el('jogY-').click(); await wait(30); }        // 10 clicks of 1 degree
  const go = p.uno.moves.length;
  p.el('resumePlot').click();
  await until(() => drawn(p.uno.moves.slice(go)).length > 20, 'the rest');
  for (const m of drawn(p.uno.moves.slice(go))) { const y = /Y(-?[\d.]+)/.exec(m.line); if (y) near(m.to[1], +y[1], 0.02, 'platter angle'); }
});

test('the plotter restarts while connected: the pen zero comes back, and Resume asks', async () => {
  const p = panel({ fakeOpts: { moveTicks: 1 } });
  await readyToPlot(p);
  await p.draw(80);
  const f = p.uno.fake;
  p.uno.base = p.uno.real();                            // the board browns out: counts and offsets gone
  f.pos = [0, 0, 0]; f.wco = [0, 0, 0]; f.buf = ''; f.moving = 0; f.state = 'Idle'; f.switchX = SWITCH - p.uno.base[0];
  f.emit("Grbl 1.1h ['$' for help]"); f.report();       // the banner and a report arrive together
  await until(() => !p.el('resumePlot').hidden && !p.el('resumePlot').disabled, 'Resume offered');
  await wait(300);
  const before = p.uno.moves.length;
  p.el('resumePlot').click();
  await question(p, () => drawn(p.uno.moves.slice(before)).length);
  assert.deepEqual(drags(p.uno.moves.slice(before), 0).map(m => m.line), []);
  assert.equal(p.msg(), 'Check the angle before Resume.');
  near(p.uno.real()[2], 0, 1e-6, 'pen height');
});

test('Stop, turn the platter with the arrows, Disconnect, Connect, Resume: nothing is turned or in the air', async () => {
  const p = panel({ fakeOpts: { moveTicks: 1 } });
  await readyToPlot(p);
  await p.draw(80);
  p.el('stop').click();
  await until(() => /Stopped/.test(p.msg()), 'stopped');
  for (let i = 0; i < 5; i++) { p.el('jogY+').click(); await wait(20); }
  await wait(400);
  p.el('disconnect').click();
  await until(() => !p.g, 'disconnected');
  await p.connect();
  p.el('resumePlot').click();
  await question(p, () => p.g?.job);
  near(p.uno.real()[2], 0, 1e-6, 'pen up height');
  await wait(300);
  const go = p.uno.moves.length;
  if (!p.g.job) p.el('resumePlot').click();
  await until(() => drawn(p.uno.moves.slice(go)).length > 20, 'the rest');
  for (const m of drawn(p.uno.moves.slice(go))) {
    near(m.to[2], -2, 1e-6, 'pen on the paper');
    const y = /Y(-?[\d.]+)/.exec(m.line);
    if (y) near(m.to[1], +y[1], 0.02, 'platter angle');
  }
});

test('guard: Stop, then Resume without any loss goes straight on, no question', async () => {
  const p = panel({ homing: false, fakeOpts: { moveTicks: 1 } });
  await readyToPlot(p);
  await p.draw(80);
  p.el('stop').click();
  await until(() => /Stopped/.test(p.msg()) && !p.el('resumePlot').disabled, 'stopped');
  const go = p.uno.moves.length;
  p.el('resumePlot').click();
  await until(() => drawn(p.uno.moves.slice(go)).length > 20, 'the rest');
  assert.deepEqual(drags(p.uno.moves.slice(go), 0).map(m => m.line), []);
});

// ---------- page closed, tab asleep ----------
test('closing the page in the middle of a plot holds the plotter; the next page asks before Resume', async () => {
  const p = panel({ fakeOpts: { moveTicks: 1, holdMs: 100 } });
  await readyToPlot(p);
  await p.draw(80);
  assert.ok(p.win.pagehide, 'nothing happens when the page closes');
  p.win.pagehide({});
  await wait(60);
  const n = p.uno.moves.length;
  await wait(500);
  assert.equal(p.uno.moves.length, n, 'moves went on after the page closed');
  const stop = p.uno.real();
  p.uno.fake.close(); p.uno.opened = false;
  p.reload();
  await p.connect();
  p.el('resumePlot').click();
  await question(p, () => p.g?.job);
  assert.equal(p.msg(), 'Check the angle before Resume.');
  assert.deepEqual(drags(p.uno.moves.slice(n), stop[2] + LIFT).map(m => m.line), []);
});

test('a crashed page: the plotter ran on, so the next page asks before Resume', async () => {
  const p = panel({ fakeOpts: { moveTicks: 1 } });
  await readyToPlot(p);
  await p.draw(80);
  const old = p.uno.fake;
  old.onLine = () => {};                                // nobody listens, it empties its buffer
  await until(() => old.state === 'Idle' && !old.buf, 'ran on');
  p.uno.opened = false; old.close();
  p.reload();
  await p.connect();
  const before = p.uno.moves.length;
  p.el('resumePlot').click();
  await question(p, () => p.g?.job);
  assert.equal(p.msg(), 'Check the angle before Resume.');
  assert.deepEqual(drags(p.uno.moves.slice(before), 0).map(m => m.line), []);
});

test('a tab in the background (its timers sleep): where the plot is stays up to date', async () => {
  const real = globalThis.setInterval;
  globalThis.setInterval = (f, ms, ...a) => real(f, ms === 250 ? 1e8 : ms, ...a);
  try {
    const p = panel({ fakeOpts: { moveTicks: 1 } });
    await readyToPlot(p);
    await p.g.nextStatus();
    p.el('plot').click();
    await until(() => drawn(p.uno.moves).length > 100, 'drawing');
    const rec = p.rec();
    assert.ok(rec, 'nothing to resume from');
    assert.ok(rec.from > 40, `the record is at line ${rec.from}`);
  } finally { globalThis.setInterval = real; }
});

// ---------- Pause, console ----------
test('Pause, then Resume before the motors have stopped: the plot goes on', async () => {
  const p = panel({ fakeOpts: { moveTicks: 1, holdMs: 400 } });
  await readyToPlot(p);
  await p.draw(40);
  p.el('pause').click();
  await wait(150);
  p.el('pause').click();
  const n = p.uno.moves.length;
  await wait(1200);
  assert.ok(p.uno.moves.length > n + 5, `${p.uno.moves.length - n} lines in 1.2 s, state ${p.uno.fake.state}`);
  assert.equal(p.el('pause').textContent, 'Pause');
  // Pause pressed again meanwhile wins
  p.el('pause').click(); await wait(20); p.el('pause').click(); await wait(20); p.el('pause').click();
  await wait(700);
  const m = p.uno.moves.length;
  await wait(400);
  assert.equal(p.uno.moves.length, m, 'paused is paused');
  assert.equal(p.el('pause').textContent, 'Resume');
});

test('a quick Pause and Resume just before a pen change does not skip the pen change', async () => {
  const fake = new FakeGrbl({ moveTicks: 8, lineMs: 5, holdMs: 200 });
  fakes.push(fake);
  const g = new Grbl(fake);
  await g.ready();
  const lines = [...Array(6).fill(0).map((_, i) => `G1 X${i + 1} F9`), 'M0', ...Array(6).fill(0).map((_, i) => `G1 X${i + 9} F9`)];
  const job = g.stream(lines);
  job.catch(() => {});
  await until(() => fake.received.length >= 3, 'under way');
  g.pause();
  await wait(50);
  g.resume();
  for (const t = Date.now() + 200; Date.now() < t; await wait(20)) { await g.nextStatus(); assert.equal(g.programPause(), -1, 'not at the pen change yet'); }
  await until(() => fake.received.includes('M0'), 'the pen change was never reached');
  await wait(400);
  await g.nextStatus();
  assert.equal(fake.received.at(-1), 'M0', 'the pen change was skipped');
  assert.equal(g.programPause(), 6);
  g.resume();
  await job;
});

test('a command typed in the console during a plot is refused, not kept for later', async () => {
  const p = panel({ fakeOpts: { moveTicks: 1 } });
  await readyToPlot(p);
  await p.draw(20);
  p.el('cmd').value = 'G0 X50';
  p.el('cmdForm').on.submit({ preventDefault() {} });
  assert.ok(!p.g.queue.some(c => c.text === 'G0 X50'), 'waits to run when the plot ends');
  assert.match(p.el('log').textContent, /Busy: plotting\./);
});
