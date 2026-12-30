# Workbox

Use the integration that matches the project's build tool, and check that it supports the installed version. Don't hand-write a precache list.

```javascript
import { precacheAndRoute } from 'workbox-precaching';
import { registerRoute } from 'workbox-routing';
import { CacheFirst, NetworkFirst } from 'workbox-strategies';
import { ExpirationPlugin } from 'workbox-expiration';

precacheAndRoute(self.__WB_MANIFEST);

registerRoute(
  ({ request }) => request.destination === 'image',
  new CacheFirst({
    cacheName: 'images',
    plugins: [new ExpirationPlugin({ maxEntries: 60, maxAgeSeconds: 30 * 24 * 60 * 60 })],
  }),
);

registerRoute(
  ({ request }) => request.mode === 'navigate',
  new NetworkFirst({ cacheName: 'pages' }),
);
```

- Queue failed writes with `workbox-background-sync` where the browser supports it.
- Make queued requests safe to repeat, for example with an idempotency key.
- Keep one service worker per scope. `/app/sw.js` controls only `/app/`.
