# Manual CD triggers Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A pull request to `main` runs CI only. QA and Release start only from **Run workflow**.

**Architecture:** Keep `ci.yml` and `blocking-comments.yml` unchanged. Switch `qa.yml` and `release.yml` from `pull_request` to `workflow_dispatch`. Replace every pull-request field those two files still read, because a manual run has no pull request.

**Tech Stack:** GitHub Actions YAML, existing Fastlane lanes, Flutter `3.50.3`.

## Global Constraints

- A pull request to `main` runs CI only. QA and Release start only when a person clicks **Run workflow**.
- `qa.yml` and `release.yml` drop the `pull_request` trigger and add `workflow_dispatch` only.
- Those two files must not read `github.event.pull_request`.
- Remove the job `if` that compares `pull_request.head.repo` with this repository.
- Key concurrency by `github.ref`, not by pull-request number.
- QA notes and Slack text use `github.sha` and `github.ref_name`.
- QA `gh release create --target` uses `github.sha`.
- Fastlane lanes, repository secrets, and Flutter `3.50.3` stay unchanged.
- The iOS Release job stays `if: false`.
- Do not change `ci.yml` or `blocking-comments.yml`.
- Do not commit and do not push unless the user asks.
- Learning guardrails apply before any YAML edit.

---

### Task 1: Fail a trigger check against the current files

**Files:**
- Create: `docs/superpowers/plans/check-manual-cd-triggers.sh`
- Test: the same script

**Interfaces:**
- Consumes: current `.github/workflows/qa.yml` and `.github/workflows/release.yml`
- Produces: a script that exits `1` while those files still use `pull_request`

- [ ] **Step 1: Write the failing check**

Create `docs/superpowers/plans/check-manual-cd-triggers.sh` with this content:

```bash
#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/../../.." && pwd)"
qa="${root}/.github/workflows/qa.yml"
release="${root}/.github/workflows/release.yml"
ci="${root}/.github/workflows/ci.yml"
blocking="${root}/.github/workflows/blocking-comments.yml"

fail() {
  echo "$1"
  exit 1
}

for file in "$qa" "$release"; do
  grep -q '^  workflow_dispatch:$' "$file" || fail "${file} is missing workflow_dispatch."
  if grep -q '^  pull_request:$' "$file"; then
    fail "${file} still starts on pull_request."
  fi
  if grep -q 'github.event.pull_request' "$file"; then
    fail "${file} still reads github.event.pull_request."
  fi
  if grep -q 'github.head_ref' "$file"; then
    fail "${file} still reads github.head_ref."
  fi
done

grep -q 'group: qa-${{ github.ref }}' "$qa" || fail "qa.yml concurrency is not keyed by github.ref."
grep -q 'group: release-${{ github.ref }}' "$release" || fail "release.yml concurrency is not keyed by github.ref."
grep -q -- '--target "${{ github.sha }}"' "$qa" || fail "qa.yml release target is not github.sha."
grep -q 'BRANCH: ${{ github.ref_name }}' "$qa" || fail "qa.yml Slack branch is not github.ref_name."
grep -q 'SHA: ${{ github.sha }}' "$qa" || fail "qa.yml Slack SHA is not github.sha."

grep -q '^  pull_request:$' "$ci" || fail "ci.yml lost the pull_request trigger."
grep -q '^  pull_request:$' "$blocking" || fail "blocking-comments.yml lost the pull_request trigger."

echo "Manual CD trigger check passed."
```

- [ ] **Step 2: Run the check and confirm it fails**

Run:

```bash
bash docs/superpowers/plans/check-manual-cd-triggers.sh
```

Expected: exit code `1`, and a line that `qa.yml` is missing `workflow_dispatch`.

- [ ] **Step 3: Commit**

Skip this step unless the user asks for a commit.

---

### Task 2: Switch QA to a manual run

**Files:**
- Modify: `.github/workflows/qa.yml`
- Test: `docs/superpowers/plans/check-manual-cd-triggers.sh`

**Interfaces:**
- Consumes: Task 1 check script
- Produces: `qa.yml` that starts only on `workflow_dispatch` and reads `github.sha` and `github.ref_name`

