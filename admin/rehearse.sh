#!/usr/bin/env bash
# Plays the whole lab as two students, Ada (Captain) and Bob (First Mate), in a temporary folder.
# GitHub is replaced by a local bare repo plus a stand-in `gh`, so this does NOT test GitHub itself.
# Checks right answers and common wrong ones. Needs git, make, python3, jq.
set -euo pipefail
LAB="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
command -v jq >/dev/null || { echo "❌ rehearse needs jq (brew install jq / sudo apt-get install jq)"; exit 1; }
T="$(mktemp -d)"; T="$(cd "$T" && pwd -P)"
code=0; trap 'code=$?; if [ $code = 0 ]; then rm -rf "$T"; else echo "❌ Rehearsal stopped. Left for inspection: $T"; fi' EXIT
passes=0
unset STUDENT WORK SOLO
export GIT_CONFIG_NOSYSTEM=1

# Stand-in for `gh api PATH [--jq FILTER]`: answers from JSON files in $T/github
mkdir -p "$T/bin" "$T/github"
cat >"$T/bin/gh" <<'G'
#!/usr/bin/env bash
[ "$1" = api ] || exit 1
path="${2%%\?*}"; filter=.; [ "${3:-}" = --jq ] && filter="$4"
if [ "$path" = user ]; then printf '{"login":"%s"}' "$GH_ME" | jq -r "$filter"; exit; fi
file="$GH_FAKE/${path#repos/cap/our-ship/}.json"
[ -f "$file" ] || { echo "gh: Not Found ($path)" >&2; exit 1; }
jq -r "$filter" "$file"
G
chmod +x "$T/bin/gh"
export PATH="$T/bin:$PATH" GH_FAKE="$T/github"
api() { mkdir -p "$(dirname "$GH_FAKE/$1")"; cat >"$GH_FAKE/$1.json"; }

for who in ada bob; do
  mkdir -p "$T/$who/home"
  # A copy of the lab for each student, without your own .env and badges
  (cd "$LAB" && tar --exclude=./.git --exclude=./.env --exclude=./.quest -cf - .) | (mkdir "$T/$who/lab" && cd "$T/$who/lab" && tar xf -)
  sed -e "s|=yourname|=$who|" -e "s|^export WORK=.*|export WORK=$T/$who/work|" "$LAB/.env.sample" >"$T/$who/lab/.env"
  mkdir "$T/$who/work"
done
be() { me="$1"; export HOME="$T/$1/home" GH_ME="$2"; W="$T/$1/work"; }
be ada cap; git config --global user.name Ada; git config --global user.email ada@example.com
# The pretend GitHub address leads to a local folder
git config --global url."$T/origin.git".insteadOf https://github.com/cap/our-ship.git
be bob mate; git config --global user.name Bob; git config --global user.email bob@example.com
git config --global url."$T/origin.git".insteadOf https://github.com/cap/our-ship.git

lab()  { make -s --no-print-directory -C "$T/$me/lab" "$@"; }
yes_() { local out; if out="$(lab "$@" 2>&1)"; then passes=$((passes + 1)); echo "  ✅ $me: make $1 passes"; else echo "$out"; echo "❌ $me: make $* should have passed"; exit 1; fi; }
no_()  { # no_ "expected words" target...
  local want="$1" out; shift
  if out="$(lab "$@" 2>&1)"; then echo "$out"; echo "❌ $me: make $* should have been refused"; exit 1; fi
  grep -qF "$want" <<<"$out" || { echo "$out"; echo "❌ $me: make $* was refused, but without saying: $want"; exit 1; }
  passes=$((passes + 1)); echo "  ✅ $me: make $1 refuses ($want)"
}
q() { "$@" >/dev/null 2>&1; }
setline() { sed "s|^$1 = .*|$1 = \"$2\"|" settings.py >s.tmp && mv s.tmp settings.py; }

echo "Setup"
be ada cap; yes_ check; be bob mate; yes_ check
be ada cap

echo "Quest 1"
no_ "Start Quest 1" verify-commit
cd "$W"; q git init -b main logbook; cd logbook
echo one >log.md; git add log.md; git commit -qm "Start my log"
echo two >>log.md; echo biscuits >todo.md; git add log.md; git commit -qm "Log day 2"
git add todo.md; git commit -qm "Add a to-do list"
q git switch -c night-shift; echo comet >night.md; git add night.md; git commit -qm "Log the comet"
q git switch main; echo three >>log.md; git commit -qam "Log day 3"
no_ "no merge commit" verify-commit
q git merge --no-edit night-shift
echo oops >>log.md; no_ "uncommitted changes" verify-commit; git restore log.md
yes_ verify-commit

