---
name: e2e-ci
description: Running Playwright end-to-end suites in CI, including sharding, blob reports, traces, retries and secrets on GitHub Actions, Jenkins and Azure DevOps. Use when adding or fixing a pipeline that runs Playwright specs.
---

# Playwright in CI

Keep one Playwright config for every platform. Only the pipeline file changes. Check the current Playwright docs for action and image versions before writing them, because they change often.

## Strategy

- **Shard** with `--shard=<i>/<N>`. Set `fullyParallel: true` so one large file doesn't fill a shard.
- **Merge reports.** Use the `blob` reporter in CI, then run `npx playwright merge-reports --reporter html ./all-blob-reports` in a final job.
- **Pin the browser environment.** Use the official image, `mcr.microsoft.com/playwright`, with the tag that matches the installed version (`v<X.Y.Z>-noble`), or cache `~/.cache/ms-playwright` by Playwright version. Don't trust the browsers of a self-hosted machine.
- **Add the `junit` reporter** next to `blob`, so results show in the platform's own test view.
- **Retry only in CI**, for example `retries: process.env.CI ? 2 : 0`. A test that passes on retry still has a bug.
- **Keep evidence.** Record traces on first retry and upload reports, screenshots and videos even when tests fail, with a retention limit. A failure has to be solvable from them, without running it locally.
- **Split by stage.** Run `@smoke` on pull requests and the full suite (`@regression`) on merge or nightly.
- **Match the shards to the suite.** Too many only burn minutes.
- **Protect secrets.** Never commit `storageState` or credentials: create it in a setup job, or inject it from the platform's secrets or OIDC. Seed data through the API.
- **Run against a preview deploy,** never production, and make the job a required check before merging.

## GitHub Actions

- Matrix over `shardIndex` and `shardTotal`, with `fail-fast: false`.
- Upload each shard's `blob-report` with `if: ${{ !cancelled() }}`.
- The merge job uses `needs` and the same condition, downloads with `pattern: blob-report-*` and `merge-multiple: true`, then merges.

## Jenkins

- Run in the Playwright Docker image, with one `parallel` or `matrix` stage per shard.
- `stash` each blob report, then `unstash` them in a merge stage.
- Publish JUnit results and archive reports in `post { always { ... } }`.

## Azure DevOps

- Use `strategy: parallel` or a matrix over shards, in the Playwright container.
- Publish JUnit results with `PublishTestResults`, and pass blob reports between jobs with `PublishPipelineArtifact`.
- Gate the release with `environments` and approval checks, against a preview slot.

## Common failures

| Symptom | Fix |
|---|---|
| One shard takes much longer | `fullyParallel: true`, or split the large file |
| Merge fails on a missing report | Upload on failure too, and check that the shard ran |
| Passes locally, fails in CI | Match the browser image, then read the trace |
| CI minutes grow | Fewer shards, smoke tests on pull requests, `--last-failed` on reruns |
