/* customer-auth.js: include in <head> of every customer page, right after the Supabase CDN script:
   <script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.45.4/dist/umd/supabase.js"></script>
   <script src="customer-auth.js"></script>                                                          */
const sbCust = window.supabase.createClient(
  'https://hvuckkuixbpuclgrniot.supabase.co',
  'sb_publishable_N0vMPc14oH2cCaZQAmiAKg_Sk08bOEM'
);

// Cameras customers can book (public data, read-only)
async function loadCams() {
  const { data, error } = await sbCust.from('cameras')
    .select('*,categories(name)')
    .eq('status', 'available').order('created_at');
  if (error) { toast('Could not load cameras: ' + error.message); return; }
  D.cams = data.map(x => ({
    dbid: x.id, id: '#' + x.code, name: x.name, abbr: x.name, lens: '',
    cat: x.categories ? x.categories.name : '', day: +x.day_rate, mid: +x.rate_4_6 || 0, long: +x.rate_7_plus || 0, week: +x.week_rate, status: 'Available',
    img: x.image_path ? sbCust.storage.from('camera-images').getPublicUrl(x.image_path).data.publicUrl : ''
  }));
}

// Keeps the older pages (which still read the browser copy) in step with the real login
function mirrorCustomer(user, name, mobile) {
  const em = user.email.toLowerCase();
  let c = D.custs.find(x => x.email && x.email.toLowerCase() === em);
  if (!c) {
    c = { name: name || em, mobile: mobile || '', email: em, pw: '',
          joined: new Date().toLocaleString('en', { month: 'short', year: 'numeric' }),
          id: 'Pending', bookings: 0, spent: 0, checks: [0, 0, 0, 0, 0], prior: 0, address: '' };
    D.custs.push(c);
  } else { c.name = name || c.name; c.mobile = mobile || c.mobile; c.pw = ''; }
  D.session.cust = em; save();
}

// Call once per page. Returns true if the login state changed (the page should reload).
async function syncCustomer() {
  const { data: { session } } = await sbCust.auth.getSession();
  const has = !!D.session.cust;
  if (session && !has && !D.session.admin) { await sbCust.auth.signOut(); return true; } // logged out on an older page
  if (!session && has) { D.session.cust = null; save(); return true; }                    // session expired
  return false;
}

// Log out for real (capture phase beats the page's own handler)
document.addEventListener('click', async e => {
  if (!(e.target.closest && e.target.closest('#lo'))) return;
  e.preventDefault(); e.stopImmediatePropagation();
  try { await sbCust.auth.signOut(); } catch (x) {}
  D.session.cust = null; D.flash = 'Logged out'; save();
  location.href = 'landingPage.html';
}, true);
