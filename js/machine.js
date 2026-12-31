// The plotter controls: connect over USB (Web Serial), jog, pen, set center, plot / pause / stop.
// Shown only in browsers that can talk to USB serial (Chrome / Edge on a computer), or with ?demo.

import { Grbl, openSerial, pickPort, gcodeLines, resumeLines, resumePoint, RESUME_HEADER, isPause } from './grbl.js';
import { FakeGrbl } from './fakegrbl.js';
import { badAxes, trouble, jogFeed } from './safe.js';
import { setDirection, uprightPen, saveSetting } from './calibrate.js';
import { loadDefaults, saveDefaults, capture, plotterOff, describe } from './defaults.js';
import { home } from './home.js';
import { plannedTimes, estimate, minutesText } from './progress.js';
import { keepAwake } from './awake.js';
import { jobKey, loadResume, saveResume, makeRecord, rebase, rescale, restoreRefs, restorePen, follow, turned, lowest, checkPoint, share } from './resume.js';

const $ = id => document.getElementById(id);

// Pen changes in a job: streamed line index of each M0 -> { n, color } from the `; pen <n>: #rrggbb`
// comment before it. Indexes count lines the way gcodeLines() keeps them.
function penChanges(gcode) {
  const out = new Map();
  let i = -1, pen = null;
  for (const raw of gcode.split(/\r?\n/)) {
    const m = /^\s*;\s*pen (\d+):\s*(#[0-9a-f]{6})/i.exec(raw);
    if (m) pen = { n: +m[1], color: m[2] };
    const line = raw.replace(/\(.*?\)/g, '').replace(/;.*/, '').trim();
    if (!line) continue;
    i++;
    if (isPause(line) && pen) out.set(i, pen);
  }
  return out;
}

export function initMachine({ getJob, getSettings, onPen, api }) {
  const sim = window.plotterSim;   // sim.html: the 3D pretend plotter (js/sim.js) instead of USB
  const demo = !!sim || new URLSearchParams(location.search).has('demo');
  if (!('serial' in navigator) && !demo) return null;
  $('machine').hidden = false;
  $('consoleBox').hidden = false;

  let grbl = null, link = null, poll = 0, step = 1, running = false, paused = false;
  // connecting: Connect is at work. starting: Plot / Resume is getting ready. stopping: Stop is at work
  let connecting = false, starting = false, stopping = false, port = null, resuming = false, settling = false;
  // active: the plot being streamed ({ gcode, lines, from, head, pens, key, cum }); its line i is
  // line from + (i - head) of the whole drawing. resume: where a plot that ended early can pick up
  // (js/resume.js), kept in this browser so it outlasts a reload or a power cut.
  let active = null, resume = loadResume(), handledPause = -1, lastDone = null, lastPen = '';
  let rebaseNext = false;  // the plotter restarted: the next position read is where its counts begin again
  let tracking = false;    // the plotter's counts are the record's: while no plot runs, it follows every move
  let placing = false;     // the pen's zero is being put back after a restart
  // Resume after a loss waits over the last line for the angle to be checked: { key, from, deg }, deg =
  // how far the arrows turned the platter since. The next Resume goes on from there.
  let checked = null;
  let keyOf = { gcode: null, key: '' };   // jobKey() of the drawing on screen, worked out once
  const keyFor = g => { if (keyOf.gcode !== g) keyOf = { gcode: g, key: jobKey(g) }; return keyOf.key; };
  const resumable = () => { const j = getJob(); return resume && j && resume.key === keyFor(j.gcode) ? resume : null; };
  // time the plot has run, pen changes and Pause left out
  let t0 = 0, pausedAt = 0, pausedMs = 0, asked = 0;
  const setPaused = v => {
    if (v && !pausedAt) pausedAt = Date.now();
    if (!v && pausedAt) { pausedMs += Date.now() - pausedAt; pausedAt = 0; }
    paused = v;
  };
  const elapsed = () => Date.now() - t0 - pausedMs - (pausedAt ? Date.now() - pausedAt : 0);
  // The plotter's own settings ($$), read on connect and after every change. While its steps per
  // unit cannot be right (js/safe.js), jogging that axis and plotting are switched off.
  let vals = null;
  let homing = null;     // { stopped } while Home runs (js/home.js)
  // A plotter whose steps or directions are not the defaults (js/defaults.js) is offered them back.
  const off = () => grbl ? plotterOff(loadDefaults(), vals) : [];
  const warn = () => {
    if (!grbl) return '';
    const t = trouble(vals), o = off();
    return t || (o.length ? `Not your defaults: ${o.map(describe).join(', ')}.` : '');
  };
  const panel = document.querySelector('.panel');

  // ---------- messages ----------
  const log = line => {
    const el = $('log');
    el.textContent = (el.textContent + line + '\n').split('\n').slice(-80).join('\n');
    el.scrollTop = el.scrollHeight;
  };
  // (a settings warning stays on screen whenever there is nothing else to say)
  const say = (text, bad = false) => {
    const w = text ? '' : warn();
    $('mMsg').textContent = text || w;
    $('mMsg').classList.toggle('bad', bad || !!w);
  };

  // The computer stays awake from Plot to the end of the plot, Pause included. Every start and end of a
  // plot goes through refresh(). (never over another message; the simulator has no connection to lose)
  const awake = keepAwake(() => { if (!sim && !$('mMsg').textContent) say("This browser can't keep the computer awake. If it sleeps, the plot stops."); });

  // ---------- state shown on screen ----------
  function refresh() {
    awake(running);
    const on = !!grbl;
    $('offline').hidden = on;
    $('live').hidden = !on;
    panel.classList.toggle('connected', on);
    $('run').hidden = !running;
    $('plotRow').hidden = running;
    const busy = running || starting || stopping || placing || connecting || !on || !!homing;
    $('connect').disabled = connecting;
    const bad = on ? badAxes(vals) : [];
    document.querySelectorAll('[data-jog],[data-pen],#setCenter').forEach(b => { b.disabled = busy || bad.includes(b.dataset.jog?.[0]); });
    // Home (the homing switch, Settings): the same button stops it
    const hb = $('home');
    if (hb) {
      hb.hidden = !getSettings().homing;
      hb.textContent = homing ? 'Stop' : 'Home';
      hb.disabled = homing ? homing.stopped || starting && !resuming : busy || bad.includes('X');
    }
    const job = getJob();
    // Resume: an unfinished plot of this drawing (a different drawing keeps its record for later)
    const rec = running ? null : resumable();
    const rb = $('resumePlot');
    rb.hidden = !rec;
    rb.disabled = busy || bad.length > 0;
    if (rec) rb.textContent = `Resume ${share(rec)}%`;
    if ($('resumeQ')) $('resumeQ').hidden = !rec;
    if (!rec && $('resumeHelp')) $('resumeHelp').hidden = true;
    const plot = $('plot');
    plot.disabled = busy || !grbl?.center || !job || bad.length > 0;
    plot.textContent = bad.length ? 'Calibrate first' : !job ? 'Plot' : grbl && !grbl.center ? 'Set center first' : 'Plot';
    $('pause').textContent = paused ? 'Resume' : 'Pause';
    const rd = $('restoreDefaults');
    if (rd) { rd.hidden = !on || !off().length; rd.disabled = busy; }
  }

  function showStatus(s) {
    const state = s.state.split(':')[0];
    $('mState').textContent = state;
    $('mDot').dataset.state = state;
    $('mPos').textContent = grbl?.center ? `r ${s.wpos[0].toFixed(1)} mm · θ ${s.wpos[1].toFixed(1)}°` : 'center not set';
    // a pen change (M0 in the job): hold until the new pen is in, then Resume
    if (running && !paused && active) {
      const i = grbl.programPause();
      if (i >= 0 && i !== handledPause) {
        handledPause = i;
        setPaused(true);
        showPenChange(active.pens.get(toDrawing(i)));
        refresh();
      }
    }
    // after a restart the counts begin again here: an unfinished plot's record follows them
    if (rebaseNext && s.mpos && !connecting) {
      rebaseNext = false;
      tracking = true;
      if (resume) { keep(rebase(resume, s.mpos)); placePen(grbl); }
    }
    if (tracking && s.mpos && resume && !(running && active)
      && s.mpos.some((v, i) => Math.abs(v - resume.mpos[i]) > 1e-6)) keep(follow(resume, s.mpos, grbl?.penZero));
    if (running && active) {
      showProgress();
      // where to pick up if this plot is cut short, saved with every report
      const d = doneLine();
      if (d > 0 && s.mpos && grbl.job && !active.kept) keep(makeRecord(active.key, resumePoint(active.lines, d), active.lines.length, s, vals, lowestPen()));
    }
    const p = grbl?.center ? s.wpos : null;
    const moved = String(p) !== lastPen;
    lastPen = String(p);
    onPen(p);
    // progress shading: redraw when more is drawn, unless onPen just redrew (at most once per report)
    const d = doneLine();
    if (d !== lastDone) { lastDone = d; if (!moved) api?.draw(); }
  }

  function showPenChange(pen) {
    const el = $('mMsg');
    el.classList.remove('bad');
    if (!pen) { el.textContent = 'Paused by the drawing. Resume when ready.'; return; }
    const sw = document.createElement('span');
    sw.className = 'swatch';
    sw.style.background = pen.color;
    el.replaceChildren(`Change to pen ${pen.n} `, sw, ` ${pen.color}, then Resume.`);
  }

  // Streamed line i of the current run -> line of the whole drawing.
  const toDrawing = i => active.from + Math.max(0, i - active.head);
  // While plotting: lines of the drawing before this one are surely on paper. null when not plotting.
  function doneLine() {
    if (!running || !active) return null;
    return grbl?.job ? toDrawing(grbl.drawnLines()) : active.from;
  }
  const keep = rec => { resume = rec; saveResume(rec); };
  // The lowest the pen may go with the lines the plotter already has.
  const lowestPen = () => { const j = grbl?.job || grbl?.lastJob; return j ? lowest(j.lines, grbl.job ? grbl.drawnLines() : j.drawn, j.sent) : Infinity; };
  // A plot ended early: remember where to pick up (a few lines of overlap; redrawing them is harmless).
  // Once per plot: after a restart the last report is about other counts.
  function remember(drawnInRun) {
    if (!active || active.kept) return;
    active.kept = true;
    const drawn = toDrawing(drawnInRun), s = grbl?.status;
    if (drawn > 0 && s?.mpos) resume = makeRecord(active.key, resumePoint(active.lines, drawn), active.lines.length, s, vals, lowestPen());
    else if (drawn > 0 && resume?.key === active.key) resume = { ...resume, from: resumePoint(active.lines, drawn) };
    else if (!(drawn > 0) && active.from === 0 && resume?.key === active.key) resume = null;
    saveResume(resume);
  }
  // After a restart GRBL calls the pen's present height 0. Put the real zero back from the record before
  // anything moves, or "pen up" would leave the pen on the paper. Nothing moves here.
  async function placePen(g) {
    placing = true;
    refresh();
    try { await restorePen(g, resume); }
    catch (e) { if (grbl === g) say(e.message, true); }
    finally { placing = false; refresh(); }
  }
  // Progress bar and time left: by the G-code's planned time, at the pace the plot has really had.
  function showProgress() {
    if (!active) return;
    const { share: sh, left } = estimate(active.cum, active.from, doneLine() ?? active.from, elapsed());
    $('bar').style.width = (sh * 100).toFixed(1) + '%';
    $('runText').textContent = `${Math.floor(sh * 100)}% · ${left < 1 ? 'under a minute' : '~' + minutesText(left)} left`;
  }

  // ---------- connect ----------
  // The only port this browser already knows is opened without the browser's list. If that fails,
  // the next Connect shows the list again (askPort), so a wrong remembered port is never a trap.
  let askPort = false;
  async function connect() {
    if (connecting || grbl) return;              // a double click must not open the port twice
    connecting = true;
    refresh();
    try { await open(); } finally { connecting = false; refresh(); }
  }
  async function open() {
    let picked = null;
    try {
      say('Connecting…');
      if (sim) link = sim.connect();
      else if (demo) link = new FakeGrbl({ lineMs: 16, moveTicks: 1, switchX: -74, holdMs: 150 });   // a homing switch 74 mm right of where the pen starts
      else {
        picked = await pickPort(navigator.serial, !askPort);
        let mine = null;
        mine = await openSerial(picked.port, () => { if (link === mine) lost(); });   // an old link closing late is not this one
        link = mine;
        port = picked.port;
      }
      grbl = new Grbl(link, {
        onStatus: showStatus,
        onLog: log,
        onEvent: (e, msg) => {
          // (at once: the next line from the plotter may already be a report in its new counts)
          if (e === 'reset' && !grbl?.expectReset) { if (running && grbl?.lastJob) remember(grbl.lastJob.drawn); rebaseNext = true; tracking = false; checked = null; }
          if (e === 'reset' && !running && !grbl?.expectReset) { say('The plotter restarted. Set center again.'); refresh(); }
          if (e === 'alarm') {     // it may have lost steps
            if (running && grbl?.lastJob) remember(grbl.lastJob.drawn);
            if (resume) keep({ ...resume, lost: true });
            checked = null;
          }
          if (e === 'alarm') say(`Alarm: ${msg.replace(/^alarm \d+: /, '')}. Unlock with $X in the Settings console.`, true);
          if (e === 'jobStop') stopPlot(msg);
          if (e === 'jobError') { setPaused(true); say(msg, true); refresh(); }
        },
      });
      const g = grbl, gone = () => { if (grbl !== g) throw new Error('The plotter was unplugged.'); };
      await g.ready();
      gone();
      askPort = false;
      rebaseNext = false;
      if (resume && grbl.status?.mpos) keep(rebase(resume, grbl.status.mpos));   // connecting restarted it
      tracking = true;
      await check();
      gone();
      if (resume) await placePen(g);
      gone();
      poll = setInterval(() => grbl?.realtime('?'), 250);
      if (sim?.atCenter?.()) {   // the simulator starts with the pen over the centre: no need to set it by hand
        await grbl.setCenter();
        say(warn() ? '' : 'Center set. Pick a drawing, text or pattern, then Plot.');
      } else say(warn() ? '' : 'Move the pen over the platter center, then Set center.');
      const rec = resumable();
      if (rec && !warn()) say(`Unfinished plot at ${share(rec)}%. ${getSettings().homing ? 'Press Resume.' : 'Set center, then Resume.'}`);
      refresh();
    } catch (e) {
      if (picked?.auto) askPort = true;        // the remembered port did not work out
      if (e.name !== 'NotFoundError') say(e.message.includes('open') ? 'Could not open the port. Is UGS or the Arduino app still connected?' : e.message, true);
      else say('');
      await drop();
    }
  }
  // Read the plotter's settings again (on connect, and after Calibrate or the console changed one).
  async function check() {
    const g = grbl, was = warn();
    checked = null;          // Calibrate or a new setting may have moved the platter
    let v = null;
    try { v = await g.readSettings(); } catch {}
    if (grbl !== g) return;
    vals = v;
    if (resume && v) { const r = rescale(resume, v); if (r !== resume) { resume = r; saveResume(r); } }
    if (v && !running) try { await penDirection(g); } catch (e) { log(e.message); }
    if (grbl !== g) return;
    // the first plotter with believable values sets the defaults (after that only Calibrate does)
    if (v && !loadDefaults() && !badAxes(v).length) {
      saveDefaults(capture(v, getSettings()));
      log('> calibration saved as the defaults');
    }
    // a new warning goes on screen at once; one that is over only leaves if it is still showing
    if (warn() !== was && (warn() || !$('mMsg').textContent || $('mMsg').textContent === was)) say('');
    refresh();
  }
  // Which way the pen motor turns is kept in the plotter (GRBL's direction mask, $3 bit 2) and
  // follows the zFlip setting, so Z+ lifts the pen in everything the app sends. The pretend
  // plotters report no $3 and are left alone.
  async function penDirection(g) {
    const s = getSettings();
    const mask = await setDirection(g, vals[3], 2, s.zFlip !== false);
    if (mask === vals[3]) return;
    vals[3] = mask;
    log(`> $3=${mask} (pen direction)`);
    const fix = uprightPen(s);                 // heights measured while Z+ still lowered the pen
    if (fix) api.setSettings(fix);
  }
  async function drop() {
    clearInterval(poll);
    if (running && grbl?.job) remember(grbl.drawnLines());   // unplugged mid-plot
    active = null; tracking = false; rebaseNext = false; checked = null;
    const l = link, g = grbl;
    grbl = null; link = null; port = null; vals = null; running = false; paused = false;
    if (homing) homing.stopped = true;
    onPen(null);
    g?.close();          // anything still waiting for an answer ends now
    refresh();
    try { await l?.close(); } catch {}
  }
  function lost() {
    if (!grbl) return;
    say(running ? 'The plotter was unplugged mid-plot.' : 'The plotter was unplugged.', true);
    drop();
  }

  // ---------- jog, pen, center ----------
  const run = async p => { try { await p; } catch (e) { say(e.message, true); } };
  document.querySelectorAll('[data-jog]').forEach(b => b.addEventListener('click', () => {
    const s = getSettings();
    let [axis, dir] = [b.dataset.jog[0], b.dataset.jog[1] === '+' ? 1 : -1];
    if (axis === 'Y' && s.flip) dir = -dir;                          // keep ↺ matching the preview
    // never faster than the motor can turn, whatever the plotter's steps per unit are
    let feed;
    try { feed = jogFeed(axis, axis === 'Z' ? 200 : 1000, vals?.[100 + 'XYZ'.indexOf(axis)]); }
    catch (e) { say(e.message, true); return; }
    const mm = dir * step, g = grbl;
    run((async () => {
      // after a power or cable loss the pen may still stand on the drawing: up first
      if (resume?.lost && axis !== 'Z' && g.status?.wpos[2] < s.penUp - 0.001) { await g.send(`G90 G0 Z${s.penUp}`); await g.settle(); }
      await g.send(`$J=G91 G21 ${axis}${mm.toFixed(3)} F${feed}`);
      if (checked && axis === 'Y') checked.deg += mm;
    })());
  }));
  document.querySelectorAll('[data-pen]').forEach(b => b.addEventListener('click', () => {
    const s = getSettings();
    run(grbl.send(`G90 G0 Z${b.dataset.pen === 'up' ? s.penUp : s.penDown}`));
  }));
  $('steps').addEventListener('click', e => {
    const b = e.target.closest('[data-step]');
    if (!b) return;
    step = +b.dataset.step;
    $('steps').querySelectorAll('button').forEach(x => x.classList.toggle('on', x === b));
  });
  // Tim 11-16: "If I click "set center" after the center has been calibrated, automatically move the
  // pen to the center, don't mess with or change any calibration settings. Calibration can only be
  // changed if you re-do calibration." Center known -> just move there. Lost (plotter restarted) and
  // a homing switch is measured -> find it again from the switch. Only with neither is it set here.
  $('setCenter').addEventListener('click', () => run((async () => {
    const s = getSettings(), g = grbl;
    await g.settle();
    if (!grbl.center && s.homing && Number.isFinite(s.homeX) && !(await doHome())) return;
    if (grbl.center) {
      await grbl.goCenter(s.penUp);
      say('Pen moved to the center.');
      refresh();
      return;
    }
    const back = sim?.centerMove?.();   // simulator: lift the pen and carry it to the platter centre first
    if (back) { await grbl.send(`G90 G0 Z${getSettings().penUp}`); await grbl.send(back); }
    await grbl.setCenter();
    say(back ? 'Pen moved to the centre. Center set.' : 'Center set.');
    refresh();
  })()));

  // Home: touch the homing switch twice, then the center is set from where the switch is (homeX,
  // measured once in Calibrate). Pressing it again stops it where it is (jog cancel).
  $('home')?.addEventListener('click', () => {
    if (homing) { homing.stopped = true; grbl?.realtime('\x85'); refresh(); return; }
    doHome();
  });
  // Resolves true when the center was set from the switch.
  async function doHome() {
    if (!grbl || homing) return false;
    const g = grbl, s = getSettings();
    if (!Number.isFinite(s.homeX)) { say('Measure the switch first: Calibrate, Find center.', true); return false; }
    const me = homing = { stopped: false };
    say('Homing…');
    refresh();
    const live = () => {
      if (me.stopped) throw new Error('Stopped.');
      if (grbl !== g) throw new Error('Not connected.');
      return true;
    };
    let ok = false;
    try {
      await home(g, s.homeX, { spu: vals?.[100], accel: vals?.[120], penUp: s.penUp, live });
      ok = grbl === g;
      if (ok) say('Home. Center set.');
    } catch (e) {
      if (grbl === g) say(me.stopped ? 'Stopped.' : e.message, !me.stopped);
    }
    homing = null;
    refresh();
    return ok;
  }

  // Put the plotter's steps and directions back to the defaults (the center stays where it was).
  $('restoreDefaults')?.addEventListener('click', () => run((async () => {
    for (const c of off()) {
      if (c.n === 3) await grbl.send(`$3=${c.to}`);
      else await saveSetting(grbl, c.n, c.to, c.from);
    }
    await check();
    say('Defaults restored.');
  })()));

  // ---------- plot ----------
  // from = 0: the whole drawing. from > 0: pick up a plot that ended early at that line.
  async function plot(from) {
    const job = getJob(), g = grbl;
    if (!job || !g?.center || badAxes(vals).length || running || starting || stopping) return;
    // a jog still moving would refuse the first lines (units, mode, pen up)
    starting = settling = true;
    say('');
    refresh();
    try { await g.settle(); }
    catch (e) { if (grbl === g) say(e.message, true); return; }
    finally { starting = settling = false; refresh(); }
    if (grbl !== g || !g.center) return;
    const all = gcodeLines(job.gcode);
    const lines = from ? resumeLines(all, from, getSettings().penUp) : all;
    const key = keyFor(job.gcode);
    const me = active = { gcode: job.gcode, lines: all, from, head: from ? RESUME_HEADER : 0, pens: penChanges(job.gcode), key, cum: plannedTimes(all, vals) };
    running = true; handledPause = -1; lastDone = null;
    t0 = Date.now(); pausedAt = 0; pausedMs = 0; asked = 0; checked = null; setPaused(false);
    say('');
    refresh();
    grbl.lastJob = null;
    showProgress();
    try {
      const res = await g.stream(lines, () => {
        showProgress();
        // in a background tab the timer that asks for reports nearly stops; the plotter's answers do not
        if (Date.now() - asked > 250) { asked = Date.now(); g.realtime('?'); }
      });
      if (active !== me) return;
      if (resume?.key === key) { resume = null; saveResume(null); }
      say(res.errors.length ? `Done, ${res.errors.length} line(s) skipped.` : `Done in ${minutesText((Date.now() - t0) / 60000)}.`);
    } catch (e) {
      if (active !== me) return;   // unplugged: drop() already tidied up and said so
      if (grbl?.lastJob) remember(grbl.lastJob.drawn);
      if (e.message !== 'Stopped.') say(e.message, true);
    }
    if (active !== me) return;
    running = false; setPaused(false); active = null;
    refresh();
    api?.draw();
  }
  $('plot').addEventListener('click', () => plot(0));
  // Resume: find the carriage again (Home, or the center set by hand), put the platter's zero and
  // the pen's zero back from the record (js/resume.js), then the rest from the interrupted stroke.
  // After a loss the platter may stand at another angle and nothing can measure it: the first press
  // ends pen up over the last line drawn and asks; the next one goes on.
  $('resumePlot').addEventListener('click', async () => {
    const rec = resumable();
    if (!rec || !grbl || resuming || running || starting || stopping) return;
    const s = getSettings(), g = grbl;
    const ok = rec.lost && g.center && checked?.key === rec.key && checked.from === rec.from ? checked : null;
    resuming = starting = true;
    refresh();
    try {
      if (rec.lost && g.penZero === null) await restorePen(g, rec);     // before Home lifts the pen
      if (ok) { /* found and checked already */ }
      else if (s.homing && Number.isFinite(s.homeX)) { if (!await doHome()) return; }
      else if (!grbl.center) { say('Put the pen over the center and press Set center, then Resume.'); return; }
      await g.settle();
      const now = resumable();          // another drawing may have been opened while it was homing
      if (grbl !== g) return;
      if (!now || now.from !== rec.from) { say('The drawing changed. Press Resume again.', true); return; }
      if (ok?.deg) { keep(turned(now, ok.deg)); ok.deg = 0; }     // the arrows put the angle right
      await restoreRefs(g, resume);
      if (now.lost && !ok) {
        const at = checkPoint(gcodeLines(getJob().gcode), now.from);
        await g.send(`G90 G0 Z${s.penUp}`);
        if (at) await g.send(`G90 G0 X${at.x} Y${at.y}`);
        await g.settle();
        if (grbl !== g || !g.center) return;
        checked = { key: now.key, from: now.from, deg: 0 };
        say(resume.pen ? 'Check the angle and pen height before Resume.' : 'Check the angle before Resume.');
        return;
      }
      starting = false;
      plot(now.from);
    } catch (e) { say(e.message, true); }
    finally { if (starting && !settling) starting = false; resuming = false; refresh(); }
  });
  $('pause').addEventListener('click', () => {
    if (!grbl || stopping) return;
    if (paused) { grbl.resume(); setPaused(false); say(''); } else { grbl.pause(); setPaused(true); }
    refresh();
  });
  // Stop: hold, empty GRBL's buffers, lift the pen. why: what to say when the app itself stopped it.
  async function stopPlot(why = '') {
    const g = grbl;
    if (!g || stopping) return;
    stopping = true;
    $('stop').disabled = $('pause').disabled = true;
    try {
      const kept = await g.stop();
      if (!kept && resume) keep({ ...resume, lost: true });
      await g.send(`G90 G0 Z${getSettings().penUp}`);
      say(why || (kept ? 'Stopped. Pen lifted.' : 'Stopped. Position was lost: set center again.'), !!why);
    } catch (e) { if (grbl === g) say(e.message, true); }
    stopping = false;
    $('stop').disabled = $('pause').disabled = false;
    running = false; setPaused(false);
    refresh();
  }
  $('stop').addEventListener('click', () => stopPlot());

  // ---------- console (in Settings) ----------
  $('cmdForm').addEventListener('submit', e => {
    e.preventDefault();
    const text = $('cmd').value.trim();
    if (!text) return;
    if (!grbl) { log('Not connected.'); return; }
    // queued behind a plot it would run when the plot ends, minutes or hours later
    if (running || starting || stopping) { log('Busy: plotting.'); return; }
    log('> ' + text);
    $('cmd').value = '';
    // a setting typed here ($101=…, $RST=…) may be the wrong one: look at them again
    grbl.send(text).then(() => { log('ok'); if (/^\$(\d+|RST)\s*=/i.test(text)) check(); }, () => {});
  });

  $('connect').addEventListener('click', connect);
  // Disconnect never leaves the plotter moving, or the pen down in the middle of a plot
  let leaving = false;
  $('disconnect').addEventListener('click', async () => {
    if (leaving) return;
    leaving = true;
    const g = grbl;
    if (homing) homing.stopped = true;
    if (running || stopping) {
      await stopPlot();
      for (const until = Date.now() + 8000; stopping && Date.now() < until;) await new Promise(r => setTimeout(r, 50));
    } else g?.realtime('\x85');
    leaving = false;
    if (grbl === g) { drop(); say(''); }
  });
  window.addEventListener('beforeunload', e => { if (running) { e.preventDefault(); e.returnValue = ''; } });
  // The page really goes: hold the plotter, or it draws on with what it already has (up to 20 moves) and
  // the record no longer says where it stands. (A crash can't do this; Resume then asks for the angle.)
  window.addEventListener('pagehide', () => {
    if (!grbl) return;
    if (running) {
      grbl.pause();
      setPaused(true);
      if (grbl.job) { remember(grbl.drawnLines()); active.kept = false; }
    } else grbl.realtime('\x85');
  });
  if (!demo) navigator.serial.addEventListener('disconnect', e => { if (e.target === port) lost(); });   // another board's plug is not ours

  refresh();
  return { refresh, getGrbl: () => grbl, say, doneLine, check };
}
