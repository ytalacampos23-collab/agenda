const CACHE = 'watt-wise-shell-v2';
const BASE = '/agenda/';
self.addEventListener('install', event => {
  event.waitUntil(caches.open(CACHE).then(cache => cache.addAll([BASE, BASE + 'index.html'])).then(() => self.skipWaiting()));
});
self.addEventListener('activate', event => {
  event.waitUntil(caches.keys().then(keys => Promise.all(keys.filter(key => key.startsWith('watt-wise-') && key !== CACHE).map(key => caches.delete(key)))).then(() => self.clients.claim()));
});
self.addEventListener('fetch', event => {
  const request = event.request;
  if (request.method !== 'GET') return;
  const url = new URL(request.url);
  if (url.origin !== self.location.origin || !url.pathname.startsWith(BASE)) return;
  if (request.headers.has('Authorization') || url.search) return;
  if (request.mode !== 'navigate' && !['script','style','image','font','manifest'].includes(request.destination)) return;
  event.respondWith(fetch(request).then(response => {
    if (response && response.ok && !/no-store|private/i.test(response.headers.get('Cache-Control') || '')) {
      const copy = response.clone();
      caches.open(CACHE).then(cache => cache.put(request, copy));
    }
    return response;
  }).catch(() => caches.match(request).then(cached => cached || (request.mode === 'navigate' ? caches.match(BASE + 'index.html') : undefined))));
});