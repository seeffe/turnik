// РћС„Р»Р°Р№РЅ-РєСЌС€: РїРѕСЃР»Рµ РїРµСЂРІРѕР№ Р·Р°РіСЂСѓР·РєРё РїСЂРёР»РѕР¶РµРЅРёРµ СЂР°Р±РѕС‚Р°РµС‚ Р±РµР· СЃРµС‚Рё.
const CACHE = 'turnik-v10';
const FILES = ['./', './index.html', './manifest.webmanifest', './icon-192.png', './icon-512.png'];
self.addEventListener('install', e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(FILES)).then(() => self.skipWaiting()));
});
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim()));
});
// РЎРЅР°С‡Р°Р»Р° СЃРµС‚СЊ (С‡С‚РѕР±С‹ РїРѕРґС‚СЏРіРёРІР°Р»РёСЃСЊ РѕР±РЅРѕРІР»РµРЅРёСЏ), РїСЂРё РµС‘ РѕС‚СЃСѓС‚СЃС‚РІРёРё вЂ” РєСЌС€.
self.addEventListener('fetch', e => {
  if (e.request.method !== 'GET') return;
  e.respondWith(
    fetch(e.request).then(r => {
      const copy = r.clone();
      caches.open(CACHE).then(c => c.put(e.request, copy));
      return r;
    }).catch(() => caches.match(e.request, {ignoreSearch: true}).then(r => r || caches.match('./index.html')))
  );
});
