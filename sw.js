// Guarda la página para que el ícono abra aunque falle el internet; siempre intenta la versión nueva primero
const N='linktv-1';self.addEventListener('install',e=>{e.waitUntil(caches.open(N).then(c=>c.addAll(['./','icono-180.png'])));self.skipWaiting()});self.addEventListener('activate',e=>e.waitUntil(clients.claim()));
self.addEventListener('fetch',e=>{if(e.request.mode==='navigate'&&new URL(e.request.url).origin===location.origin)e.respondWith(fetch(e.request).catch(()=>caches.match('./')))});
