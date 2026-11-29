/* Yanıbaşı — tasarım önerisi: sunum yardımcıları.
   Uygulamaya taşınmaz; yalnızca tekrarlayan çizimleri (ikon, halka, grafik, takvim)
   üretir ve tuvali (yakınlaştırma, gezinme) yönetir. */

const ICONS = {
  home: '<path d="M3.5 10.2 12 3.5l8.5 6.7V19a1.5 1.5 0 0 1-1.5 1.5h-4.5v-6h-5v6H5A1.5 1.5 0 0 1 3.5 19z"/>',
  activity: '<path d="M3 12h3.5l2.5-6.5 5 13 2.5-6.5H21"/>',
  calendar: '<rect x="3.5" y="5" width="17" height="15.5" rx="3"/><path d="M3.5 10h17M8 3v4M16 3v4"/>',
  user: '<circle cx="12" cy="8.5" r="4"/><path d="M4.5 20.5c.6-3.8 3.7-6.5 7.5-6.5s6.9 2.7 7.5 6.5"/>',
  plus: '<path d="M12 5v14M5 12h14"/>',
  chevR: '<path d="m9.5 6 6 6-6 6"/>',
  chevL: '<path d="m14.5 6-6 6 6 6"/>',
  chevD: '<path d="m6 9.5 6 6 6-6"/>',
  arrowR: '<path d="M5 12h14M13 6l6 6-6 6"/>',
  bell: '<path d="M6.5 16.5V11a5.5 5.5 0 0 1 11 0v5.5l1.5 2h-14z"/><path d="M10 21h4"/>',
  bag: '<rect x="4" y="7.5" width="16" height="13" rx="3"/><path d="M9 7.5V6a3 3 0 0 1 6 0v1.5M4 12.5h16"/>',
  alert: '<path d="M10.3 4.3 2.9 17.5A2 2 0 0 0 4.6 20.5h14.8a2 2 0 0 0 1.7-3L13.7 4.3a2 2 0 0 0-3.4 0z"/><path d="M12 9.5v4M12 17h.01"/>',
  file: '<path d="M14 3.5H7.5a2 2 0 0 0-2 2v13a2 2 0 0 0 2 2h9a2 2 0 0 0 2-2V8z"/><path d="M14 3.5V8h4.5M9 13h6M9 16.5h4"/>',
  share: '<circle cx="17.5" cy="5.5" r="2.5"/><circle cx="6.5" cy="12" r="2.5"/><circle cx="17.5" cy="18.5" r="2.5"/><path d="m8.7 10.8 6.6-4M8.7 13.2l6.6 4"/>',
  scale: '<rect x="3.5" y="3.5" width="17" height="17" rx="5"/><path d="M8 10a5 5 0 0 1 8 0M12 10l1.6-2.2"/>',
  gauge: '<path d="M4 15.5a8 8 0 1 1 16 0"/><path d="m12 15.5 3.6-4.2"/><circle cx="12" cy="15.5" r="1.3"/><path d="M4 19.5h16"/>',
  heart: '<path d="M12 19.5s-8-4.6-8-10.2A4.3 4.3 0 0 1 12 7a4.3 4.3 0 0 1 8 2.3c0 5.6-8 10.2-8 10.2z"/>',
  drop: '<path d="M12 3.5s6 6.3 6 10.8a6 6 0 0 1-12 0C6 9.8 12 3.5 12 3.5z"/>',
  clock: '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/>',
  pin: '<path d="M12 20.5s6.5-5.6 6.5-10.5a6.5 6.5 0 0 0-13 0c0 4.9 6.5 10.5 6.5 10.5z"/><circle cx="12" cy="10" r="2.3"/>',
  steth: '<path d="M6 3.5v4.5a4 4 0 0 0 8 0V3.5"/><path d="M10 12v2.5a5 5 0 0 0 10 0V13"/><circle cx="20" cy="11" r="2"/>',
  check: '<path d="m5 12.5 4.5 4.5L19 7.5"/>',
  x: '<path d="M6.5 6.5l11 11M17.5 6.5l-11 11"/>',
  edit: '<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="m13 7 4 4"/>',
  trash: '<path d="M4.5 7h15M9.5 7V4.5h5V7M6.5 7l1 13h9l1-13"/>',
  eye: '<path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z"/><circle cx="12" cy="12" r="3"/>',
  eyeOff: '<path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z"/><circle cx="12" cy="12" r="3"/><path d="M4 4l16 16"/>',
  mail: '<rect x="3" y="5" width="18" height="14" rx="3"/><path d="m4 7.5 8 5.5 8-5.5"/>',
  lock: '<rect x="5" y="10.5" width="14" height="10" rx="3"/><path d="M8.5 10.5V8a3.5 3.5 0 0 1 7 0v2.5"/>',
  info: '<circle cx="12" cy="12" r="8.5"/><path d="M12 11v5M12 8h.01"/>',
  phone: '<path d="M5.5 3.5h3l1.8 4.6-2.2 1.4a11 11 0 0 0 6.4 6.4l1.4-2.2 4.6 1.8v3a2 2 0 0 1-2 2A16.5 16.5 0 0 1 3.5 5.5a2 2 0 0 1 2-2z"/>',
  book: '<path d="M4.5 5.5A2 2 0 0 1 6.5 3.5h13v14h-13a2 2 0 0 0-2 2z"/><path d="M4.5 19.5a2 2 0 0 0 2 2h13v-4M9 8h6"/>',
  help: '<circle cx="12" cy="12" r="8.5"/><path d="M9.6 9.6a2.5 2.5 0 1 1 3.4 2.3c-.6.3-1 .8-1 1.5v.4M12 16.8h.01"/>',
  shield: '<path d="M12 3.5 19 6v5.5c0 4.6-3 7.8-7 9-4-1.2-7-4.4-7-9V6z"/><path d="m9 12 2 2 4-4"/>',
  logout: '<path d="M14.5 4h3a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2h-3"/><path d="m9.5 8-4 4 4 4M5.5 12H15"/>',
  download: '<path d="M12 4v11M7 10.5l5 5 5-5M5 20h14"/>',
  note: '<rect x="5" y="3.5" width="14" height="17" rx="2.5"/><path d="M9 8.5h6M9 12h6M9 15.5h3.5"/>',
  sliders: '<path d="M4 7h9M17 7h3M4 17h3M11 17h9"/><circle cx="15" cy="7" r="2"/><circle cx="9" cy="17" r="2"/>',
  more: '<circle cx="12" cy="5.5" r="1.2"/><circle cx="12" cy="12" r="1.2"/><circle cx="12" cy="18.5" r="1.2"/>',
  duo: '<circle cx="9.5" cy="13.5" r="6"/><circle cx="17.5" cy="7.5" r="3"/>',
  refresh: '<path d="M19.5 12a7.5 7.5 0 1 1-2.2-5.3"/><path d="M19.5 4.5v4h-4"/>',
  cloudOff: '<path d="M8 18.5H7a4 4 0 0 1-.6-8M10 6.2A5.5 5.5 0 0 1 17.4 10H18a3.5 3.5 0 0 1 2.3 6.1"/><path d="M3.5 3.5l17 17"/>',
  list: '<path d="M9 6.5h11M9 12h11M9 17.5h11M4.5 6.5h.01M4.5 12h.01M4.5 17.5h.01"/>',
  calPlus: '<rect x="3.5" y="5" width="17" height="15.5" rx="3"/><path d="M3.5 10h17M8 3v4M16 3v4M12 13v5M9.5 15.5h5"/>',
  sun: '<circle cx="12" cy="12" r="4"/><path d="M12 2.5v2M12 19.5v2M2.5 12h2M19.5 12h2M5.3 5.3l1.4 1.4M17.3 17.3l1.4 1.4M5.3 18.7l1.4-1.4M17.3 6.7l1.4-1.4"/>',
  key: '<circle cx="8" cy="14.5" r="4"/><path d="m11 11.5 8.5-8.5M16 6l2.5 2.5"/>',
  baby: '<circle cx="12" cy="12" r="8.5"/><path d="M9 14.5a3.5 3.5 0 0 0 6 0"/><path d="M9.3 10h.01M14.7 10h.01"/>',
  sprout: '<path d="M12 20.5V11"/><path d="M12 11C12 7 9 4.5 5 4.5c0 4 3 6.5 7 6.5zM12 13.5c0-3.3 2.5-5.5 6-5.5 0 3.3-2.5 5.5-6 5.5z"/>',
  search: '<circle cx="11" cy="11" r="6.5"/><path d="m20 20-4.2-4.2"/>',
};

