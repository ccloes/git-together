#!/usr/bin/env bash
# Checks that the tools this lab needs are installed. Runs when the dev container is created, and from `make check`.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
fix="Run: make prereqs"
for tool in git make python3 gh; do have "$tool" || die "$tool is not installed. $fix"; done
ver="$(git --version | sed -E 's/[^0-9]*([0-9]+\.[0-9]+).*/\1/')"
if [ "${ver%%.*}" -lt 2 ] || { [ "${ver%%.*}" = 2 ] && [ "${ver#*.}" -lt 28 ]; }; then
  die "git $ver is too old. This lab uses 'git switch' and 'git init -b', which need 2.28+. $fix"
fi
python3 -c 'import sys; sys.exit(sys.version_info < (3, 8))' || die "Python 3.8+ is needed. $fix"
say "✅ Tools: git $ver, $(python3 --version), $(gh --version | sed -n '1s/ (.*//p')"
[ -f "$ROOT/.env" ] || say "➡️  Next: make setup"
