#!/usr/bin/env bash
# The only way onto tianjiyun-dev: merge the branch in a scratch worktree, run the
# same checks CI runs, and push the merge only when every one passes. The
# pre-push hook (tool/hooks/pre_push.sh) rejects any other push to the branch.
#
#   tool/merge_gate.sh <branch>        check and, on success, push
#   tool/merge_gate.sh <branch> --dry  check only
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
target=tianjiyun-dev
branch="${1:?usage: tool/merge_gate.sh <branch> [--dry]}"
dry="${2:-}"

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

flutter pub get >/dev/null
bash tool/hooks/test.sh >/dev/null
dart format --output=none --set-exit-if-changed lib test tool plugins setup.dart
flutter analyze --no-fatal-infos
dart run tool/test.dart

merged="$(git rev-parse HEAD)"
echo "all checks passed for $merged"
if [[ "$dry" == --dry ]]; then exit 0; fi
TJ_MERGE_GATE_OK="$merged" git push origin "HEAD:refs/heads/$target"