- [ ] **Step 1: Replace the QA trigger, concurrency, and job guard**

In `.github/workflows/qa.yml`, replace lines 1-19 with:

```yaml
name: QA

on:
  workflow_dispatch:

permissions:
  contents: write

concurrency:
  group: qa-${{ github.ref }}
  cancel-in-progress: true

jobs:
  apk:
    name: Dev APK
    runs-on: ubuntu-latest
    steps:
```

- [ ] **Step 2: Replace the QA release target and notes**

In the **Publish the QA prerelease** step, replace the `gh release create` block with:

```yaml
          gh release create "$TAG" "$apk" \
            --repo "$GITHUB_REPOSITORY" \
            --target "${{ github.sha }}" \
            --prerelease \
            --title "Bookish-Dev ${VERSION}" \
            --notes "QA APK for branch ${{ github.ref_name }} at ${{ github.sha }}."
```

- [ ] **Step 3: Replace the Slack branch and SHA**

In the **Post the download URL to Slack** step, set:

```yaml
          BRANCH: ${{ github.ref_name }}
          SHA: ${{ github.sha }}
```

Leave the rest of that step unchanged.

- [ ] **Step 4: Confirm QA no longer mentions a pull request**

Run:

```bash
grep -n 'pull_request\|head_ref' .github/workflows/qa.yml
```

Expected: no matches.

- [ ] **Step 5: Commit**

Skip this step unless the user asks for a commit.

---

### Task 3: Switch Release to a manual run

**Files:**
- Modify: `.github/workflows/release.yml`
- Test: `docs/superpowers/plans/check-manual-cd-triggers.sh`

**Interfaces:**
- Consumes: Task 1 check script
- Produces: `release.yml` that starts only on `workflow_dispatch`

- [ ] **Step 1: Replace the Release trigger, concurrency, and Android job guard**

In `.github/workflows/release.yml`, replace lines 1-19 with:

```yaml
name: Release

on:
  workflow_dispatch:

permissions:
  contents: read

concurrency:
  group: release-${{ github.ref }}
  cancel-in-progress: true

jobs:
  android:
    name: Play internal draft
    runs-on: ubuntu-latest
    steps:
```

Leave the iOS job `if: false` unchanged.

- [ ] **Step 2: Confirm Release no longer mentions a pull request**

Run:

```bash
grep -n 'pull_request\|head_ref' .github/workflows/release.yml
```

Expected: no matches.

- [ ] **Step 3: Run the full trigger check**

Run:

```bash
bash docs/superpowers/plans/check-manual-cd-triggers.sh
```

Expected: `Manual CD trigger check passed.`

- [ ] **Step 4: Confirm CI and blocking comments still start on a pull request**

Run:

```bash
grep -n '^on:\|^  pull_request:\|^  workflow_dispatch:' .github/workflows/ci.yml .github/workflows/blocking-comments.yml .github/workflows/qa.yml .github/workflows/release.yml
```

Expected:
- `ci.yml` still has `pull_request`
- `blocking-comments.yml` still has `pull_request`
- `qa.yml` and `release.yml` have `workflow_dispatch` and no `pull_request`

- [ ] **Step 5: Commit**

Skip this step unless the user asks for a commit.

---

### Task 4: Leave the live GitHub check to the user

**Files:**
- None

**Interfaces:**
- Consumes: the edited workflow files on the branch that GitHub will run
- Produces: a user check after those files are on `main`

GitHub shows **Run workflow** only after the updated files are on the default branch. This plan does not push.

- [ ] **Step 1: Tell the user the local work is done**

Report that `qa.yml` and `release.yml` now start only on `workflow_dispatch`.

- [ ] **Step 2: Give the user the live check**

After the files are on `main`:

1. Open a pull request to `main`.
2. Confirm **CI** runs and **QA** / **Release** do not.
3. Open **Actions → QA → Run workflow**, pick the branch, and confirm a dev APK run starts.
4. Open **Actions → Release → Run workflow** only when a Play internal draft is intended.

Do not start **Release** as a test unless the user asks. That job uploads to Play.
