// Keeps the computer awake while a plot runs (the browser's Screen Wake Lock): asleep, the USB
// connection is cut and the plot stops with the pen down.
// It can't prevent: a closed lid, Sleep chosen by hand, or sleep while this tab is hidden or the window
// minimized (the browser lets go then; it is asked again when the page is back). On battery, Windows
// or the browser may refuse it or end it.
//
// keepAwake(onFail) -> want(on): true while a plot runs, paused or not. onFail() at most once per plot.

export function keepAwake(onFail) {
  // again: the page was hidden or shown while the browser was still answering
  let on = false, lock = null, asking = false, again = false, told = false;
  const hidden = () => document.visibilityState === 'hidden';
  const fail = () => { if (on && !told && !hidden()) { told = true; onFail(); } };
  async function ask() {
    if (!on || lock || asking || hidden()) return;
    asking = true;
    try {
      const got = lock = await navigator.wakeLock.request('screen');
      got.addEventListener('release', () => { if (lock === got) { lock = null; fail(); } });
    } catch { if (!again) fail(); }
    asking = false;
    if (!on) letGo();              // the plot ended while the browser was answering
    if (again) { again = false; ask(); }
  }
  function letGo() {
    const l = lock;
    lock = null;
    l?.release().catch(() => {});
  }
  const can = !!navigator.wakeLock;
  if (can) document.addEventListener('visibilitychange', () => { again = asking; ask(); });
  return want => {
    if (want === on) return;
    on = want;
    if (!on) { told = false; letGo(); } else if (can) ask(); else fail();
  };
}
