---
name: testing
description: Unit and integration testing for JavaScript and TypeScript with Jest, React Testing Library and MSW. Use when writing or fixing tests, reproducing a bug with a failing test, raising coverage or fixing flaky tests. Not for Playwright or other browser end-to-end specs.
---

# Testing

Test what the user sees and does, not how the code is built.

## Before writing

1. Read `package.json`, the Jest config and two nearby tests. Use the project's runner, helpers and versions.
2. Match React Testing Library to React: versions 13 and later need React 18. React 16 and 17 need version 12.
3. Reuse the project's render helper, such as `renderWithProviders`, if it has one.
4. State the behavior under test in one sentence, and the costly or hidden bug it would catch. If you can't, ask.
5. If you don't know the shape of the API's answer, ask for it. Don't invent it.

## What to test

- Mostly integration tests, around 70%: a component with its real logic and providers, mocked at the network.
- Unit tests, around 20%, for pure functions, complex rules and edge cases. The rest are end-to-end, for the critical journeys.
- Loading, empty, error and success for each async view.
- Not labels, wording or layout. Several cases of one rule go in one test.
- For a bug, write the failing test first, then fix the code. Do the same for new behavior if the user asks for TDD.
- Accessibility with `jest-axe`, if the project has it. It finds only part of the problems.

## Writing tests

- Query by role, label or text. Use a test id only when nothing else works.
- Use `userEvent` over `fireEvent`. In version 14, call `userEvent.setup()` first.
- Use `findBy*` for anything that appears later. Never wait a fixed time.
- Mock the network with MSW if the project uses it, reset its handlers after each test, and use `server.use()` to change an answer in one test. Version 2 uses `http` and `HttpResponse`; version 1 uses `rest`. Otherwise follow the project's existing approach.
- Don't mock internal modules when a provider or network mock would do.
- Check what's on screen, such as the `progressbar` role, not internal state such as `isLoading`.
- Use snapshots only for small static output.
- Keep test files focused, around 300 lines at most.

```javascript
test('shows an error when login fails', async () => {
  const user = userEvent.setup();
  render(<LoginForm />);

  await user.type(screen.getByLabelText(/email/i), 'wrong@example.com');
  await user.type(screen.getByLabelText(/password/i), 'wrongpass');
  await user.click(screen.getByRole('button', { name: /log in/i }));

  expect(await screen.findByText(/invalid credentials/i)).toBeInTheDocument();
});
```

Don't assert render time in jsdom. It isn't a browser, and the result changes with the machine. Use React Profiler data instead.

## Coverage

Follow the project's thresholds. If it has none, aim for 95% on auth, payments and data changes, 80% on standard features and 50% on plain UI. Generated code, types and config don't count. Never add empty tests to raise a number.

## When a test finds a bug

Keep the failing test. Report where it is, what you expected and what happened. Never weaken an assertion to make it pass. A critical bug is fixed before the merge. For a smaller one, ask if you should skip the test with a `TODO`.

## Flaky tests

1. Run the test alone and with `--runInBand`, then compare.
2. Look for fixed waits, shared state, real timers and real network calls.
3. Fix the cause: `findBy*` for what appears later, `jest.useFakeTimers()` for timers, handlers reset between tests, and `--detectOpenHandles` to find what never closes. Retries only hide it.
4. If you can't fix it in reasonable time, ask before removing or skipping it. A flaky test is worse than none.

If the whole suite takes more than five minutes, people stop waiting for it. Say so.

## Report

Give the command you ran and its result. If you didn't run a test, say so.
