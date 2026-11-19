// Floating version selector for the Exposed API reference. Every generated
// page carries a one-line <script> tag pointing at this file (kept at the
// repository root, protected from tree replacement like README.md) with
// data-ver set to the release the page's tree was generated from; the tag
// is injected by .github/scripts/inject-version-banner.sh. The dropdown
// reads versions.json at view time, so it stays current without
// re-injecting; a page restyles itself as archived once data-ver no longer
// matches the current release.
(function () {
  var t = document.currentScript || document.getElementById('exposed-version-banner');
  var VER = t && t.getAttribute('data-ver');
  var BASE = '/exposed-api-docs';
  var d = document;
  var w = d.createElement('div');
  w.setAttribute('style', 'position:fixed;right:14px;bottom:14px;z-index:2147483000;font:12px/1.45 -apple-system,BlinkMacSystemFont,Segoe UI,system-ui,sans-serif;color:#1a1a1a;background:#fff;border:1px solid #d0d5dd;border-radius:8px;box-shadow:0 4px 14px rgba(16,24,40,.14);padding:7px 10px;display:flex;gap:8px;align-items:center;flex-wrap:wrap;max-width:92vw');
  var s = d.createElement('span');
  s.setAttribute('style', 'font-weight:600');
  s.textContent = 'Exposed API ' + VER;
  w.appendChild(s);
  var note = d.createElement('span');
  w.appendChild(note);
  var a = d.createElement('a');
  a.setAttribute('style', 'color:#0b57d0;text-decoration:none');
  a.href = BASE + '/';
  a.textContent = 'latest';
  w.appendChild(a);
  var sel = d.createElement('select');
  sel.setAttribute('style', 'border:1px solid #d0d5dd;border-radius:6px;padding:2px 4px;font:inherit;background:#fff;color:inherit');
  var o0 = d.createElement('option');
  o0.value = '';
  o0.textContent = 'Other versions…';
  sel.appendChild(o0);
  sel.onchange = function () { if (sel.value) d.location.href = sel.value; };
  w.appendChild(sel);
  fetch(BASE + '/versions.json').then(function (r) { return r.ok ? r.json() : null; }).then(function (j) {
    if (!j) return;
    var stale = j.current && j.current !== VER;
    if (stale) {
      w.style.background = '#fff7e0';
      w.style.borderColor = '#d99c00';
      note.textContent = '— archived,';
    }
    (j.versions || []).forEach(function (v) {
      if (v.tag === VER) return;
      var o = d.createElement('option');
      o.textContent = v.tag;
      o.value = v.path;
      sel.appendChild(o);
    });
    if (stale) {
      var o = d.createElement('option');
      o.textContent = j.current;
      o.value = BASE + '/';
      sel.appendChild(o);
    }
  }).catch(function () {});
  d.body.appendChild(w);
})();
