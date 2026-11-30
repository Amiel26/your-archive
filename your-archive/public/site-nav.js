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
#site-nav .sn-who{max-width:160px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
#site-nav .sn-btn{display:inline-block;border-radius:6px;padding:8px 14px;font:500 12px Inter,system-ui,sans-serif;cursor:pointer;line-height:1.2;transition:background .2s,border-color .2s;white-space:nowrap}
#site-nav .sn-btn.fill{background:#d4789c;color:#fff;border:1px solid #d4789c}
#site-nav .sn-btn.fill:hover{background:#c0628a;border-color:#c0628a}
#site-nav .sn-btn.line{background:#fff;color:#2b1d24;border:1px solid #f1d3e0}
#site-nav .sn-btn.line:hover{border-color:#c0628a}
#site-nav a:focus-visible,#site-nav button:focus-visible{outline:2px solid #d4789c;outline-offset:2px}
@media(max-width:960px){#site-nav .sn-links{order:3;width:100%;overflow-x:auto;gap:20px;padding-bottom:2px}}`;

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
            ? `<a class="sn-who" href="customer-my-reservations.html" title="${esc(u.name)}">${esc(u.name)}</a><button type="button" class="sn-btn line" id="lo">Log out</button>`
            : `<a class="sn-btn line" href="customer-sign-in-create-account.html#login">Log in</a>`) +
          `<a class="sn-btn fill" href="customer-availability.html">Book a Camera</a>` +
        `</div>` +
      `</div>`;
  }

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
