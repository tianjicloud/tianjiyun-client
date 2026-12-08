#!/usr/bin/env bash
# Copies the pre-push gate into the shared hooks directory, so every worktree of
# this clone gets it, including ones on branches older than the gate.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
hooks="$(git -C "$here" rev-parse --git-common-dir)/hooks"
install -m 0755 "$here/pre_push.sh" "$hooks/pre-push"
echo "installed $hooks/pre-push"