const STATUS_ICONS = `
  <svg viewBox="0 0 16 16"><path d="M1 12h2v2H1zM5 9h2v5H5zM9 6h2v8H9zM13 3h2v11h-2z"/></svg>
  <svg viewBox="0 0 16 16"><path d="M8 13.5 1 6.2a10 10 0 0 1 14 0z"/></svg>
  <svg viewBox="0 0 24 16" style="width:24px"><rect x="1" y="3" width="19" height="10" rx="3" fill="none" stroke="currentColor" stroke-width="1.4"/><rect x="3" y="5" width="13" height="6" rx="1.6"/><path d="M21.5 6.5v3"/><rect x="21" y="6" width="1.5" height="4" rx=".75"/></svg>`;

function ic(name, cls = '') {
  return `<svg class="ic ${cls}" viewBox="0 0 24 24" aria-hidden="true">${ICONS[name] || ''}</svg>`;
}

/* data-ic="name" olan her öğeye ikon bas */
function paintIcons(root = document) {
  root.querySelectorAll('[data-ic]').forEach(el => {
    el.outerHTML = ic(el.dataset.ic, el.className || '');
  });
}

/* Durum çubuğu ve alt gezinme */
function paintChrome() {
  document.querySelectorAll('.sb').forEach(el => {
    el.innerHTML = `<span class="num">9:41</span><span class="sb-i">${STATUS_ICONS}</span>`;
  });
  const TABS = [['home', 'home', 'Ana sayfa'], ['takip', 'activity', 'Takip'], ['arac', 'grid', 'Araçlar'], ['randevu', 'calendar', 'Randevular'], ['profil', 'user', 'Profil']];
  document.querySelectorAll('nav.tabs').forEach(el => {
    const on = el.dataset.on;
    el.innerHTML = TABS.map(([k, i, l]) =>
      `<button class="tab ${k === on ? 'on' : ''}"><span class="pill">${ic(i)}</span>${l}</button>`).join('');
  });
}

