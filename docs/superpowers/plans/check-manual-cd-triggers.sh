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
