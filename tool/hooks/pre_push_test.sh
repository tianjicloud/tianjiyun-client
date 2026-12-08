#!/usr/bin/env bash
set -euo pipefail
hook="$(cd "$(dirname "$0")" && pwd)/pre_push.sh"
sha=1111111111111111111111111111111111111111
fail() { echo "FAIL: $*" >&2; exit 1; }
echo "refs/heads/x $sha refs/heads/tianjiyun-dev 0" | bash "$hook" 2>/dev/null && fail 'ungated push to tianjiyun-dev passed'
echo "refs/heads/x $sha refs/heads/tianjiyun-dev 0" | TJ_MERGE_GATE_OK=$sha bash "$hook" || fail 'gated push rejected'
echo "refs/heads/x $sha refs/heads/tianjiyun-dev 0" | TJ_MERGE_GATE_OK=2222 bash "$hook" 2>/dev/null && fail 'gate for another commit passed'
echo "refs/heads/x $sha refs/heads/feature 0" | bash "$hook" || fail 'push to another branch rejected'
echo "refs/tags/v1 $sha refs/tags/v1 0" | bash "$hook" || fail 'tag push rejected'
echo 'pre_push_test: ok'
