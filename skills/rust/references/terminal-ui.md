# Terminal apps

## Always give the terminal back

Raw mode and the alternate screen must end on every way out: return, error, panic, `SIGTERM`, `SIGHUP`, a closed window, and a library that calls `exit`.

- `ratatui::init()` sets both up and installs a panic hook that restores them. Install your own panic hook before calling it. Use `try_init()` to handle a failure yourself.
- It doesn't cover signals or `exit`. Handle signals as a normal quit. Add an `atexit` handler only if a dependency really ends the process.
- Make restoring safe to call twice, and ignore its errors, because the window may be gone.
- Ask for logins and input before entering the alternate screen, or leave it while you wait.

## Nothing else writes to the screen

- Send logs to a file, never to stdout or stderr. Check that dependencies don't print either.
- Don't query the terminal while the app reads keys, because the answer arrives as input.

## Drawing

- Draw from state only. Redraw when something changed, not on every tick.
- Measure text in columns with `unicode-width`, one grapheme at a time. `len()` and `chars().count()` are wrong for emoji and CJK.
- Plan for narrow windows. Decide what disappears first, and check about 60, 80 and 100 columns.
- Take colors from one theme file, and check light and dark terminals.

## Keys

- Turn keys into intents in one place. Typed commands use the same intents.
- An open overlay or input line gets the key first.
- Some combinations, such as `Ctrl+Enter`, need the kitty keyboard protocol. Give them a fallback.
- Holding a key repeats it. Wait for the cursor to rest before fetching.

## What the user should check

Give the run command and this list, limited to what changed:

- a narrow and a wide window, and resizing
- `Ctrl-C`, `kill <pid>` and closing the window: the shell must work normally afterwards
- light and dark themes
- no network
