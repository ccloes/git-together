#!/usr/bin/env bash
# verify.sh <quest> [answer]   Checks that you really did a quest, then awards the badge.
# It only reads your repos (plus one `git fetch`). It never commits, merges or pushes for you.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
require_student
award() { bash "$ROOT/scripts/quest.sh" award "$1"; }

enter() { # enter FOLDER "how to make it"
  # Compare real paths: inside some OTHER repo's subfolder, git would happily answer for that repo.
  cd "$WORK/$1" 2>/dev/null || die "No folder $WORK/$1 yet. $2"
  [ "$(git rev-parse --show-toplevel 2>/dev/null)" = "$(pwd -P)" ] || die "$WORK/$1 is not a git repo. $2"
  git rev-parse -q --verify HEAD >/dev/null || die "$WORK/$1 has no commits yet."
}
clean_tree() {
  [ -z "$(git status --porcelain)" ] || { git status --short; die "You have uncommitted changes (above). Commit them or restore them first."; }
}
not_mid_something() {
  local g; g="$(git rev-parse --git-dir)"
  [ ! -f "$g/BISECT_START" ] || die "You're still in the middle of a bisect. Finish it: git bisect reset"
  [ ! -f "$g/MERGE_HEAD" ] || die "You're still in the middle of a merge. Finish it (git commit) or cancel it (git merge --abort)."
  [ ! -f "$g/REVERT_HEAD" ] && [ ! -f "$g/CHERRY_PICK_HEAD" ] || die "You're still in the middle of a revert or cherry-pick. git status tells you how to finish."
}
pushed() {
  git fetch -q origin || die "Couldn't reach origin."
  [ "$(git rev-parse main)" = "$(git rev-parse origin/main)" ] || die "Your main and origin/main differ. Push your work: git push"
}
enter_ship() {
  enter ship "Quest 2 creates it."
  git fetch -q origin 2>/dev/null || die "Couldn't fetch from GitHub. Check: git remote -v, and gh auth status"
}
tests_pass_on_main() { # runs the app's tests on a clean copy of origin/main
  local t; t="$(mktemp -d)"
  git archive origin/main | tar -x -C "$t"
  if ! (cd "$t" && python3 -m unittest >"$t/result" 2>&1); then
    tail -15 "$t/result"; rm -rf "$t"; die "The app's tests fail on main (above). Fix it with another small pull request."
  fi
  rm -rf "$t"; say "✅ The app's tests pass on main"
}

case "${1:-}" in

commit)
  enter logbook "Start Quest 1: quests/1-commit.md"
  not_mid_something
  [ "$(git rev-list --count --no-merges HEAD)" -ge 4 ] || die "Your history has $(git rev-list --count --no-merges HEAD) ordinary commits. Keep going: the quest makes at least 4."
  say "✅ $(git rev-list --count HEAD) commits in your logbook"
  [ -n "$(git rev-list --merges HEAD)" ] || die "There's no merge commit on this branch yet. See step 1.5 (are you on main? git switch main)"
  say "✅ A merge commit with two parents: $(git log --merges -1 --format='%h %s' HEAD)"
  clean_tree; say "✅ Nothing left uncommitted"
  award commit ;;

