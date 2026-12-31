// The computer is kept awake from Plot to the end of the plot (js/awake.js through js/machine.js).
// The real panel with the app's own pretend plotter (?demo) and a stand-in for the browser's Screen
// Wake Lock that behaves like Chrome's: refused while the page is hidden, let go when it gets hidden.
import { test, afterEach } from 'node:test';
import assert from 'node:assert/strict';
import { DEFAULTS, toGcode } from '../js/polar.js';
import { initMachine } from '../js/machine.js';

const wait = ms => new Promise(r => setTimeout(r, ms));
const until = async (f, what) => { for (const t = Date.now() + 15000; Date.now() < t; await wait(4)) if (f()) return; throw new Error('timed out: ' + what); };
const LINE = "This browser can't keep the computer awake. If it sleeps, the plot stops.";
const open = [];
afterEach(async () => { for (const p of open.splice(0)) { p.el('disconnect').click(); await until(() => !p.m.getGrbl(), 'closing'); } });

// The browser: lock = 'ok' | 'none' (not supported) | 'refused'; delay = ms until it answers
function browser({ lock = 'ok', delay = 0 } = {}) {
  const b = { asked: 0, held: new Set(), visibility: 'visible', on: {} };
  const drop = s => { if (!b.held.delete(s)) return; s.released = true; s.on.release?.(); };
  if (lock !== 'none') b.wakeLock = { async request(type) {
    b.asked++;
    assert.equal(type, 'screen');
    await wait(delay);
    if (lock === 'refused' || b.visibility === 'hidden') throw Object.assign(new Error('not allowed'), { name: 'NotAllowedError' });
    const s = { released: false, on: {}, addEventListener(t, f) { this.on[t] = f; }, async release() { drop(s); } };
    b.held.add(s);
    return s;
  } };
  b.show = v => { b.visibility = v; if (v === 'hidden') [...b.held].forEach(drop); b.on.visibilitychange?.(); };
  b.takeAway = () => [...b.held].forEach(drop);          // Windows or the browser ends it by itself
  return b;
}

async function panel(b, { lines = 400, two = false } = {}) {
  const els = new Map(), store = new Map(), win = {};
  const el = id => {
    if (!els.has(id)) els.set(id, { id, hidden: false, disabled: false, textContent: '', value: '', style: {}, dataset: {}, on: {}, classList: { toggle() {}, remove() {} }, scrollHeight: 0,
      addEventListener(t, f) { this.on[t] = f; }, querySelectorAll: () => [], replaceChildren(...a) { this.textContent = a.map(x => x.textContent ?? x).join(''); }, click() { if (!this.disabled) return this.on.click?.({ target: this }); } });
    return els.get(id);
  };
  Object.defineProperty(globalThis, 'navigator', { configurable: true, value: b.wakeLock ? { wakeLock: b.wakeLock } : {} });
  globalThis.window = { addEventListener(t, f) { win[t] = f; } };
  globalThis.location = { search: '?demo' };
  globalThis.localStorage = { getItem: k => store.get(k) ?? null, setItem: (k, v) => store.set(k, v), removeItem: k => store.delete(k) };
  globalThis.document = { getElementById: el, querySelector: () => el('panel'), querySelectorAll: () => [], createElement: () => ({ style: {} }),
    get visibilityState() { return b.visibility; }, addEventListener(t, f) { b.on[t] = f; } };
  const settings = { ...DEFAULTS, zFlip: true };
  const wave = y => Array.from({ length: lines }, (_, i) => [10 + i / 8, y + Math.sin(i / 3) * 5]);
  const gcode = toGcode(two ? [wave(0), wave(20)] : [wave(0)], settings).gcode;
  const m = initMachine({ getJob: () => ({ gcode, minutes: 1 }), getSettings: () => settings, onPen() {}, api: { draw() {}, setSettings() {} } });
  el('connect').click();
  await until(() => m.getGrbl()?.status && !el('live').hidden && !/Connecting/.test(el('mMsg').textContent), 'connect');
  const g = m.getGrbl();
  open.push({ el, m });
  await g.setCenter();
  await wait(50);
  m.refresh();
  return { el, g, m, b, msg: () => el('mMsg').textContent,
    async plot(more = 8) { const n = g.t.received.length; el('plot').click(); await until(() => g.t.received.length > n + more, 'drawing'); } };
}