/* Gebelik halkası: 40 hafta = 40 çentik */
function paintRings() {
  document.querySelectorAll('[data-ring]').forEach(el => {
    const week = +el.dataset.ring, size = +(el.dataset.size || 220);
    const c = size / 2, rO = c - 4, len = +(el.dataset.len || 14);
    let s = `<svg width="${size}" height="${size}" viewBox="0 0 ${size} ${size}" aria-hidden="true">`;
    for (let i = 0; i < 40; i++) {
      const a = (-90 + i * 9) * Math.PI / 180;
      const isNow = i === week - 1, past = i < week - 1;
      const l = isNow ? len + 8 : len;
      const r1 = rO, r2 = rO - l;
      const col = isNow ? 'var(--kil)' : past ? 'var(--cam)' : 'rgba(29,38,36,.16)';
      const w = isNow ? 4 : 3;
      s += `<line x1="${c + r1 * Math.cos(a)}" y1="${c + r1 * Math.sin(a)}" x2="${c + r2 * Math.cos(a)}" y2="${c + r2 * Math.sin(a)}" stroke="${col}" stroke-width="${w}" stroke-linecap="round"/>`;
    }
    s += '</svg>';
    el.insertAdjacentHTML('afterbegin', s);
  });
}

/* Kilo grafiği — tek renk çizgi; değerler renklendirilmez, yorumlanmaz */
const WEIGHT = [[12, 57.8], [14, 58.3], [16, 59.0], [18, 59.9], [20, 61.0], [22, 62.4], [23, 63.3], [24, 64.2]];
function paintCharts() {
  document.querySelectorAll('[data-chart]').forEach(el => {
    const W = +(el.dataset.w || 280), H = +(el.dataset.h || 150);
    const pl = 30, pr = 12, pt = 14, pb = 22;
    const x0 = 12, x1 = 24, y0 = 56, y1 = 66;
    const X = w => pl + (w - x0) / (x1 - x0) * (W - pl - pr);
    const Y = v => pt + (1 - (v - y0) / (y1 - y0)) * (H - pt - pb);
    let s = `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" aria-label="Kilo grafiği" font-family="DM Sans, sans-serif">`;
    [56, 58, 60, 62, 64, 66].forEach(v => {
      s += `<line x1="${pl}" x2="${W - pr}" y1="${Y(v)}" y2="${Y(v)}" stroke="#ECE7DF" stroke-width="1"/>`;
      s += `<text x="${pl - 8}" y="${Y(v) + 4}" font-size="10" fill="#68716D" text-anchor="end">${v}</text>`;
    });
    [12, 16, 20, 24].forEach(w => s += `<text x="${X(w)}" y="${H - 6}" font-size="10" fill="#68716D" text-anchor="middle">${w}. hf</text>`);
    const pts = WEIGHT.map(([w, v]) => `${X(w)},${Y(v)}`);
    s += `<polygon points="${X(12)},${Y(56)} ${pts.join(' ')} ${X(24)},${Y(56)}" fill="#2F5D50" opacity=".07"/>`;
    s += `<polyline points="${pts.join(' ')}" fill="none" stroke="#2F5D50" stroke-width="2.2" stroke-linejoin="round" stroke-linecap="round"/>`;
    WEIGHT.forEach(([w, v], i) => {
      const last = i === WEIGHT.length - 1;
      s += `<circle cx="${X(w)}" cy="${Y(v)}" r="${last ? 5 : 3}" fill="${last ? '#2F5D50' : '#FFFFFF'}" stroke="#2F5D50" stroke-width="2"/>`;
    });
    const lx = X(24), ly = Y(64.2);
    s += `<line x1="${lx}" x2="${lx}" y1="${ly + 7}" y2="${Y(56)}" stroke="#2F5D50" stroke-width="1" stroke-dasharray="2 3"/>`;
    s += `<rect x="${lx - 46}" y="${ly - 30}" width="44" height="22" rx="8" fill="#1D2624"/><text x="${lx - 24}" y="${ly - 15}" font-size="11" font-weight="600" fill="#FFFFFF" text-anchor="middle">64,2</text>`;
    s += '</svg>';
    el.innerHTML = s;
  });
  document.querySelectorAll('[data-spark]').forEach(el => {
    const W = 96, H = 36;
    const X = w => 2 + (w - 12) / 12 * (W - 8), Y = v => 4 + (1 - (v - 57.5) / 7) * (H - 8);
    const pts = WEIGHT.map(([w, v]) => `${X(w)},${Y(v)}`).join(' ');
    el.innerHTML = `<svg width="${W}" height="${H}" aria-hidden="true"><polyline points="${pts}" fill="none" stroke="#1D2624" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="${X(24)}" cy="${Y(64.2)}" r="3.2" fill="#1D2624"/></svg>`;
  });
}

