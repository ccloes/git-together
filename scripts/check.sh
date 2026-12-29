#!/usr/bin/env bash
# Checks your tools, your settings, who git thinks you are, and your GitHub login.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
bash "$ROOT/scripts/verify-env.sh"

require_student
case "$WORK/" in "$ROOT"/*) die "WORK ($WORK) is inside this repo. Pick a folder outside it in .env." ;; esac
[ -z "${LAB:-}" ] || [ "$LAB" -ef "$ROOT" ] || die "Your .env was made somewhere else (LAB=$LAB). Run: make setup FORCE=1"
say "✅ Crew name '$STUDENT', practice repos in $WORK$([ "$SOLO" = 1 ] && echo ' (solo mode)')"

name="$(git config --global user.name || true)"; email="$(git config --global user.email || true)"
[ -n "$name" ] && [ -n "$email" ] || die "git doesn't know who you are yet. README Step 1 has the two 'git config' commands."
say "✅ Your commits will say: $name <$email>"

if login="$(gh api user --jq .login 2>/dev/null)" && [ -n "$login" ]; then
  say "✅ Logged in to GitHub as $login"
else
  warn "Not logged in to GitHub yet. You need it from Quest 2 on: gh auth login"
fi
say "➡️  Next: Quest 1 (quests/1-commit.md)"