test('awake from Plot to the end, asked for once, let go when the drawing is done', async () => {
  const p = await panel(browser(), { lines: 25 });
  assert.equal(p.b.asked, 0, 'not before a plot');
  await p.plot();
  assert.equal(p.b.held.size, 1, 'held while plotting');
  await until(() => /^Done/.test(p.msg()), 'done');
  await wait(20);
  assert.equal(p.b.held.size, 0, 'let go at the end');
  assert.equal(p.b.asked, 1);
});

test('held through Pause, let go by Stop, and asked for again by Resume', async () => {
  const p = await panel(browser());
  await p.plot(80);
  p.el('pause').click();
  await wait(300);
  assert.equal(p.b.held.size, 1, 'a paused plot still needs the connection');
  p.el('stop').click();
  await until(() => /Stopped/.test(p.msg()) && !p.el('resumePlot').disabled, 'stopped');
  await wait(20);
  assert.equal(p.b.held.size, 0, 'let go by Stop');
  p.el('resumePlot').click();
  await until(() => p.g.job, 'resumed');
  await wait(20);
  assert.equal(p.b.held.size, 1, 'held again');
});

test('the page was hidden and comes back: asked for again, but only while a plot runs', async () => {
  const p = await panel(browser());
  await p.plot();
  p.b.show('hidden');
  await wait(20);
  assert.equal(p.b.held.size, 0);
  assert.equal(p.b.asked, 1, 'pointless while hidden');
  assert.notEqual(p.msg(), LINE);
  p.b.show('visible');
  await wait(20);
  assert.equal(p.b.held.size, 1, 'held again');
  p.el('stop').click();
  await until(() => /Stopped/.test(p.msg()), 'stopped');
  p.b.show('hidden'); p.b.show('visible');
  await wait(20);
  assert.equal(p.b.held.size, 0, 'nothing runs any more');
  assert.equal(p.b.asked, 2);
});

test('let go when the plotter is disconnected, and when a refused line ends the plot', async () => {
  const p = await panel(browser());
  await p.plot();
  assert.equal(p.b.held.size, 1);
  p.el('disconnect').click();
  await until(() => !p.m.getGrbl(), 'disconnected');
  await wait(20);
  assert.equal(p.b.held.size, 0, 'disconnected');

  const q = await panel(browser(), { lines: 60, two: true });
  await q.plot();
  assert.equal(q.b.held.size, 1);
  q.g.t.failIf = line => /Z/.test(line);              // the next pen lift is refused: the app stops by itself
  await until(() => q.el('run').hidden && q.msg(), 'ended');
  assert.doesNotMatch(q.msg(), /^Done/);
  await wait(20);
  assert.equal(q.b.held.size, 0, 'ended by an error');
});

test('the answer comes after the plot was stopped: not kept', async () => {
  const p = await panel(browser({ delay: 1500 }));
  await p.plot();
  p.el('stop').click();
  await until(() => /Stopped/.test(p.msg()), 'stopped');
  await wait(1600);
  assert.equal(p.b.asked, 1);
  assert.equal(p.b.held.size, 0);
});

test('hidden and back while the browser is still answering: asked for again, no message', async () => {
  const p = await panel(browser({ delay: 300 }));
  p.el('plot').click();
  await until(() => p.b.asked === 1, 'asked');
  p.b.show('hidden');
  await wait(320);                                        // refused: the page is hidden
  p.b.show('visible');
  await wait(50);
  p.b.show('hidden'); p.b.show('visible');                // and once more within one answer
  await wait(700);
  assert.equal(p.b.held.size, 1);
  assert.equal(p.msg(), '');
});

test('not supported or refused: plots as before, one line says so', async () => {
  for (const lock of ['none', 'refused']) {
    const p = await panel(browser({ lock }), { lines: 25 });
    await p.plot();
    assert.equal(p.msg(), LINE, lock);
    await until(() => /^Done/.test(p.msg()), 'done');
  }
});

test('taken away in the middle of a plot with the page on screen: the line says so', async () => {
  const p = await panel(browser());
  await p.plot();
  assert.equal(p.msg(), '');
  p.b.takeAway();
  await wait(20);
  assert.equal(p.msg(), LINE);
});