/* 40 haftalık takvim ızgarası */
const APPT_WEEKS = [9, 13, 19, 22, 25, 27];
function paintWeekGrids() {
  document.querySelectorAll('[data-weeks]').forEach(el => {
    const [a, b] = el.dataset.weeks.split('-').map(Number), now = +(el.dataset.now || 24);
    let s = '';
    for (let w = a; w <= b; w++) {
      const cls = w < now ? 'past' : w === now ? 'now' : w === 40 ? 'due' : '';
      s += `<div class="wk ${cls}">${w}${APPT_WEEKS.includes(w) ? '<i class="ap"></i>' : ''}</div>`;
    }
    el.innerHTML = s;
  });
}

/* Kenar çubuğu ve yakınlaştırma */
function paintSidebar() {
  const side = document.querySelector('.sidebar');
  let html = '';
  document.querySelectorAll('.section').forEach(sec => {
    html += `<h6>${sec.dataset.title}</h6>`;
    sec.querySelectorAll('.frame, .board').forEach(f => {
      if (!f.id) return;
      const n = f.querySelector('figcaption b')?.textContent || '';
      const t = f.dataset.name || f.querySelector('figcaption .nm')?.textContent || f.id;
      html += `<a href="#${f.id}"><span class="n">${n}</span>${t}</a>`;
    });
  });
  side.innerHTML = html;
}

