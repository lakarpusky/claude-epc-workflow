# One loop that owns the state

Use this for programs that stay open. For a command that runs once, it's too much.

```rust
enum Action {
    Search(String),
    Found(Vec<String>),
    Failed(String),
    Quit,
}

enum Effect {
    Search(String),
}

#[derive(Default)]
struct App {
    query: String,
    results: Vec<String>,
    error: Option<String>,
    should_quit: bool,
}

/// The only place state changes. No I/O, no async.
fn update(app: &mut App, action: Action) -> Vec<Effect> {
    match action {
        Action::Search(query) => {
            app.query.clone_from(&query);
            app.error = None;
            return vec![Effect::Search(query)];
        }
        Action::Found(results) => app.results = results,
        Action::Failed(why) => app.error = Some(why),
        Action::Quit => app.should_quit = true,
    }
    Vec::new()
}
```

The loop waits on its sources with `tokio::select!`, turns each into an `Action`, calls `update`, then runs the effects. Effects run on tasks and answer with another `Action` through a channel.

## Rules

- Tasks never touch the state. They only send actions.
- The core imports nothing from the UI, the network or tokio.
- One place decides what to fetch. It checks what's already loaded and what's on its way.
- Name what a reply belongs to (a query, a page, an id) and ignore it if the user has moved on. In the example, `Found` would also carry its query.
- Give each failure to the feature that asked, so it stops only what was waiting.
- User actions go before background work. Background work runs one job at a time.
- State what a feature costs in calls before building it, when the service has limits.

## Keep the layers apart

Write the dependency rules in the project's `CLAUDE.md` and check them in CI with `grep`, because nothing else fails when one is broken. Separate crates enforce them too, but only pay off in larger projects.

## Quitting

1. Stop taking input.
2. Let a write that's on its way finish, with a time limit.
3. Save the state.
4. Shut the runtime down with `shutdown_timeout`.
