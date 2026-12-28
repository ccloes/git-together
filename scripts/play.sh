#!/usr/bin/env bash
# play.sh timewarp|detective|incident [1]   Builds a practice repo in $WORK. The 1 means start over.
# Spoilers inside! Do the quest first.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
require_student
NAME="${1:?}"; DIR="$WORK/$NAME"; ORIGIN="$WORK/.origins/$NAME.git"

if [ -e "$DIR" ]; then
  [ "${2:-}" = 1 ] || die "$DIR already exists. To throw it away and start over: make $NAME RESET=1"
  [ -f "$DIR/.git/practice" ] || die "$DIR was not made by this lab, so I won't delete it. Move it out of the way first."
  rm -rf "$DIR"
fi
rm -rf "$ORIGIN"; mkdir -p "$DIR" "$WORK/.origins"

# The ship's crew made these commits, not you, so your own git settings (name, signing, hooks) stay out of it.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
cd "$DIR" || exit 1
git init -q -b main
clock=1767250800   # each commit lands an hour after the one before
commit() { # commit "Author" "Message"
  clock=$((clock + 3600)); git add -A
  GIT_AUTHOR_NAME="$1" GIT_COMMITTER_NAME="$1" GIT_AUTHOR_EMAIL=crew@mainline.example \
  GIT_COMMITTER_EMAIL=crew@mainline.example GIT_AUTHOR_DATE="$clock +0000" GIT_COMMITTER_DATE="$clock +0000" \
    git commit -q -m "$2"
}
publish() { git init -q --bare -b main "$ORIGIN"; git remote add origin "$ORIGIN"; git push -q -u origin main; }

case "$NAME" in
timewarp)
  echo "Day 1: Left port. Sea calm." >log.md; commit Grace "Start the log"
  printf 'max_speed = 9\ncoolant = on\n' >engine.conf; commit Linus "Add engine settings"
  echo "Day 2: Dolphins!" >>log.md; commit Grace "Log day 2"
  printf 'max_speed = 900\ncoolant = off\n' >engine.conf; commit Linus "Go faster"
  bad="$(git rev-parse HEAD)"
  echo "Day 3: Strange smell from the engine room." >>log.md; commit Grace "Log day 3"
  publish
  printf '# Route home\n\n1. Keep the lighthouse on your left\n2. Turn at buoy %s\n3. Follow the gulls\n' "$((RANDOM % 900 + 100))" >route.md
  commit Grace "Chart the route home"
  map="$(git rev-parse HEAD:route.md)"
  git reset -q --hard HEAD~1
  echo "ghjkkkkkkkkk;;;;;;;  (the ship's cat walked over the keyboard)" >log.md
  printf 'bad=%s\nmap=%s\ntip=%s\n' "$bad" "$map" "$(git rev-parse HEAD)" >.git/practice
  ;;

detective)
  python3 "$ROOT/scripts/make-history.py" | while IFS=$'\t' read -r who message step; do
    python3 "$ROOT/scripts/make-history.py" "$step"
    commit "$who" "$message"
    # `commit` runs in this loop's subshell, so the clock keeps ticking between steps.
  done
  echo "made=1" >.git/practice
  ;;

incident)
  key="FAKE-BEACON-$(od -An -N8 -tx1 /dev/urandom | tr -d ' \n')"
  cat >beacon.py <<'P'
"""Sends the ship's position. Needs a beacon key from the key office."""

import hashlib
from pathlib import Path

HERE = Path(__file__).resolve().parent
OFFICE = HERE.parent / ".key-office"


def read_key():
    for name in ("beacon.conf", ".env"):
        path = HERE / name
        if path.exists():
            for line in path.read_text().splitlines():
                if line.startswith("BEACON_KEY="):
                    return line.split("=", 1)[1].strip().strip("\"'")
    return ""


key = read_key()
digest = hashlib.sha256(key.encode()).hexdigest()
if not key:
    print("No key. Put BEACON_KEY=<key> in a file called .env")
elif f"{digest} active" in OFFICE.read_text():
    print("Position sent. The office accepted our key.")
else:
    print("REFUSED. The office says this key is not valid.")
P
  printf '# Beacon\n\nRun `python3 beacon.py` to send our position.\n' >README.md
  commit Grace "Add the beacon"
  printf 'INTERVAL=60\n' >beacon.conf; commit Linus "Send our position every minute"
  printf 'INTERVAL=60\nBEACON_KEY=%s\n' "$key" >beacon.conf; commit Linus "Quick test, seems to work"
  leak="$(git rev-parse HEAD)"
  printf 'INTERVAL=30\nBEACON_KEY=%s\n' "$key" >beacon.conf; commit Grace "Send twice a minute"
  printf '\nThe interval is in seconds.\n' >>README.md; commit Grace "Explain the interval"
  printf 'INTERVAL=30\n' >beacon.conf; commit Linus "Tidy config"
  printf '\nAsk Linus if it breaks.\n' >>README.md; commit Grace "Say who to ask"
  publish
  printf '%s active leaked\n' "$(printf %s "$key" | sha)" >"$WORK/.key-office"
  printf 'leak=%s\n' "$(printf %s "${leak:0:7}" | sha)" >.git/practice
  ;;
*) die "usage: play.sh timewarp|detective|incident [1]" ;;
esac
say "🚢 Ready: $DIR"
say "➡️  cd $DIR"