function setupZoom() {
  const inner = document.querySelector('.canvas-inner');
  const label = document.querySelector('.tb-zoom');
  const steps = [.4, .5, .6, .7, .8, .9, 1, 1.15, 1.3];
  let i = steps.indexOf(+(localStorage.getItem('yb-zoom') || .8));
  if (i < 0) i = 4;
  const apply = () => {
    inner.style.setProperty('--zoom', steps[i]);
    label.textContent = Math.round(steps[i] * 100) + '%';
    localStorage.setItem('yb-zoom', steps[i]);
  };
  document.querySelector('[data-zoom="-"]').onclick = () => { i = Math.max(0, i - 1); apply(); };
  document.querySelector('[data-zoom="+"]').onclick = () => { i = Math.min(steps.length - 1, i + 1); apply(); };
  document.querySelector('[data-zoom="1"]').onclick = () => { i = 6; apply(); };
  const notesBtn = document.querySelector('[data-notes]');
  notesBtn.onclick = () => {
    document.body.classList.toggle('notes-off');
    notesBtn.classList.toggle('on', !document.body.classList.contains('notes-off'));
  };
  apply();
}

/* Küçük etkileşimler: onay kutuları, çipler, bölümlü kontroller tıklanabilir */
function setupToys() {
  document.addEventListener('click', e => {
    const cb = e.target.closest('[data-toggle]');
    if (cb) {
      const box = cb.querySelector('.cb') || cb;
      box.classList.toggle('on');
      box.innerHTML = box.classList.contains('on') ? ic('check') : '';
      cb.classList.toggle('done', box.classList.contains('on'));
    }
    const chip = e.target.closest('.chips[data-single] .chip, .seg > *');
    if (chip) {
      [...chip.parentElement.children].forEach(c => c.classList.remove('on'));
      chip.classList.add('on');
    }
    const sw = e.target.closest('.sw');
    if (sw) sw.classList.toggle('on');
  });
}

document.addEventListener('DOMContentLoaded', () => {
  paintIcons();
  paintChrome();
  paintRings();
  paintCharts();
  paintWeekGrids();
  paintSidebar();
  setupZoom();
  setupToys();
  document.querySelectorAll('.cb.on').forEach(b => b.innerHTML = ic('check'));
});

/* ===================== v1.1 — Araçlar ===================== */
Object.assign(ICONS, {
  grid: '<rect x="4" y="4" width="7" height="7" rx="2"/><rect x="13" y="4" width="7" height="7" rx="2"/><rect x="4" y="13" width="7" height="7" rx="2"/><rect x="13" y="13" width="7" height="7" rx="2"/>',
  stopwatch: '<circle cx="12" cy="13.5" r="7"/><path d="M12 13.5V10M9.5 3h5M12 3v3.5M18.5 7l1.5-1.5"/>',
  foot: '<path d="M8.5 21c-2 0-3.2-1.6-3-3.6.3-3 1.3-5 1.3-8C6.8 6.5 8 4 10.3 4c2.4 0 3.2 2.3 3 5-.2 3.2-1.3 4.7-1.3 7.3 0 2.6-1.2 4.7-3.5 4.7z"/><circle cx="16" cy="5" r="1.3"/><circle cx="18.3" cy="8" r="1.1"/><circle cx="19" cy="11.3" r="1"/>',
  wind: '<path d="M3 9h11a3 3 0 1 0-3-3M3 15h15a3 3 0 1 1-3 3M3 12h7"/>',
  glass: '<path d="M6 4h12l-1.5 15.2a1.5 1.5 0 0 1-1.5 1.3H9a1.5 1.5 0 0 1-1.5-1.3z"/><path d="M6.8 10h10.4"/>',
  pill: '<rect x="3" y="8" width="18" height="8" rx="4"/><path d="M12 8v8"/>',
  listCheck: '<path d="M10.5 6.5h9.5M10.5 12h9.5M10.5 17.5h9.5"/><path d="m4 6.5 1.5 1.5L8 5.5M4 12l1.5 1.5L8 11M4 17.5l1.5 1.5L8 16.5"/>',
  userPlus: '<circle cx="9.5" cy="8.5" r="4"/><path d="M2.5 20.5c.6-3.8 3.4-6.5 7-6.5 1.4 0 2.7.4 3.8 1.1M18 14v6M15 17h6"/>',
  link: '<path d="M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1"/><path d="M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1"/>',
  moon: '<path d="M19.5 14.5A8 8 0 0 1 9.5 4.5a8 8 0 1 0 10 10z"/>',
  play: '<path d="M8 5.5v13l10.5-6.5z"/>',
  pause: '<path d="M8.5 5.5v13M15.5 5.5v13"/>',
  undo: '<path d="M9 7 4.5 11.5 9 16"/><path d="M4.5 11.5H15a4.5 4.5 0 0 1 0 9h-2"/>',
});

