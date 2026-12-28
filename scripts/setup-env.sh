#!/usr/bin/env bash
# Creates your .env from .env.sample.   (make setup, or make setup FORCE=1 to start over)
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV="$ROOT/.env"; SAMPLE="$ROOT/.env.sample"
say() { printf '%s\n' "$*"; }
die() { printf '❌ %s\n' "$*" >&2; exit 1; }

if git -C "$ROOT" rev-parse --git-dir >/dev/null 2>&1; then
  git -C "$ROOT" ls-files --error-unmatch .env >/dev/null 2>&1 && die ".env is tracked by git! Run: git rm --cached .env"
  git -C "$ROOT" check-ignore -q .env || die ".env is NOT git-ignored. Add '.env' to .gitignore first."
fi

if [ -f "$ENV" ] && [ "${1:-}" != --force ]; then
  say "ℹ️  .env already exists, leaving it alone (make setup FORCE=1 to start over)."
elif [ -t 0 ]; then
  say "🚢 Welcome aboard. The Mainline needs a few details."
  read -r -p "  Crew name (lowercase, e.g. ada): " student
  read -r -p "  Folder for practice repos [~/git-together-work]: " work; work="${work:-~/git-together-work}"
  read -r -p "  Working alone, without a partner? [y/N]: " alone
  case "$alone" in [yY]*) solo=1 ;; *) solo=0 ;; esac
  [[ "$student" =~ ^[a-z][a-z0-9]{1,15}$ ]] || die "Crew name must be 2-16 lowercase letters or digits, starting with a letter."
  [[ "$work" =~ ^[A-Za-z0-9_./~-]+$ ]] || die "Use a folder path without spaces or special characters."
  sed -e "s|^export STUDENT=.*|export STUDENT=$student|" -e "s|^export WORK=.*|export WORK=$work|" \
      -e "s|^export SOLO=.*|export SOLO=$solo|" "$SAMPLE" >"$ENV"
  say "📄 Created .env"
else
  cp "$SAMPLE" "$ENV"; say "📄 Copied .env.sample to .env. Edit it and fill in your values."
fi
# $LAB lets you jump back here from a practice repo
grep -q "^export LAB=" "$ENV" || printf '\n# This lab folder (cd "$LAB" brings you back here)\nexport LAB=%q\n' "$ROOT" >>"$ENV"
say "➡️  Next: source .env && make check"
