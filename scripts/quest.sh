#!/usr/bin/env bash
# quest.sh            show your badges
# quest.sh award NAME record a badge (called by verify.sh)
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
DIR="$ROOT/.quest"
ORDER=(commit pr collision timewarp detective incident)
title() { # (a case statement instead of an associative array: macOS ships bash 3.2)
  case "$1" in
    commit)    echo "📓 Log Keeper      : built a history with a branch and a merge" ;;
    pr)        echo "🤝 Crewmate        : got a change reviewed and merged, and reviewed one" ;;
    collision) echo "🧭 Calm Navigator  : resolved a real merge conflict" ;;
    timewarp)  echo "⏳ Time Traveler   : undid three kinds of mistake" ;;
    detective) echo "🔍 Detective       : found one bad commit among 50" ;;
    incident)  echo "🔑 Key Keeper      : handled a leaked key in the right order" ;;
    *) die "unknown badge: $1" ;;
  esac
}
case "${1:-show}" in
  award)
    t="$(title "${2:?badge name}")"; mkdir -p "$DIR"
    [ -f "$DIR/$2" ] || { touch "$DIR/$2"; say ""; say "🏅 BADGE UNLOCKED: $t"; say ""; } ;;
  show)
    say "🎮 Your quest log${STUDENT:+ ($STUDENT)}"; n=0
    for b in "${ORDER[@]}"; do
      if [ -f "$DIR/$b" ]; then say "  ✅ $(title "$b")"; n=$((n + 1)); else say "  ⬜ $(title "$b")"; fi
    done
    say "  $n/${#ORDER[@]} badges"
    if [ "$n" = "${#ORDER[@]}" ]; then say "  ⚓ You are a full member of the Mainline's crew."; fi ;;
  *) die "usage: quest.sh [show|award NAME]" ;;
esac