pr)
  enter_ship
  have gh || die "The GitHub CLI is missing. Run: make prereqs"
  me="$(gh api user --jq .login 2>/dev/null)" || die "Not logged in to GitHub. Run: gh auth login"
  url="$(git config remote.origin.url)"
  slug="$(sed -E 's#^(https://[^/]*github\.com/|ssh://git@github\.com/|git@github\.com:)##; s#\.git$##; s#/$##' <<<"$url")"
  prs="$(gh api "repos/$slug/pulls?state=closed&per_page=100" --jq '.[] | select(.merged_at != null) | "\(.number) \(.user.login)"')" ||
    die "GitHub wouldn't show me $slug. Did you accept the invitation? https://github.com/$slug/invitations"
  # reviewed N WHO: WHO approved pull request N, and wrote at least one comment on it
  reviewed() {
    local ok said
    ok="$(gh api "repos/$slug/pulls/$1/reviews" --jq "[.[] | select(.user.login == \"$2\" and .state == \"APPROVED\")] | length")"
    said="$(gh api "repos/$slug/pulls/$1/reviews" --jq "[.[] | select(.user.login == \"$2\" and .body != \"\" and .body != null)] | length")"
    [ "$said" -gt 0 ] || said="$(gh api "repos/$slug/pulls/$1/comments" --jq "[.[] | select(.user.login == \"$2\")] | length")"
    [ "$ok" -gt 0 ] && [ "$said" -gt 0 ]
  }
  mine=""; theirs=""; my_merged=""
  partners="$(gh api "repos/$slug/collaborators" --jq '.[].login' 2>/dev/null | grep -vxF "$me" || true)"
  while read -r n who; do
    [ -n "$n" ] || continue
    if [ "$who" = "$me" ]; then
      my_merged="$n"
      for p in $partners; do if [ -z "$mine" ] && reviewed "$n" "$p"; then mine="$n (reviewed by $p)"; fi; done
    elif [ -z "$theirs" ] && reviewed "$n" "$me"; then theirs="$n by $who"; fi
  done <<<"$prs"
  [ -n "$my_merged" ] || die "None of your pull requests on $slug are merged yet."
  if [ "$SOLO" = 1 ]; then
    say "✅ Your pull request #$my_merged is merged (solo mode, so no review needed)"
  else
    [ -n "$mine" ] || die "You have a merged pull request, but your partner didn't both approve it and leave a comment. Make another small one and have them review it."
    say "✅ Your pull request #$mine is merged"
    [ -n "$theirs" ] || die "Now the other half: review your partner's pull request. Leave at least one comment, approve it, and get it merged."
    say "✅ You reviewed pull request #$theirs"
  fi
  git cat-file -e "origin/main:crew/$STUDENT.json" 2>/dev/null || die "crew/$STUDENT.json isn't on main. Your crew card's file name should match STUDENT in .env."
  say "✅ crew/$STUDENT.json is on main"
  tests_pass_on_main
  award pr ;;

collision)
  enter_ship
  not_mid_something
  email="$(git config user.email || true)"; found=""; waiting=""
  tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
  while read -r m p1 p2 _; do
    [ -n "$m" ] || continue
    base="$(git merge-base "$p1" "$p2")" || continue
    # Replay the merge of settings.py. git merge-file exits with the number of conflicts.
    git show "$base:settings.py" >"$tmp/base" 2>/dev/null && git show "$p1:settings.py" >"$tmp/a" 2>/dev/null &&
      git show "$p2:settings.py" >"$tmp/b" 2>/dev/null || continue
    if ! git merge-file -p -q "$tmp/a" "$tmp/base" "$tmp/b" >/dev/null 2>&1; then
      if git merge-base --is-ancestor "$m" origin/main; then found="$m"; break; else waiting="$m"; fi
    fi
  done < <(git log --all --merges --author="<$email>" --format='%H %P')
  if [ -z "$found" ]; then
    [ -z "$waiting" ] || die "You resolved a conflict in $(git rev-parse --short "$waiting"), but it isn't on main yet. Push it and merge the pull request (with 'Create a merge commit')."
    die "I can't find a merge by <$email> that had a conflict in settings.py. In this quest you and your partner each resolve one."
  fi
  say "✅ You resolved a real conflict: $(git log -1 --format='%h %s' "$found")"
  if git grep -qE '^(<<<<<<<|>>>>>>>)' origin/main; then
    git grep -nE '^(<<<<<<<|>>>>>>>)' origin/main; die "Conflict markers got committed (above). Remove them with another small pull request."
  fi
  say "✅ No conflict markers left on main"
  tests_pass_on_main
  award collision ;;

timewarp)
  enter timewarp "Run: make timewarp"
  not_mid_something
  bad="$(note timewarp bad)"; [ -n "$bad" ] || die "This isn't the lab's repo. Run: make timewarp"
  git merge-base --is-ancestor "$(note timewarp tip)" main || die "Commits that were already shared are gone from main. Others have them, so rewriting them hurts. Start over (make timewarp RESET=1) and undo with a new commit instead."
  say "✅ Shared history is intact"
  if [ "$(git show main:log.md | sed -n 1,3p)" != "$(git show "$(note timewarp tip):log.md")" ] || grep -q 'ghjkkk' log.md; then die "Mistake 1: the log is still not what Grace wrote."; fi
  say "✅ Mistake 1: the log is readable again"
  if ! grep -qx 'max_speed = 9' <<<"$(git show main:engine.conf)" || ! grep -qx 'coolant = on' <<<"$(git show main:engine.conf)"; then
    die "Mistake 2: the engine settings on main are still dangerous."; fi
  say "✅ Mistake 2: the engine is safe"
  [ "$(git rev-parse -q --verify main:route.md || true)" = "$(note timewarp map)" ] || die "Mistake 3: Grace's original route.md isn't on main."
  say "✅ Mistake 3: the route home is back"
  clean_tree; pushed; say "✅ Everything is pushed"
  award timewarp ;;

detective)
  enter detective "Run: make detective"
  [ -n "$(note detective made)" ] || die "This isn't the lab's repo. Run: make detective"
  [ -n "${2:-}" ] || die "Which commit broke the gauge?  make verify-detective ANSWER=<hash>"
  not_mid_something
  works() { [ "$(git show "$1:gauges.py" | python3 - fuel 45 90 2>/dev/null)" = "Fuel: 50%" ]; }
  c="$(git rev-parse -q --verify "$2^{commit}")" || die "There's no commit '$2' in this repo."
  git merge-base --is-ancestor "$c" main || die "That commit isn't on main."
  if works "$c"; then die "The gauge still works at $(git log -1 --format='%h (%s)' "$c"). The bug arrived later."; fi
  if ! works "$c^"; then die "The gauge was already broken before $(git log -1 --format='%h (%s)' "$c"). Look earlier."; fi
  say "✅ Found it: $(git log -1 --format='%h %s, by %an' "$c")"
  works main || die "Right commit! Now fix it on main with a new commit that undoes it. (Quest 4, mistake 2.)"
  say "✅ The gauge works again"
  [ "$(git show main:gauges.py | grep -cE '^    "[a-z]+": ')" -ge 23 ] || die "The gauge works, but later work was lost. Undo only the bad commit."
  say "✅ All 23 gauges are still there"
  clean_tree
  award detective ;;