echo "Quest 2"
no_ "Quest 2 creates it" verify-pr
q git init --bare -b main "$T/origin.git"
cp -r "$T/ada/lab/app" "$W/ship"; cd "$W/ship"; q git init -b main; git add .; git commit -qm "Launch the status board"
git remote add origin https://github.com/cap/our-ship.git; q git push -u origin main
be bob mate; q git clone https://github.com/cap/our-ship.git "$W/ship"
echo '[{"login":"cap"},{"login":"mate"}]' | api collaborators
echo '[]' | api pulls
no_ "None of your pull requests" verify-pr
for who in ada bob; do
  if [ $who = ada ]; then be ada cap; else be bob mate; fi
  cd "$W/ship"; q git switch -c "add-$who"
  printf '{"name": "%s", "role": "Officer", "status": "Aboard"}\n' "$who" >"crew/$who.json"
  python3 -m unittest >/dev/null 2>&1
  git add "crew/$who.json"; git commit -qm "Add $who to the crew"; q git push -u origin "add-$who"
done
land() { # land BRANCH: what GitHub's "Merge pull request" button does
  local d="$T/github-merge"; rm -rf "$d"; q git clone "$T/origin.git" "$d"
  git -C "$d" -c user.name=GitHub -c user.email=noreply@github.com merge -q --no-ff -m "Merge pull request from $1" "origin/$1"
  q git -C "$d" push origin main
}
land add-ada; land add-bob
echo '[{"number":1,"merged_at":"2026-01-01","user":{"login":"cap"}},{"number":2,"merged_at":"2026-01-01","user":{"login":"mate"}},{"number":3,"merged_at":null,"user":{"login":"cap"}}]' | api pulls
for n in 1 2; do echo '[]' | api pulls/$n/reviews; echo '[]' | api pulls/$n/comments; done
be ada cap; no_ "didn't both approve" verify-pr
echo '[{"user":{"login":"mate"},"state":"APPROVED","body":""}]' | api pulls/1/reviews
no_ "didn't both approve" verify-pr        # approved without a word
echo '[{"user":{"login":"mate"}}]' | api pulls/1/comments
no_ "the other half" verify-pr
echo '[{"user":{"login":"cap"},"state":"APPROVED","body":"Short and clear"}]' | api pulls/2/reviews
yes_ verify-pr; be bob mate; yes_ verify-pr

echo "Quest 3"
collide() { # collide KEY FIRST SECOND: both change KEY, FIRST merges, SECOND resolves
  local key="$1" b; b="$(tr '[:upper:]' '[:lower:]' <<<"$key")"
  for who in "$2" "$3"; do be "$who" "$([ "$who" = ada ] && echo cap || echo mate)"
    cd "$W/ship"; q git switch main; q git pull; q git switch -c "$b-$who"
    setline "$key" "$who's words"; git commit -qam "Change the $b"; q git push -u origin "$b-$who"; done
  land "$b-$2"
  cd "$W/ship"; q git fetch
  if q git merge origin/main; then echo "❌ expected a conflict"; exit 1; fi
}
be ada cap; no_ "can't find a merge" verify-collision
collide MOTTO bob ada
no_ "middle of a merge" verify-collision
sed -e '/^<<<<<<</d' -e '/^=======/d' -e '/^>>>>>>>/d' -e "/^MOTTO = \"bob/d" settings.py >s.tmp; mv s.tmp settings.py
python3 -m unittest >/dev/null 2>&1; git add settings.py; git commit -q --no-edit
no_ "isn't on main yet" verify-collision
q git push; land motto-ada; yes_ verify-collision
be bob mate; no_ "can't find a merge" verify-collision
collide ALERT ada bob
git add settings.py; git commit -q --no-edit; q git push; land alert-bob     # markers left in on purpose
no_ "Conflict markers" verify-collision
q git switch main; q git pull; sed -e '/^<<<<<<</d' -e '/^=======/d' -e '/^>>>>>>>/d' settings.py >s.tmp; mv s.tmp settings.py
git commit -qam "Remove markers"; q git push; yes_ verify-collision

