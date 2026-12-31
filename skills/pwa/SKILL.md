---
name: pwa
description: Progressive Web App work, including service workers, Workbox caching, web app manifest, offline support, storage and installability. Use when making a web app installable or offline-capable, or when debugging stale caches and service worker updates.
---

# Progressive Web Apps

Browser support changes between releases, above all on iOS. Check MDN, web.dev or caniuse before relying on a version-dependent feature, and cite what you checked. If you can't check it, call it unverified and give a fallback.

## Settle first

- Goal: installable, offline, a few extra features, or a gradual migration
- Target browsers, and whether iOS Safari is one of them
- What must work offline, and what needs the server
- Build tool, because it generates the precache list: `vite-plugin-pwa` or `workbox-webpack-plugin`
- Single-page app or server-rendered, because it changes what can be cached

Detect features (`'serviceWorker' in navigator`, `@supports`), never the user agent. For each feature, say what works and what's lost on Android, iOS and desktop.

## Caching

| Resource | Strategy |
|---|---|
| HTML | Network first, with an offline fallback |
| Hashed JS and CSS | Precache, cache first |
| Images and fonts | Cache first, with a size and age limit |
| API reads | Network first, or stale-while-revalidate when old data is acceptable |
| Writes and uploads | Network only, plus a retry queue |

- Never cache responses that belong to one user in a way another user could see. Clear them on logout.
- Don't promise that everything works offline. Say what needs the server.
- Limit opaque cross-origin responses, because they can use a lot of quota.

## Updates

- Don't call `skipWaiting()` silently in an app with long sessions, because it can swap files under the user. Show an "update available" prompt, and reload on `controllerchange`.
- Any byte that changes in the worker file starts an update. Wrap work in `event.waitUntil()`, or the browser may stop it halfway.
- Delete old caches during `activate`.
- Don't keep state in service worker globals. The browser stops the worker when it's idle.
- Never let the CDN or server cache the service worker file for long.

## Manifest

Include `id`, `name`, `short_name`, `start_url`, `scope`, `display`, theme and background colors, 192px and 512px icons, and a maskable icon. `id` stops the app from being installed twice. `description` and `screenshots` give Android a richer install dialog. Add `shortcuts` or `share_target` only if the app needs them.

Chrome's menu install doesn't need a service worker, but its install prompt still needed a `fetch` handler when Chrome last documented this in December 2023. Check again before relying on it.

## Storage

- Cache API for network responses, IndexedDB (for example with `idb`) for app data.
- Request persistence with `navigator.storage.persist()`, and still expect data to be removed. Check the space left with `navigator.storage.estimate()`.

## Verify

Lighthouse no longer has a PWA category. Give the user this list instead:

- The manifest and icons load without errors in DevTools > Application
- The app installs on each target platform, desktop included
- Offline: the shell loads, and unavailable features say so
- A new deploy shows the update prompt and doesn't break an open session
- Queued writes are sent once, not twice, after reconnecting

## Read when relevant

- [references/ios.md](references/ios.md): iOS Safari is a target
- [references/workbox.md](references/workbox.md): writing or changing Workbox code
