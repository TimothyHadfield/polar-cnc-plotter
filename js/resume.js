// Resume after a stop, an unplugged cable or a power cut. While a plot runs, the last line GRBL
// surely drew is kept in this browser (keyed to the drawing's G-code), with where the plotter's
// work zero was: work = machine position − offset. Resume puts that offset back.
//
// There is no sensor on the platter. After a restart GRBL counts from zero wherever the motors
// stand, so the app assumes they stood still: the first position read after the restart is where
// the plotter last was. The carriage can be found again (Home, or Set center by eye); the platter
// angle and the pen height can only come back this way, and both can be wrong: the platter turned by
// hand, or a plotter that kept its power drew the moves it still held after the last report. So a
// record that went through a restart is `lost`, and Resume then
// 1. puts the pen's zero back BEFORE anything moves, taking the lowest height the pen can be at
//    (`low`: too high draws nothing, too low drags the pen across the drawing),
// 2. waits, pen up, over the last line drawn (checkPoint) for the user to check the angle.
// While no plot runs, the record follows every move (follow), so it always says where the motors are.

export const RESUME_KEY = 'polar-plotter-resume';

// Short fingerprint of a drawing's G-code (FNV-1a), so a record only resumes the same drawing.
export function jobKey(gcode) {
  let h = 0x811c9dc5;
  for (let i = 0; i < gcode.length; i++) { h ^= gcode.charCodeAt(i); h = Math.imul(h, 0x01000193); }
  return (h >>> 0).toString(16) + ':' + gcode.length;
}

// The pretend plotters (simulator, ?demo) keep their own record, apart from the real plotter's.
const slot = () => {
  const q = globalThis.location ? new URLSearchParams(location.search) : null;
  return RESUME_KEY + (globalThis.plotterSim ? '-sim' : q?.has('demo') ? '-demo' : '');
};
export function loadResume(store = globalThis.localStorage) {
  try { return JSON.parse(store.getItem(slot()) || 'null'); } catch { return null; }
}
export function saveResume(rec, store = globalThis.localStorage) {
  try { if (rec) store.setItem(slot(), JSON.stringify(rec)); else store.removeItem(slot()); } catch {}
}

// A record: { key, from, total, wpos, mpos, lost }. wpos and mpos were read at the same moment, so
// mpos − wpos is the work offset (center X, platter zero Y, pen zero Z) in the plotter's counts.
// `low`: kept when the pen may have gone lower than wpos says by the time the plotter stopped.
export function makeRecord(key, from, total, status, vals, low = Infinity) {
  const spu = stepsOf(vals);
  return { key, from, total, wpos: status.wpos.slice(0, 3), mpos: status.mpos.slice(0, 3), lost: false, ...(spu && { spu }), ...(low < status.wpos[2] && { low }) };
}

// Lowest pen height in lines a..b-1 (the ones sent but maybe not drawn yet). Infinity: none moves the pen.
export function lowest(lines, a, b) {
  let z = Infinity;
  for (const l of lines.slice(Math.max(0, a), b)) { const m = /Z\s*(-?[\d.]+)/i.exec(l); if (m) z = Math.min(z, +m[1]); }
  return z;
}

// No plot is running and the plotter moved (jog, Home, pen up): same offset, new position. penZero:
// the pen's zero in the plotter's counts when it is known (Calibrate may have measured it again).
export function follow(rec, mpos, penZero = null) {
  const o = offsets(rec), { low, ...r } = rec;
  if (penZero !== null && Math.abs(penZero - o[2]) > 0.002) { o[2] = penZero; delete r.pen; }
  return { ...r, mpos: mpos.slice(0, 3), wpos: mpos.slice(0, 3).map((m, i) => m - o[i]) };
}

// The platter's zero moves by `deg` (the user turned the platter with the arrows to put the angle right).
export const turned = (rec, deg) => ({ ...rec, wpos: [rec.wpos[0], rec.wpos[1] - deg, rec.wpos[2]] });

// Where to wait for the angle to be checked: the last spot drawn before line `from`, at least `min` mm
// from the center (nearer, a wrong angle hardly shows). Without one, the farthest out; null: nothing drawn.
export function checkPoint(lines, from, min = 10) {
  let x = 0, y = 0, best = null;
  for (const l of lines.slice(0, from)) {
    const w = {};
    for (const [, k, v] of l.toUpperCase().matchAll(/([XY])\s*(-?[\d.]+)/g)) w[k] = +v;
    x = w.X ?? x; y = w.Y ?? y;
    if (/^G0*1(?!\d)/i.test(l) && ('X' in w || 'Y' in w) && (!best || x >= min || x >= best.x)) best = { x, y };
  }
  return best;
}

const stepsOf = vals => { const s = [100, 101, 102].map(n => vals?.[n]); return s.every(v => v > 0) ? s : null; };
// Positions are counted in steps: after a new $100-$102 (Calibrate, Restore defaults) the same spots
// read differently, so the record's positions follow. The same record when nothing changed.
export function rescale(rec, vals) {
  const spu = stepsOf(vals);
  if (!spu || rec.spu?.every((v, i) => v === spu[i])) return rec;
  if (!rec.spu) return { ...rec, spu };          // a record from before this was kept
  const k = a => a.map((v, i) => v * rec.spu[i] / spu[i]);
  return { ...rec, wpos: k(rec.wpos), mpos: k(rec.mpos), spu, ...('low' in rec && { low: rec.low * rec.spu[2] / spu[2] }) };
}

// The plotter restarted (power cut, reconnect): its counts start again at `mpos`, where the
// motors stopped. Same offset relative to the machine, now in the new counts. `pen`: its height is
// taken as `low`, not as reported, so the user is asked to check that too.
export function rebase(rec, mpos) {
  const { low, ...r } = rec, wpos = rec.wpos.slice(0, 3);
  if (low !== undefined) { wpos[2] = low; r.pen = true; }
  return { ...r, mpos: mpos.slice(0, 3), wpos, lost: true };
}

// The work offset to put back: machine position of work zero, per axis.
export const offsets = rec => rec.mpos.map((m, i) => m - rec.wpos[i]);

// Share of the drawing already done, for the button ("Resume 45%").
export const share = rec => Math.floor(rec.from / rec.total * 100);

// Before resuming: the carriage's center has been found again (Home, or Set center, or it was
// kept through a Stop); put the platter's zero and the pen's zero back from the record. (A pen zero
// the plotter already has is newer: put back at Connect, kept through Stop, or measured since.)
export async function restoreRefs(grbl, rec) {
  if (!grbl.center) throw new Error('Put the pen over the center and press Set center, then Resume.');
  const off = offsets(rec);
  grbl.center = [grbl.center[0], off[1]];
  grbl.penZero ??= off[2];
  await grbl.restoreCenter();
}

// After a restart, before anything moves: only the pen's zero, so that "pen up" lifts the pen.
export async function restorePen(grbl, rec) {
  grbl.penZero ??= offsets(rec)[2];
  await grbl.restoreCenter();
  await grbl.nextStatus();        // from here on the reported pen height is the real one
}
