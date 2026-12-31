# iOS Safari

Confirm each point for the iOS versions you support. This area changes often.

- Set `<link rel="apple-touch-icon">` explicitly. It overrides the manifest icons.
- There's no `beforeinstallprompt`. Show "Share, then Add to Home Screen" instructions, and hide them once the app runs standalone.
- An installed app can be closed when the user switches away. Restore state from storage on every start.
- Test OAuth and two-factor sign-in in the installed app, because the round trip can lose context.
- Stored data can be removed after a period without use.
- Web push works only in installed apps, from iOS 16.4.
- Don't rely on Background Sync. Replay the queue when the app next opens.
- Don't rely on Share Target or app badges without checking.
