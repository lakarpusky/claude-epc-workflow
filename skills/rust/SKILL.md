---
name: rust
description: Rust decisions for structure, errors, async, outside data, dependencies and tests in command-line tools, terminal apps and services. Use when starting a Rust project, or when writing, changing or reviewing Rust code or a Cargo.toml.
---

# Rust

The repo comes first. If this skill conflicts with the project's `CLAUDE.md`, follow the project.

## Pick the smallest structure that fits

- **Runs once and exits:** plain functions that read, compute and write. No traits or message types.
- **Stays open and reacts to several sources** (keys, network, timers): one loop owns the state, and a pure `update` changes it. See [references/event-loop.md](references/event-loop.md).
- Keep one crate until a second binary or a real reuse needs another.
- Add a trait where the program touches the outside world and you'd swap or fake that side. Not for a type with one internal use.
- Split by feature, not by technical step. A new feature should mostly live in one file.
- Model exclusive states as one enum, not several booleans.

## Errors

- Where callers react differently, return a `thiserror` enum with one variant per reaction. Use `anyhow` with context in `main` and setup code.
- Decide on the variant, never on the error's text.
- No `unwrap`, `expect` or `panic!` on anything that can fail at run time. Use `expect` only for what the code just guaranteed, and say why.
- Print errors to users with `{e:#}`, not `{e:?}`.
- `println!` and `eprintln!` panic when the reader has gone. Where that can happen, use `writeln!` and ignore the error.

## Async

- Never hold a `std::sync` lock across an `.await`.
- Work that must arrive in order runs in place or through one channel. Separate tasks can finish in any order.
- A task that panics never sends its answer. Turn the panic into a failure, or whatever waits for it waits forever.
- Give every connection and external wait a timeout.
- Retry only what's safe to repeat: a few times, with jitter, honoring `Retry-After`. Never retry a used-up quota.
- Use `SystemTime` for expiry that must count while the machine sleeps. `Instant` doesn't promise to, and on macOS it stops.

## Data from outside

- Deserialize only the fields you use.
- `#[serde(default)]` covers a missing field, not `null`. Use `Option` when the value can be null.
- One bad row shouldn't lose the whole list. Skip it and count it, and fail if nothing could be read.
- Parse a reply before caching it.
- Write files to a temporary file in the same folder, then rename it. Give each write its own.
- A missing or damaged settings file gives the defaults and a log line.
- Keep credentials in the system keychain. `keyring` 3 has no default store: without a platform feature it uses a mock.

## Dependencies

- Run `cargo tree` first. The crate you need may already be in the build.
- Turn off default features you don't use, and say in `Cargo.toml` why each pin or odd feature is there.
- Commit `Cargo.lock` for binaries and build with `--locked` in CI.
- Don't run `cargo update` as part of another task.

## Tests

- Test through the public entry: input in, new state and requested work out.
- For HTTP code, answer from a local server on `127.0.0.1`.
- Test what would lose data, cost money or calls, or go unnoticed. Skip wording and layout.
- Give a known bug a failing test marked `#[ignore = "reason"]`. Remove the mark when you fix it.

## Check

Use the project's own commands. Without any, run:

```sh
cargo fmt --check
cargo clippy --all-targets -- -D warnings
cargo test
```

Every `unsafe` block needs a `// SAFETY:` comment. Don't start an interactive program yourself: give the user the command and what to try.

## Read when relevant

- [references/event-loop.md](references/event-loop.md): programs that stay open, state, effects, background work
- [references/terminal-ui.md](references/terminal-ui.md): ratatui and crossterm apps
