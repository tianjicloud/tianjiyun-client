#!/usr/bin/env bash
# Customer release notes live in RELEASE_NOTES.md, one "## vX.Y.Z" section per
# version. The annotated tag message must equal that section, and CI publishes it
# as the release body that the in-app update dialog shows.
#
#   tool/release_notes.sh extract vX.Y.Z     print the section body
#   tool/release_notes.sh check vX.Y.Z       section exists, non-empty, no technical details
#   tool/release_notes.sh verify-tag vX.Y.Z  annotated tag message equals the section
#   tool/release_notes.sh tag [--push]       tag the pubspec version with its section
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
notes="$root/RELEASE_NOTES.md"

die() { echo "error: $*" >&2; exit 1; }

extract() {
  local tag="$1"
  [[ -f "$notes" ]] || die "RELEASE_NOTES.md is missing"
  awk -v head="## $tag" '
    $0 == head { on = 1; next }
    on && /^## / { exit }
    on { print }
  ' "$notes" | sed -e '/./,$!d' | sed -e ':a' -e '/^\n*$/{$d;N;ba' -e '}'
}

check() {
  local tag="$1" body
  body="$(extract "$tag")"
  [[ -n "$body" ]] || die "RELEASE_NOTES.md has no notes for $tag; write the customer notes before tagging"
  grep -qE '^- ' <<<"$body" || die "$tag notes need at least one '- ' bullet"
  local hits
  hits="$(grep -niE '([0-9]{1,3}\.){3}[0-9]{1,3}|[a-z0-9-]+\.(org|top|net|com|de5|cn|io|dev)\b|https?://|:[0-9]{2,5}\b|\b[0-9a-f]{7,40}\b|hysteria|hy2|reality|vless|vmess|trojan|anytls|shadowsocks|tuic|wireguard|mihomo|clash|sing-box|xray|v2bx|xboard|tun\b|dns|sni|tls|quic|cdn|cloudflare|webshare|api\b|token|commit|refactor|provider|isolate|flutter|go\b' <<<"$body" || true)"
  [[ -z "$hits" ]] || die "$tag notes contain technical details; describe the effect for customers instead:
$hits"
}

verify_tag() {
  local tag="$1" message body
  git -C "$root" cat-file -t "$tag" 2>/dev/null | grep -qx tag || die "$tag is not an annotated tag; use tool/release_notes.sh tag"
  message="$(git -C "$root" tag -l --format='%(contents)' "$tag" | sed -e '/^-----BEGIN PGP SIGNATURE-----/,$d' | sed -e ':a' -e '/^\n*$/{$d;N;ba' -e '}')"
  body="$(extract "$tag")"
  [[ "$message" == "$body" ]] || die "$tag message differs from RELEASE_NOTES.md; retag with tool/release_notes.sh tag"
}

case "${1:-}" in
  extract) extract "${2:?tag}" ;;
  check) check "${2:?tag}" ;;
  verify-tag) check "${2:?tag}"; verify_tag "$2" ;;
  tag)
    version="$(sed -n 's/^version: *\([^+]*\).*/\1/p' "$root/pubspec.yaml")"
    tag="v$version"
    check "$tag"
    git -C "$root" diff --quiet HEAD -- RELEASE_NOTES.md pubspec.yaml || die "commit RELEASE_NOTES.md and pubspec.yaml first"
    git -C "$root" rev-parse -q --verify "refs/tags/$tag" >/dev/null && die "$tag already exists"
    git -C "$root" tag -a "$tag" -F <(extract "$tag")
    verify_tag "$tag"
    echo "tagged $tag"
    if [[ "${2:-}" == "--push" ]]; then git -C "$root" push origin "$tag"; fi
    ;;
  *) sed -n '2,10p' "$0" >&2; exit 64 ;;
esac
