/* rates.js: tiered rental pricing shared by the customer pages.
   Each camera has three per-day rates:
     day_rate     → 1–3 days
     rate_4_6     → 4–6 days
     rate_7_plus  → 7+ days
   The rate for the rental length applies to every day (5 days × the 4–6 day rate).
   Works with database rows (day_rate, rate_4_6, rate_7_plus) or page objects (day, mid, long). */
(function () {
  const num = v => (v === null || v === undefined || v === '' ? 0 : +v) || 0;
  function tiers(c) {
    const d = num(c.day ?? c.day_rate);
    const m = num(c.mid ?? c.rate_4_6) || d;
    const w = num(c.week ?? c.week_rate);
    const l = num(c.long ?? c.rate_7_plus) || (w ? Math.round(w / 7) : m);
    return { d, m, l };
  }
  const perDay = (c, n) => { const t = tiers(c); return n >= 7 ? t.l : n >= 4 ? t.m : t.d; };
  const total = (c, n) => perDay(c, n) * n;
  const tierName = n => (n >= 7 ? '7+ days' : n >= 4 ? '4–6 days' : '1–3 days');
  const fmt = n => Math.round(n).toLocaleString('en-US');

  const CSS = `.ya-rates{display:grid;grid-template-columns:repeat(3,1fr);border:2px solid #e3a6bf;border-radius:999px;padding:8px 10px;background:#fff;color:#c0628a;text-align:center;line-height:1.05}
.ya-rates>div{padding:2px 4px;border-radius:999px;transition:background .2s,color .2s}
.ya-rates b{font:700 20px Inter,system-ui,sans-serif;letter-spacing:-.01em}
.ya-rates b small{font-size:11px;font-weight:500;margin-left:1px}
.ya-rates span{display:block;font:700 11px Inter,system-ui,sans-serif;letter-spacing:.06em;text-transform:uppercase;margin-top:3px}
.ya-rates>div.on{background:#c0628a;color:#fff}
.ya-rates.sm b{font-size:15px}.ya-rates.sm span{font-size:9px}.ya-rates.sm{padding:6px 6px;border-width:1.5px}`;
  function css() {
    if (document.getElementById('ya-rates-css')) return;
    const s = document.createElement('style'); s.id = 'ya-rates-css'; s.textContent = CSS; document.head.appendChild(s);
  }
  // The pink 3-tier strip. opts.small for cards, opts.days to highlight the tier in use.
  function strip(c, opts) {
    css(); opts = opts || {};
    const t = tiers(c), on = opts.days ? (opts.days >= 7 ? 2 : opts.days >= 4 ? 1 : 0) : -1;
    const cell = (v, l, i) => `<div${i === on ? ' class="on"' : ''}><b>${fmt(v)}<small>/day</small></b><span>${l}</span></div>`;
    return `<div class="ya-rates${opts.small ? ' sm' : ''}" role="group" aria-label="Rates per day">${cell(t.d, '1-3 days', 0)}${cell(t.m, '4-6 days', 1)}${cell(t.l, '7+ days', 2)}</div>`;
  }
  window.Rates = { tiers, perDay, total, tierName, strip };
})();
