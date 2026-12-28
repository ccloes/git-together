#!/usr/bin/env bash
# Checks your tools, your settings, who git thinks you are, and your GitHub login.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
have git || die "git is not installed. Run: make prereqs"
ver="$(git --version | sed -E 's/[^0-9]*([0-9]+\.[0-9]+).*/\1/')"
if [ "${ver%%.*}" -lt 2 ] || { [ "${ver%%.*}" = 2 ] && [ "${ver#*.}" -lt 28 ]; }; then
  die "git $ver is too old. This lab uses 'git switch' and 'git init -b', which need 2.28+. Run: make prereqs"
fi
have python3 || die "python3 is not installed. Run: make prereqs"
python3 -c 'import sys; sys.exit(sys.version_info < (3, 8))' || die "Python 3.8+ is needed. Run: make prereqs"
say "✅ git $ver, $(python3 --version)"

require_student
case "$WORK/" in "$ROOT"/*) die "WORK ($WORK) is inside this repo. Pick a folder outside it in .env." ;; esac
say "✅ Crew name '$STUDENT', practice repos in $WORK$([ "$SOLO" = 1 ] && echo ' (solo mode)')"

name="$(git config --global user.name || true)"; email="$(git config --global user.email || true)"
[ -n "$name" ] && [ -n "$email" ] || die "git doesn't know who you are yet. README Step 1 has the two 'git config' commands."
say "✅ Your commits will say: $name <$email>"

if ! have gh; then die "The GitHub CLI (gh) is not installed. Run: make prereqs"; fi
if login="$(gh api user --jq .login 2>/dev/null)" && [ -n "$login" ]; then
  say "✅ Logged in to GitHub as $login"
else
  warn "Not logged in to GitHub yet. You need it from Quest 2 on: gh auth login"
fi
say "➡️  Next: Quest 1 (quests/1-commit.md)"
