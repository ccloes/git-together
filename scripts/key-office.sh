#!/usr/bin/env bash
# The key office: a pretend service that issues, checks and revokes beacon keys (Quest 6).
# Like a real one, it stores only a hash of each key, so it cannot tell you a key you have lost.
#   key-office.sh status KEY | revoke KEY | new
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
BOOK="$WORK/.key-office"     # lines of: <sha256 of key> <active|revoked> <issued|leaked>
[ -f "$BOOK" ] || die "The key office is closed. Start Quest 6 first: make incident"

id=""
if [ "$1" != new ]; then
  [ -n "${2:-}" ] || die "Which key? Add KEY=<the key>"
  id="$(printf %s "$2" | sha)"
  grep -q "^$id " "$BOOK" || die "The office has never issued that key. Check for typos."
fi

case "$1" in
  status)
    read -r _ state kind < <(grep "^$id " "$BOOK")
    say "🏢 This key is: $state"
    if [ "$kind" = leaked ]; then
      say "   Last used:   03:12, by a ship we don't recognize"
      if [ "$state" = active ]; then say "   Whoever has this key can still use it."; else say "   Attempts since it was revoked: refused"; fi
    fi ;;
  revoke)
    sed "s/^$id active /$id revoked /" "$BOOK" >"$BOOK.new"; mv "$BOOK.new" "$BOOK"
    say "🏢 Revoked. That key will never work again." ;;
  new)
    key="FAKE-BEACON-$(od -An -N8 -tx1 /dev/urandom | tr -d ' \n')"
    say "$(printf %s "$key" | sha) active issued" >>"$BOOK"
    say "🏢 Your new key (shown once, we don't keep a copy):"; say "   $key" ;;
  *) die "usage: key-office.sh status KEY | revoke KEY | new" ;;
esac
