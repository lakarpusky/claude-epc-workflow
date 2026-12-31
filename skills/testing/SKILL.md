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
4. State the behavior under test in one sentence. If you can't, ask.

## What to test

- Mostly integration tests: a component with its real logic and providers, mocked at the network.
- Unit tests for pure functions, complex rules and edge cases.
- Loading, empty, error and success for each async view.
- For a bug, write the failing test first, then fix the code. Do the same for new behavior if the user asks for TDD.
- Accessibility with `jest-axe`, if the project has it. It finds only part of the problems.

## Writing tests

- Query by role, label or text. Use a test id only when nothing else works.
- Use `userEvent` over `fireEvent`. In version 14, call `userEvent.setup()` first.
- Use `findBy*` for anything that appears later. Never wait a fixed time.
- Mock the network with MSW if the project uses it, and reset its handlers after each test. Version 2 uses `http` and `HttpResponse`; version 1 uses `rest`. Otherwise follow the project's existing approach.
- Don't mock internal modules when a provider or network mock would do.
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

Follow the project's thresholds. If it has none, aim for 95% on auth, payments and data changes, 80% on standard features and 50% on plain UI. Never add empty tests to raise a number.

## When a test finds a bug

Keep the failing test. Report where it is, what you expected and what happened. Never weaken an assertion to make it pass.

## Flaky tests

1. Run the test alone and with `--runInBand`, then compare.
2. Look for fixed waits, shared state, real timers and real network calls.
3. Fix the cause: `findBy*` for what appears later, `jest.useFakeTimers()` for timers, handlers reset between tests, and `--detectOpenHandles` to find what never closes. Retries only hide it.
4. If you can't fix it in reasonable time, ask before removing or skipping it.

## Report

Give the command you ran and its result. If you didn't run a test, say so.
