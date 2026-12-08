#!/usr/bin/env bash
# Rejects pushes to tianjiyun-dev that did not come through tool/merge_gate.sh,
# which runs the full checks first. Install: tool/hooks/install.sh
set -euo pipefail
while read -r local_ref local_sha remote_ref _; do
  [[ "$remote_ref" == refs/heads/tianjiyun-dev ]] || continue
  [[ "$local_sha" =~ ^0+$ ]] && { echo 'deleting tianjiyun-dev is not allowed' >&2; exit 1; }
  if [[ "${TJ_MERGE_GATE_OK:-}" != "$local_sha" ]]; then
    echo "push to tianjiyun-dev rejected: merge with tool/merge_gate.sh <branch>, which runs the tests first" >&2
    exit 1
  fi
done