echo "Quest 4"
be ada cap; no_ "Run: make timewarp" verify-timewarp
git config --global commit.gpgsign true; git config --global user.signingkey nobody   # as after the GPG lab
lab timewarp >/dev/null; lab detective >/dev/null; lab incident >/dev/null
git config --global --unset commit.gpgsign
no_ "already exists" timewarp
cd "$W/timewarp"; bad="$(git log --format=%h --grep='Go faster')"
[ -z "$(git log --oneline --grep='Chart the route')" ] || { echo "❌ the lost commit is not lost"; exit 1; }
no_ "Mistake 1" verify-timewarp
q git revert --no-edit "$bad"        # works even while the log is still scribbled on
git restore log.md
no_ "Mistake 3" verify-timewarp
lost="$(git reflog | awk '/Chart the route home/{print $1; exit}')"; q git cherry-pick "$lost"
no_ "differ" verify-timewarp
q git push; yes_ verify-timewarp
lab timewarp RESET=1 >/dev/null; cd "$W/timewarp"; git reset -q --hard HEAD~2; no_ "gone from main" verify-timewarp

echo "Quest 5"
cd "$W/detective"
[ "$(git rev-list --count HEAD)" = 50 ] || { echo "❌ expected 50 commits"; exit 1; }
[ "$(python3 gauges.py fuel 45 90)" = "Fuel: 0%" ] || { echo "❌ the bug is missing"; exit 1; }
first="$(git rev-list --reverse HEAD | sed -n 1p)"
no_ "Which commit" verify-detective
no_ "bug arrived later" verify-detective ANSWER="$first"
no_ "already broken before" verify-detective ANSWER="$(git rev-parse HEAD)"
q git bisect start; q git bisect bad; q git bisect good "$first"
q git bisect run sh -c 'python3 gauges.py fuel 45 90 | grep -q "50%"'
culprit="$(git rev-parse refs/bisect/bad)"
no_ "middle of a bisect" verify-detective ANSWER="$culprit"
q git bisect reset
no_ "Now fix it" verify-detective ANSWER="$culprit"
q git revert --no-edit "$culprit"; yes_ verify-detective ANSWER="$(git rev-parse --short "$culprit")"

echo "Quest 6"
cd "$W/incident"
beacon() { grep -q "$1" <<<"$(python3 beacon.py)" || { echo "❌ beacon.py should say: $1"; exit 1; }; }
beacon "No key"
old="$(git log -p --format= -- beacon.conf | sed -n 's/^+BEACON_KEY=//p' | sed -n 1p)"
leak="$(git log --reverse --format=%h -S"$old" | sed -n 1p)"; later="$(git log --format=%h --grep='Send twice')"
no_ "right now" verify-incident ANSWER="$leak"
lab key-status KEY="$old" | grep "don't recognize" >/dev/null
no_ "never issued" key-status KEY=FAKE-BEACON-typo
lab key-revoke KEY="$old" >/dev/null; lab key-status KEY="$old" | grep revoked >/dev/null
no_ "not the commit that first" verify-incident ANSWER="$later"
no_ "stops someone from adding .env" verify-incident ANSWER="$leak"
echo .env >.gitignore; git add .gitignore; git commit -qm "Ignore .env"
no_ "no working key" verify-incident ANSWER="$leak"
echo "BEACON_KEY=$old" >.env; beacon REFUSED; no_ "doesn't accept" verify-incident ANSWER="$leak"
new="$(lab key-new | grep -o 'FAKE-BEACON-.*')"; echo "BEACON_KEY=$new" >.env; beacon accepted
no_ "INCIDENT.md" verify-incident ANSWER="$leak"
printf 'What: our key leaked\nWhen: 03:12\nImpact: false signals\nFix: revoked %s\nPrevention: .env\n' "$old" >INCIDENT.md
git add INCIDENT.md; git commit -qm "Add incident note"; no_ "contains a full key" verify-incident ANSWER="$leak"
sed 's/revoked .*/revoked the key/' INCIDENT.md >i.tmp; mv i.tmp INCIDENT.md; git commit -qam "Don't paste the key"
no_ "differ" verify-incident ANSWER="$leak"
q git push; yes_ verify-incident ANSWER="$leak"

lab quest | grep "6/6 badges" >/dev/null || { lab quest; exit 1; }
be bob mate; sed 's/^export SOLO=.*/export SOLO=1/' "$T/bob/lab/.env" >"$T/e"; mv "$T/e" "$T/bob/lab/.env"
for n in 1 2; do echo '[]' | api pulls/$n/reviews; echo '[]' | api pulls/$n/comments; done
yes_ verify-pr                                # solo mode: no review needed
echo; echo "🎉 Rehearsal complete: $passes checks behaved. Not covered: GitHub's own pages, logins and invitations."
