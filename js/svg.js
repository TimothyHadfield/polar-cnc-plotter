// SVG text -> list of strokes (arrays of [x, y] points in the SVG's root units). Each stroke has a
// `.color` (#rrggbb): the element's stroke colour, else its fill, else black.
// Everything is flattened by js/pathflat.js; the browser works out transforms, lengths and colours.
import { flattenItems, shapePath } from './pathflat.js';

const SHAPES = 'path,line,polyline,polygon,rect,circle,ellipse';

// Computed paint ("rgb(255, 0, 0)", "none", "url(#g)") -> "#ff0000", or null when it paints nothing.
export function paintHex(v) {
  const m = /^rgba?\(\s*([\d.]+)[\s,]+([\d.]+)[\s,]+([\d.]+)(?:[\s,/]+([\d.]+%?))?/.exec(v || '');
  if (!m) return null;
  if (m[4] !== undefined && parseFloat(m[4]) === 0) return null;   // fully transparent
  return '#' + [m[1], m[2], m[3]].map(c => Math.round(Math.min(255, +c)).toString(16).padStart(2, '0')).join('');
}
const colorOf = el => { const cs = getComputedStyle(el); return paintHex(cs.stroke) || paintHex(cs.fill) || '#000000'; };
// Hidden by display:none on itself or any group above it (Inkscape's hidden layers).
const hidden = (el, root) => {
  for (let n = el; n && n !== root; n = n.parentElement) if (getComputedStyle(n).display === 'none') return true;
  return false;
};

// Would it show at all? (icons often carry an invisible box, fill and stroke both none)
const paints = v => !!v && v !== 'none' && (paintHex(v) !== null || !v.startsWith('rgb'));
const shows = el => {
  const cs = getComputedStyle(el);
  return cs.visibility === 'visible' && (paints(cs.stroke) || paints(cs.fill));
};
const LIBRARY = 'defs,clipPath,mask,pattern,symbol,marker';

// <use> elements -> copies of what they point at (matplotlib and Cairo write every letter that way).
function expandUses(svg) {
  const NS = 'http://www.w3.org/2000/svg';
  const num = (u, n) => { try { return u[n].baseVal.value; } catch { return 0; } };
  for (let left = 20000; left > 0;) {
    const uses = [...svg.querySelectorAll('use')].filter(u => !u.closest(LIBRARY));
    if (!uses.length) return;
    for (const u of uses) {
      if (left-- <= 0) return;
      const ref = u.getAttribute('href') || u.getAttributeNS('http://www.w3.org/1999/xlink', 'href') || '';
      let target = null;
      try { target = ref.startsWith('#') ? svg.querySelector('#' + CSS.escape(decodeURIComponent(ref.slice(1)))) : null; } catch {}
      // pointing at nothing, or at something it sits in (a loop)
      if (!target || target.contains(u)) { u.remove(); continue; }
      const g = document.createElementNS(NS, 'g');
      for (const at of u.attributes) if (!/^(x|y|width|height|id|href|xlink:href)$/.test(at.name)) g.setAttribute(at.name, at.value);
      g.setAttribute('transform', `${u.getAttribute('transform') || ''} translate(${num(u, 'x')} ${num(u, 'y')})`);
      let copy = target.cloneNode(true);
      if (/^(symbol|svg)$/i.test(target.nodeName)) {
        const box = document.createElementNS(NS, 'svg');
        for (const at of copy.attributes) if (at.name !== 'id') box.setAttribute(at.name, at.value);
        for (const n of ['width', 'height']) if (u.hasAttribute(n)) box.setAttribute(n, u.getAttribute(n));
        box.append(...copy.childNodes);
        copy = box;
      }
      g.append(copy);
      u.replaceWith(g);
    }
  }
}

export function svgToStrokes(text) {
  const doc = new DOMParser().parseFromString(text, 'image/svg+xml');
  if (doc.querySelector('parsererror') || doc.documentElement.nodeName.toLowerCase() !== 'svg') {
    throw new Error('Not a readable SVG file');
  }
  const svg = document.importNode(doc.documentElement, true);
  const host = document.createElement('div');
  host.style.cssText = 'position:fixed;left:-20000px;top:0;width:1000px;height:1000px;opacity:0;pointer-events:none';
  svg.setAttribute('width', '1000');
  svg.setAttribute('height', '1000');
  host.appendChild(svg);
  document.body.appendChild(host);
  try {
    expandUses(svg);
    const els = [...svg.querySelectorAll(SHAPES)].filter(e => !e.closest(LIBRARY) && !hidden(e, svg));
    const seen = els.filter(shows);
    const toRoot = svg.getScreenCTM().inverse();
    const items = [];
    for (const el of seen.length ? seen : els) {
      const ctm = el.getScreenCTM();
      if (!ctm) continue;
      const kind = el.nodeName.toLowerCase();
      const v = n => { try { return el[n].baseVal.value; } catch { return 0; } };
      const d = kind === 'path' ? el.getAttribute('d') || '' : shapePath(kind, v, el.getAttribute('points') || '');
      items.push({ d, m: toRoot.multiply(ctm), color: colorOf(el) });
    }
    const strokes = flattenItems(items);
    return strokes.filter(s => s.length > 1);
  } finally {
    host.remove();
  }
}