incident)
  enter incident "Run: make incident"
  [ -n "$(note incident leak)" ] || die "This isn't the lab's repo. Run: make incident"
  book="$WORK/.key-office"
  if grep -q ' active leaked$' "$book"; then die "Someone can still send signals with our key right now. Stop that before anything else."; fi
  say "✅ The leaked key is dead"
  [ -n "${2:-}" ] || die "Which commit leaked it first?  make verify-incident ANSWER=<hash>"
  a="$(printf %s "$2" | tr '[:upper:]' '[:lower:]')"
  [ "${#a}" -ge 7 ] || die "Give at least 7 characters of the hash."
  [ "$(printf %s "${a:0:7}" | sha)" = "$(note incident leak)" ] || die "That's not the commit that first put the key in the repo."
  say "✅ You found where it leaked"
  not_mid_something
  if git ls-files --error-unmatch .env >/dev/null 2>&1; then die ".env is tracked by git. That's how the next leak starts: git rm --cached .env"; fi
  grep -q . <<<"$(git show main:.gitignore 2>/dev/null)" && git check-ignore -q .env || die "Nothing committed on main stops someone from adding .env to git."
  say "✅ Git ignores .env"
  key="$(sed -n 's/^\(export \)\{0,1\}BEACON_KEY=//p' .env 2>/dev/null | tr -d "\"' " | sed -n 1p || true)"
  [ -n "$key" ] || die "The beacon has no working key. It should get a new one from .env."
  grep -q "^$(printf %s "$key" | sha) active " "$book" || die "The office doesn't accept the key in .env. Try: make key-status KEY=<key>"
  [ -z "$(git log --all --format=%h -S"$key")" ] || die "Your NEW key has been committed too. Revoke it, get another, and keep it out of git."
  say "✅ A new key works, and it has never been in git"
  git cat-file -e main:INCIDENT.md 2>/dev/null || die "Write down what happened in INCIDENT.md and commit it."
  [ "$(git show main:INCIDENT.md | grep -c '[^[:space:]]')" -ge 5 ] || die "INCIDENT.md is short. Aim for five lines: what happened, when, impact, fix, prevention."
  if grep -q 'FAKE-BEACON-[0-9a-f]\{16\}' <<<"$(git show main:INCIDENT.md)"; then die "INCIDENT.md contains a full key. Describe it, don't paste it."; fi
  say "✅ The incident note is written"
  clean_tree; pushed; say "✅ Everything is pushed"
  award incident
  say "💡 The old key may still be in the history. That's OK: it opens nothing now." ;;

*) die "usage: verify.sh commit|pr|collision|timewarp|detective|incident [answer]" ;;
esac
