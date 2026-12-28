#!/usr/bin/env bash
# Shared helpers. Sourced by the other scripts.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

say()  { printf '%s\n' "$*"; }
die()  { printf '❌ %s\n' "$*" >&2; exit 1; }
warn() { printf '⚠️  %s\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }

# shellcheck disable=SC1091
[ -f "$ROOT/.env" ] && { set -a; . "$ROOT/.env"; set +a; }
WORK="${WORK:-$HOME/git-together-work}"
WORK="${WORK/#\~/$HOME}"
SOLO="${SOLO:-0}"

require_student() {
  { [[ "${STUDENT:-}" =~ ^[a-z][a-z0-9]{1,15}$ ]] && [ "$STUDENT" != "yourname" ]; } ||
    die "STUDENT is not set. Run: make setup"
}

sha() { if have sha256sum; then sha256sum | cut -d' ' -f1; else shasum -a 256 | cut -d' ' -f1; fi; }

# Practice repos keep a small note in .git/practice (name=value lines).
note() { sed -n "s/^$2=//p" "$WORK/$1/.git/practice" 2>/dev/null; }