const fmt = s => { s = Math.max(0, Math.round(s)); return Math.floor(s / 60) + ':' + String(s % 60).padStart(2, '0'); };
const BASE = new Date(2026, 10, 29, 9, 41, 0); // tuvaldeki saat 9:41
const clockAt = off => { const d = new Date(BASE.getTime() + off * 1000); return d.getHours() + ':' + String(d.getMinutes()).padStart(2, '0'); };

/* Kasılma zamanlayıcı: başlat/bitir, liste, özet. Sayılar yorumlanmaz. */
function setupContraction(root) {
  const t0 = Date.now() / 1000;
  let items = [[-1630, 48], [-1230, 55], [-830, 50], [-420, 58]].map(([s, d]) => ({ s: t0 + s, d }));
  let running = t0 - 38;
  const $ = k => root.querySelector('[data-k="' + k + '"]');
  function render() {
    const now = Date.now() / 1000;
    const starts = items.map(i => i.s).concat(running ? [running] : []);
    const ints = starts.slice(1).map((s, i) => s - starts[i]);
    $('count').textContent = items.length;
    $('avgDur').textContent = items.length ? fmt(items.reduce((a, i) => a + i.d, 0) / items.length) : '–';
    $('avgInt').textContent = ints.length ? fmt(ints.reduce((a, b) => a + b, 0) / ints.length) : '–';
    $('btn').classList.toggle('run', !!running);
    $('btnTime').textContent = running ? fmt(now - running) : '';
    $('btnTime').style.display = running ? '' : 'none';
    $('btnLabel').textContent = running ? 'Kasılma bitti' : 'Kasılma başladı';
    $('btnSub').textContent = running ? 'bitince dokun' : (items.length ? 'son süre ' + fmt(items[items.length - 1].d) : 'başlayınca dokun');
    const all = items.map((it, i) => Object.assign({}, it, { n: i + 1 })).concat(running ? [{ s: running, d: null, n: items.length + 1 }] : []);
    let html = '';
    all.slice().reverse().forEach(it => {
      const prev = it.n > 1 ? all[it.n - 2] : null;
      html += '<div class="tl-item' + (it.d === null ? ' live' : '') + '"><span class="tl-dot"></span>' +
        '<div class="tl-main"><div class="a">' + it.n + '. kasılma</div><div class="b num">' + clockAt(it.s - t0) +
        (prev ? ' <span class="dot-sep"></span> öncekinden ' + fmt(it.s - prev.s) + ' sonra' : '') + '</div></div>' +
        '<span class="val">' + (it.d === null ? '<span class="live-tag">sürüyor</span>' : fmt(it.d)) + '</span></div>';
    });
    $('list').innerHTML = html;
    $('empty').style.display = all.length ? 'none' : '';
    $('summary').style.display = all.length ? '' : 'none';
    $('listwrap').style.display = all.length ? '' : 'none';
  }
  $('btn').onclick = () => {
    const now = Date.now() / 1000;
    if (running) { items.push({ s: running, d: now - running }); running = null; } else running = now;
    render();
  };
  $('reset').onclick = () => { items = []; running = null; render(); };
  render(); setInterval(render, 500);
}

/* Tekme sayacı */
function setupKicks(root) {
  const t0 = Date.now() / 1000;
  let kicks = [0, 70, 160, 260, 330, 480, 560, 700, 820, 905, 1010, 1122].map(x => t0 - 1122 + x);
  const $ = k => root.querySelector('[data-k="' + k + '"]');
  function render() {
    const now = Date.now() / 1000;
    $('count').textContent = kicks.length;
    $('time').textContent = kicks.length ? fmt(now - kicks[0]) : '–';
    $('last').textContent = kicks.length ? 'Son tekme ' + fmt(now - kicks[kicks.length - 1]) + ' önce' : 'İlk tekmede süre başlar';
    const span = kicks.length ? Math.max(now - kicks[0], 60) : 60;
    $('strip').innerHTML = kicks.map(k => '<i style="left:' + ((k - kicks[0]) / span * 100) + '%"></i>').join('') + '<b style="left:100%"></b>';
  }
  $('kick').onclick = () => { kicks.push(Date.now() / 1000); const b = $('kick'); b.classList.remove('pop'); void b.offsetWidth; b.classList.add('pop'); render(); };
  $('undo').onclick = () => { kicks.pop(); render(); };
  $('reset').onclick = () => { kicks = []; render(); };
  render(); setInterval(render, 500);
}

