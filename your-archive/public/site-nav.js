/* site-nav.js — the one navigation bar shared by every customer-facing page.
   Usage: put <header id="site-nav"></header> at the top of <body> and
          <script src="site-nav.js"></script> in <head>.
   It styles itself, highlights the current page and shows the logged-in customer. */
(function () {
  const KEY = 'yourArchive.rental.v1';
  const SB_URL = 'https://hvuckkuixbpuclgrniot.supabase.co';
  const SB_KEY = 'sb_publishable_N0vMPc14oH2cCaZQAmiAKg_Sk08bOEM';

  const LINKS = [
    ['Home', 'landingPage.html'],
    ['Cameras', 'cameraRent.html'],
    ['Availability', 'customer-availability.html'],
    ['Photography Archive', 'photoArchive.html'],
    ['How to Rent', 'customer-how-to-rent.html'],
    ['FAQ', 'customer-faq.html'],
    ['Terms', 'customer-terms.html'],
  ];
  // Pages that should light up a menu item other than their own
  const ALIAS = {
    '': 'landingPage.html', 'index.html': 'landingPage.html',
    'customer-reservation-form.html': 'customer-availability.html',
    'cameraDetails.html': 'cameraRent.html',
    'bookAndPayment.html': 'customer-my-reservations.html',
  };

  const CSS = `
#site-nav{position:sticky;top:0;z-index:40;background:rgba(253,241,245,.94);backdrop-filter:blur(8px);-webkit-backdrop-filter:blur(8px);border-bottom:1px solid #f1d3e0;font-family:Inter,system-ui,sans-serif}
#site-nav .sn{display:flex;align-items:center;justify-content:space-between;gap:14px 24px;padding:14px 6vw;flex-wrap:wrap;max-width:none;margin:0}
#site-nav a{color:inherit;text-decoration:none}
#site-nav .sn-logo{font:italic 400 20px/1 "Playfair Display",Georgia,serif;color:#2b1d24;white-space:nowrap}
#site-nav .sn-links{display:flex;gap:24px;font-size:13px;color:#7a6470}
#site-nav .sn-links a{padding:4px 0;border-bottom:2px solid transparent;white-space:nowrap;transition:color .2s,border-color .2s}
#site-nav .sn-links a:hover{color:#c0628a}
#site-nav .sn-links a.on{color:#8e3a5d;border-bottom-color:#8e3a5d;font-weight:500}
#site-nav .sn-acts{display:flex;gap:8px;align-items:center;font-size:12px;color:#2b1d24}
#site-nav .sn-me{position:relative}
#site-nav .sn-who{display:flex;align-items:center;gap:8px;background:#fff;border:1px solid #f1d3e0;border-radius:99px;padding:4px 10px 4px 4px;font:500 12px Inter,system-ui,sans-serif;color:#2b1d24;cursor:pointer;transition:border-color .2s}
#site-nav .sn-who:hover,#site-nav .sn-who[aria-expanded="true"]{border-color:#c0628a}
#site-nav .sn-av{width:26px;height:26px;border-radius:50%;background:#d4789c;color:#fff;display:flex;align-items:center;justify-content:center;font-size:11px;font-weight:600;flex:none}
#site-nav .sn-nm{max-width:140px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
#site-nav .sn-caret{font-size:9px;color:#8a7480;transition:transform .2s}
#site-nav .sn-who[aria-expanded="true"] .sn-caret{transform:rotate(180deg)}
#site-nav .sn-menu{position:absolute;right:0;top:calc(100% + 8px);min-width:220px;background:#fff;border:1px solid #f1d3e0;border-radius:10px;box-shadow:0 14px 40px rgba(43,29,36,.14);padding:6px;z-index:50}
#site-nav .sn-menu[hidden]{display:none}
#site-nav .sn-mh{padding:10px 12px 10px;border-bottom:1px solid #f6e2ea;margin-bottom:4px}
#site-nav .sn-mh b{display:block;font-size:13px;color:#2b1d24;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
#site-nav .sn-mh small{display:block;font-size:11px;color:#8a7480;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
#site-nav .sn-mi{display:block;width:100%;text-align:left;background:none;border:0;border-radius:6px;padding:9px 12px;font:13px Inter,system-ui,sans-serif;color:#2b1d24;cursor:pointer}
#site-nav .sn-mi:hover,#site-nav .sn-mi:focus-visible{background:#fdf1f5;color:#8e3a5d;outline:none}
#site-nav .sn-mi.out{color:#a3262f;border-top:1px solid #f6e2ea;border-radius:0 0 6px 6px;margin-top:4px}
#site-nav .sn-btn{display:inline-block;border-radius:6px;padding:8px 14px;font:500 12px Inter,system-ui,sans-serif;cursor:pointer;line-height:1.2;transition:background .2s,border-color .2s;white-space:nowrap}
#site-nav .sn-btn.fill{background:#d4789c;color:#fff;border:1px solid #d4789c}
#site-nav .sn-btn.fill:hover{background:#c0628a;border-color:#c0628a}
#site-nav .sn-btn.line{background:#fff;color:#2b1d24;border:1px solid #f1d3e0}
#site-nav .sn-btn.line:hover{border-color:#c0628a}
#site-nav a:focus-visible,#site-nav button:focus-visible{outline:2px solid #d4789c;outline-offset:2px}
@media(max-width:960px){#site-nav .sn-links{order:3;width:100%;overflow-x:auto;gap:20px;padding-bottom:2px}}
#site-footer{display:block;margin:60px 0 0;padding:44px 6vw 30px;background:#fdf1f5;border-top:1px solid #f1d3e0;font:13px/1.5 Inter,system-ui,sans-serif;color:#7a6470;text-align:left}
#site-footer .sf{display:flex;justify-content:space-between;gap:30px 48px;flex-wrap:wrap;max-width:none;margin:0}
#site-footer .sf-brand{flex:0 1 320px;width:320px;max-width:100%;padding:0}
#site-footer .sf-logo{display:block;font:italic 400 22px/1 "Playfair Display",Georgia,serif;color:#2b1d24;text-decoration:none;margin:0 0 10px;letter-spacing:0}
#site-footer .sf-brand p{margin:0;padding:0;max-width:none;font:400 12px/1.6 Inter,system-ui,sans-serif;letter-spacing:0;color:#8a7480}
#site-footer .sf-cols{display:flex;gap:28px 56px;flex-wrap:wrap}
#site-footer .sf-col b{display:block;font:600 10px/1 Inter,system-ui,sans-serif;letter-spacing:.16em;text-transform:uppercase;color:#b0507a;margin:0 0 12px}
#site-footer .sf-col a{display:block;color:#7a6470;text-decoration:none;font-size:13px;padding:3px 0;transition:color .2s}
#site-footer .sf-col a:hover{color:#c0628a}
#site-footer .sf-bot{display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap;margin-top:30px;padding-top:16px;border-top:1px solid #f1d3e0;font-size:11px;color:#8a7480}
#site-footer a:focus-visible{outline:2px solid #d4789c;outline-offset:2px}`;

  const esc = s => String(s ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  const read = () => { try { return JSON.parse(localStorage.getItem(KEY)) || null; } catch (e) { return null; } };
  const write = d => { try { localStorage.setItem(KEY, JSON.stringify(d)); } catch (e) {} };

  function current() {
    const f = decodeURIComponent(location.pathname.split('/').pop() || '');
    return ALIAS[f] || f;
  }

  function render() {
    const host = document.getElementById('site-nav');
    if (!host) return;
    if (!document.getElementById('site-nav-css')) {
      const st = document.createElement('style'); st.id = 'site-nav-css'; st.textContent = CSS;
      document.head.appendChild(st);
    }
    const D = read();
    const em = D && D.session && D.session.cust;
    const u = em && (D.custs || []).find(c => c.email === em);
    const here = current();
    const links = u ? LINKS.concat([['My Reservations', 'customer-my-reservations.html']]) : LINKS;
    host.innerHTML =
      `<div class="sn" role="navigation" aria-label="Main">` +
        `<a class="sn-logo" href="landingPage.html">Your Archive</a>` +
        `<div class="sn-links">${links.map(([t, h]) => `<a href="${h}"${h === here ? ' class="on" aria-current="page"' : ''}>${t}</a>`).join('')}</div>` +
        `<div class="sn-acts">` +
          (u
            ? `<div class="sn-me"><button type="button" class="sn-who" id="sn-who" aria-haspopup="true" aria-expanded="false" aria-controls="sn-menu" title="${esc(u.name)}">` +
                `<span class="sn-av" aria-hidden="true">${esc(initials(u.name || u.email))}</span><span class="sn-nm">${esc(first(u.name) || u.email)}</span><span class="sn-caret" aria-hidden="true">▼</span></button>` +
                `<div class="sn-menu" id="sn-menu" role="menu" hidden>` +
                  `<div class="sn-mh"><b>${esc(u.name || '')}</b><small>${esc(u.email || '')}</small></div>` +
                  `<a class="sn-mi" role="menuitem" href="customer-my-reservations.html">My reservations</a>` +
                  `<a class="sn-mi" role="menuitem" href="customer-availability.html">Book a camera</a>` +
                  `<button type="button" class="sn-mi out" role="menuitem" id="lo">Log out</button>` +
                `</div></div>`
            : `<a class="sn-btn line" href="customer-sign-in-create-account.html#login">Log in</a>`) +
          `<a class="sn-btn fill" href="customer-availability.html">Book a Camera</a>` +
        `</div>` +
      `</div>`;
    footer(!!u);
  }

  // The one footer for every customer page. Replaces a page's own <footer>, or adds one at the end.
  function footer(loggedIn) {
    let f = document.getElementById('site-footer');
    if (!f) {
      const old = [...document.querySelectorAll('body > footer')].pop();
      f = document.createElement('footer'); f.id = 'site-footer';
      if (old) old.replaceWith(f); else document.body.appendChild(f);
    }
    const col = (t, items) => `<div class="sf-col"><b>${t}</b>${items.map(([l, h]) => `<a href="${h}">${l}</a>`).join('')}</div>`;
    f.innerHTML =
      `<div class="sf">` +
        `<div class="sf-brand"><a class="sf-logo" href="landingPage.html">Your Archive</a><p>Camera rental for creators. Pick-up or Lalamove delivery. Two valid IDs and a signed contract to book.</p></div>` +
        `<div class="sf-cols">` +
          col('Rent', [['Cameras', 'cameraRent.html'], ['Availability', 'customer-availability.html'], ['Book a camera', 'customer-availability.html']]) +
          col('Help', [['How to Rent', 'customer-how-to-rent.html'], ['FAQ', 'customer-faq.html'], ['Terms &amp; Conditions', 'customer-terms.html']]) +
          col('Explore', [['Photography Archive', 'photoArchive.html'], loggedIn ? ['My Reservations', 'customer-my-reservations.html'] : ['Log in', 'customer-sign-in-create-account.html#login']]) +
        `</div>` +
      `</div>` +
      `<div class="sf-bot"><span>© ${new Date().getFullYear()} Your Archive. Camera rental.</span><span>Questions? <a href="customer-faq.html" style="color:inherit;text-decoration:underline">Read the FAQ</a></span></div>`;
  }

  const initials = n => String(n || '?').trim().split(/\s+/).filter(Boolean).slice(0, 2).map(w => w[0]).join('').toUpperCase() || '?';
  const first = n => String(n || '').trim().split(/\s+/)[0] || '';

  // Account dropdown: open/close on the name button, close on outside click or Escape
  function menu(open) {
    const b = document.getElementById('sn-who'), m = document.getElementById('sn-menu');
    if (!b || !m) return;
    const on = open === undefined ? m.hidden : open;
    m.hidden = !on; b.setAttribute('aria-expanded', on ? 'true' : 'false');
    if (on) { const f = m.querySelector('.sn-mi'); if (f) f.focus(); }
  }
  document.addEventListener('click', e => {
    if (!e.target.closest) return;
    if (e.target.closest('#sn-who')) { menu(); return; }
    if (!e.target.closest('#sn-menu')) menu(false);
  });
  document.addEventListener('keydown', e => {
    const m = document.getElementById('sn-menu');
    if (!m || m.hidden) return;
    if (e.key === 'Escape') { menu(false); document.getElementById('sn-who').focus(); }
    if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
      const it = [...m.querySelectorAll('.sn-mi')], i = it.indexOf(document.activeElement);
      e.preventDefault(); it[(i + (e.key === 'ArrowDown' ? 1 : -1) + it.length) % it.length].focus();
    }
  });

  // Log out. Pages that load customer-auth.js handle #lo themselves (capture phase, runs first).
  document.addEventListener('click', async e => {
    if (!(e.target.closest && e.target.closest('#site-nav #lo'))) return;
    e.preventDefault();
    try { if (window.supabase) await window.supabase.createClient(SB_URL, SB_KEY).auth.signOut(); } catch (x) {}
    const D = read();
    if (D && D.session) { D.session.cust = null; D.flash = 'Logged out'; write(D); }
    location.href = 'landingPage.html';
  });

  window.siteNav = render;
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', render); else render();
})();
