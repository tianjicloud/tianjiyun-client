#!/usr/bin/env bash
# The only way onto tianjiyun-dev: merge the branch in a scratch worktree, run the
# same checks CI runs, and push the merge only when every one passes. The
# pre-push hook (tool/hooks/pre_push.sh) rejects any other push to the branch.
#
#   tool/merge_gate.sh <branch>               check here and, on success, push
#   tool/merge_gate.sh <branch> --dry         check here only
#   tool/merge_gate.sh <branch> --ci <run-id> push on a passed CI run instead
#
# --ci keeps the full checks off the development machine: the tianjiyun-release
# run must have checked the branch's exact head, and the branch must already
# contain tianjiyun-dev, so the merge holds exactly the tree CI checked.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
target=tianjiyun-dev
branch="${1:?usage: tool/merge_gate.sh <branch> [--dry | --ci <run-id>]}"
dry="${2:-}"
ci_run=""
if [[ "$dry" == --ci ]]; then
  ci_run="${3:?--ci needs the id of a tianjiyun-release run}"
  dry=""
fi

git -C "$root" fetch -q origin
scratch="$(mktemp -d "${TMPDIR:-/tmp}/merge-gate.XXXXXX")"
cleanup() { git -C "$root" worktree remove --force "$scratch" >/dev/null 2>&1 || true; }
trap cleanup EXIT
git -C "$root" worktree add -q --detach "$scratch" "origin/$target"
cd "$scratch"
git merge -q --no-ff --no-edit "$branch" || { echo "merge conflict: rebase $branch onto origin/$target first" >&2; exit 1; }
git submodule update -q --init plugins/prism_ui core/Clash.Meta

author="$(git log --format='%an <%ae>' "origin/$target..HEAD" | sort -u)"
if grep -qv '^天机云 Tianji Cloud <business@tianjiyun.org>$' <<<"$author"; then
  echo "commits by another identity; reset them to 天机云 Tianji Cloud first:" >&2
  echo "$author" >&2
  exit 1
fi
if git log --format=%B "origin/$target..HEAD" | grep -qi '^co-authored-by:'; then
  echo "a commit carries a Co-authored-by trailer" >&2
  exit 1
fi

if [[ -n "$ci_run" ]]; then
  head="$(git -C "$root" rev-parse "$branch")"
  git -C "$root" merge-base --is-ancestor "origin/$target" "$head" ||
    { echo "--ci: $branch does not contain origin/$target; merge it in and run CI again" >&2; exit 1; }
  git diff --quiet "$head" HEAD ||
    { echo "--ci: the merge differs from the tree CI checked" >&2; exit 1; }
  run="$(gh run view "$ci_run" -R tianjicloud/tianjiyun-client \
    --json workflowName,headSha,jobs \
    -q '"\(.workflowName) \(.headSha) \([.jobs[]|select(.name=="checks")|.conclusion]|join(","))"')"
  if [[ "$run" != "tianjiyun-release $head success" ]]; then
    echo "--ci: run $ci_run is not a passed check of $head: $run" >&2
    exit 1
  fi
  echo "checks passed in CI run $ci_run for $head"
else
  flutter pub get >/dev/null
  bash tool/hooks/test.sh >/dev/null
  dart format --output=none --set-exit-if-changed lib test tool plugins setup.dart
  flutter analyze --no-fatal-infos
  dart run tool/test.dart
fi

merged="$(git rev-parse HEAD)"
echo "all checks passed for $merged"
if [[ "$dry" == --dry ]]; then exit 0; fi
TJ_MERGE_GATE_OK="$merged" git push origin "HEAD:refs/heads/$target"
