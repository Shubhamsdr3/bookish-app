# Manual CD triggers

Date: 2026-12-21

## Goal

A pull request to `main` runs CI only. QA and Release start only when a person clicks **Run workflow** in GitHub Actions.

## Current behaviour

- `ci.yml` runs on a pull request to `main` and on a push to `main`.
- `qa.yml` runs on a pull request to `main`. It builds the dev APK, publishes a prerelease, and posts to Slack.
- `release.yml` runs on a pull request to `main`. It uploads a Play internal draft. The iOS job stays off.
- `blocking-comments.yml` runs on pull-request review events.

## Target behaviour

- `ci.yml` stays as it is.
- `blocking-comments.yml` stays as it is.
- `qa.yml` and `release.yml` drop the `pull_request` trigger.
- `qa.yml` and `release.yml` add `workflow_dispatch` only.

## Manual-run contract

A `workflow_dispatch` run has no pull request. The workflows must not read `github.event.pull_request`.

- Remove the job `if` that compares `pull_request.head.repo` with this repository. Only a person with write access can start **Run workflow**.
- Key concurrency by `github.ref`, not by pull-request number.
- QA notes and Slack text use `github.sha` and `github.ref_name`.
- QA checkout target for `gh release create` uses `github.sha`.

## Unchanged

- Fastlane lanes, repository secrets, and Flutter `3.50.3`.
- The iOS Release job stays `if: false` until the iOS secrets exist.
- No commit and no push unless the user asks.

## How to start CD after this lands on `main`

1. Open the repository **Actions** tab.
2. Select **QA** or **Release**.
3. Click **Run workflow**.
4. Pick the branch.
5. Click **Run workflow** again.

## Out of scope

- Changing CI to skip the push-to-`main` run.
- Restoring `v*` tag releases.
- Turning the iOS job on.
- Adding a Codemagic-style screen outside GitHub Actions.