/* Nefes: 4 sn al, 4 sn tut, 6 sn ver */
function setupBreathing(root) {
  const P = [['Nefes al', 4], ['Tut', 4], ['Nefes ver', 6]];
  const q = k => root.querySelector('[data-k="' + k + '"]');
  const circle = q('circle'), text = q('text'), count = q('count'), btn = q('btn'), cyc = q('cycle');
  const segs = root.querySelectorAll('[data-k="seg"] i');
  const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;
  let start = performance.now(), on = true;
  const ease = x => .5 - Math.cos(Math.PI * x) / 2;
  function frame(t) {
    if (on) {
      const el = (t - start) / 1000, n = Math.floor(el / 14), p = el % 14;
      let ph = 0, acc = 0;
      while (p >= acc + P[ph][1]) { acc += P[ph][1]; ph++; }
      const f = (p - acc) / P[ph][1];
      const sc = ph === 0 ? .56 + .44 * ease(f) : ph === 1 ? 1 : 1 - .44 * ease(f);
      circle.style.transform = 'scale(' + (reduce ? 1 : sc) + ')';
      text.textContent = P[ph][0];
      count.textContent = Math.ceil(P[ph][1] - (p - acc));
      segs.forEach((s, i) => s.style.setProperty('--f', i < ph ? 1 : i === ph ? f : 0));
      cyc.textContent = (n + 1) + '. tur';
    }
    requestAnimationFrame(frame);
  }
  btn.onclick = () => {
    on = !on;
    if (on) start = performance.now();
    else {
      circle.style.transform = 'scale(.56)'; text.textContent = 'Hazır olduğunda'; count.textContent = 'başla';
      segs.forEach(s => s.style.setProperty('--f', 0)); cyc.textContent = '';
    }
    btn.innerHTML = on ? ic('pause', 's20') + 'Durdur' : ic('play', 's20') + 'Başla';
  };
  requestAnimationFrame(frame);
}

/* Su bardakları */
function setupWater(root) {
  let n = 5; const goal = 8;
  const render = () => {
    root.querySelector('[data-k="glasses"]').innerHTML = Array.from({ length: goal }, (_, i) =>
      '<span class="glass' + (i < n ? ' on' : '') + '">' + ic('glass', 's20') + '</span>').join('');
    root.querySelector('[data-k="n"]').textContent = n;
  };
  root.querySelector('[data-k="add"]').onclick = () => { n = Math.min(goal, n + 1); render(); };
  root.querySelector('[data-k="sub"]').onclick = () => { n = Math.max(0, n - 1); render(); };
  render();
}

document.addEventListener('DOMContentLoaded', () => {
  document.querySelectorAll('[data-ctr]').forEach(setupContraction);
  document.querySelectorAll('[data-kick]').forEach(setupKicks);
  document.querySelectorAll('[data-breath]').forEach(setupBreathing);
  document.querySelectorAll('[data-water]').forEach(setupWater);
});

/* v1.2: sarı tonu adayları */
document.addEventListener('click', e => {
  const o = e.target.closest('.yb-opt');
  if (!o) return;
  document.documentElement.style.setProperty('--bal', o.dataset.bal);
  document.querySelectorAll('.yb-opt').forEach(x => x.classList.toggle('on', x === o));
});

/* Tek ekran modu: index.html?frame=f-ana → yalnızca o çerçeve, %100 (ekran görüntüsü için) */
(function () {
  const id = new URLSearchParams(location.search).get('frame');
  if (!id) return;
  document.documentElement.classList.add('solo');
  document.addEventListener('DOMContentLoaded', () => {
    document.querySelectorAll('.section').forEach(sec => {
      const keep = sec.querySelector('#' + CSS.escape(id));
      if (!keep) { sec.remove(); return; }
      sec.querySelector('.section-head')?.remove();
      sec.querySelectorAll('.frame, .board').forEach(f => { if (f !== keep) f.remove(); });
    });
    document.querySelector('.canvas-inner').style.setProperty('--zoom', 1);
  });
})();
