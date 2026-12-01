/* admin-auth.js: include on EVERY admin page, after the Supabase CDN script:
   <script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.45.4/dist/umd/supabase.js"></script>
   <script src="admin-auth.js"></script>
   Shows each page only for a signed-in admin (otherwise redirects to the sign-in page),
   loads the shared theme, and fades the page in once it is ready. */
(function () {
  var SIGN_IN = 'admin-sign-in.html';
  var CACHE = 'ya.adminOk'; // remembers (per browser tab) that this user was already confirmed as admin
  var sb = window.supabase.createClient(
    'https://hvuckkuixbpuclgrniot.supabase.co',
    'sb_publishable_N0vMPc14oH2cCaZQAmiAKg_Sk08bOEM'
  );
  window.sbAdmin = sb; // reuse on admin pages: sbAdmin.from('bookings')...

  var root = document.documentElement;
  // Already confirmed as admin earlier in this tab: show the page straight away (the check still
  // runs below). Only the first page in a tab stays hidden until the check passes.
  var wasOk = !!sessionStorage.getItem(CACHE);
  if (!wasOk) root.style.opacity = '0';

  // Shared admin look. Pages link admin-theme.css in <head>; add it only if a page forgot.
  var themeReady = Promise.resolve();
  if (!document.querySelector('link[href="admin-theme.css"]')) {
    themeReady = new Promise(function (resolve) {
      var l = document.createElement('link');
      l.rel = 'stylesheet'; l.href = 'admin-theme.css';
      l.onload = l.onerror = resolve;
      document.head.appendChild(l);
      setTimeout(resolve, 1500);
    });
  }

  function reveal() {
    if (root.style.opacity !== '0') return;
    root.style.transition = 'opacity .2s ease';
    root.style.opacity = '1';
  }

  // Start loading the next admin page when the mouse rests on a sidebar link (Chrome/Edge),
  // so the click feels instant. Other browsers simply ignore this.
  try {
    if (HTMLScriptElement.supports && HTMLScriptElement.supports('speculationrules')) {
      var sr = document.createElement('script');
      sr.type = 'speculationrules';
      sr.textContent = JSON.stringify({ prerender: [{ where: { and: [{ href_matches: '/admin-*.html' }, { not: { href_matches: '/admin-sign-in.html' } }] }, eagerness: 'moderate' }] });
      document.head.appendChild(sr);
    }
  } catch (e) {}

  async function isAdmin(uid) {
    var p = await sb.from('profiles').select('role').eq('id', uid).maybeSingle();
    return !p.error && !!p.data && p.data.role === 'admin';
  }

  async function signOut() {
    sessionStorage.removeItem(CACHE);
    await sb.auth.signOut();
    try { // clear the legacy flag used by the older localStorage pages
      var k = 'yourArchive.rental.v1', d = JSON.parse(localStorage.getItem(k));
      if (d && d.session) { d.session.admin = false; localStorage.setItem(k, JSON.stringify(d)); }
    } catch (e) {}
    location.replace(SIGN_IN);
  }

  // Take over the sidebar "Log out" link (capture phase beats the page's own handler)
  document.addEventListener('click', function (e) {
    if (e.target.closest && e.target.closest('#logout')) {
      e.preventDefault(); e.stopImmediatePropagation(); signOut();
    }
  }, true);

  // Signing out in another tab signs out this one too
  sb.auth.onAuthStateChange(function (ev) {
    if (ev === 'SIGNED_OUT') { sessionStorage.removeItem(CACHE); location.replace(SIGN_IN); }
  });

  (async function () {
    var s = (await sb.auth.getSession()).data.session; // read from the browser, no network wait
    if (!s) { location.replace(SIGN_IN); return; }
    var known = sessionStorage.getItem(CACHE) === s.user.id;
    if (known) { await themeReady; reveal(); }          // already confirmed on an earlier page: show right away
    var ok = await isAdmin(s.user.id);                  // confirm (in the background if already shown)
    if (!ok) { sessionStorage.removeItem(CACHE); location.replace(SIGN_IN); return; }
    sessionStorage.setItem(CACHE, s.user.id);
    if (!known) { await themeReady; reveal(); }
  })().catch(function () { location.replace(SIGN_IN); });
})();
