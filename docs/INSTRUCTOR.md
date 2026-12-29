# Instructor guide

There are no servers, no cloud costs and nothing to seal. Each participant needs a free GitHub account. Quests 1, 4, 5 and 6 run entirely on their own machine. Only Quests 2 and 3 use GitHub.

## Before class

1. **Rehearse:** `cd admin && make rehearse` plays all six quests in a temporary folder with a pretend GitHub, including common wrong answers. It takes under a minute and leaves your settings alone. It needs `jq`, which the dev container already has.
2. **Do Quests 2 and 3 once for real** with a second person. The rehearsal can't test GitHub's own pages or logins.
3. **Send the [welcome message](../examples/student-welcome-message.md)** a few days ahead. Creating a GitHub account and running `gh auth login` are the slowest parts, so get them done before class.
4. **Plan the pairs.** Put people of similar experience together, or ask the more experienced one to keep their hands off the keyboard.

## Running the session (2 hours)

| Time | What | Watch for |
|---|---|---|
| 0:00 | **Warm-up, no notes:** where do secrets belong, and which file stops git from tracking them? | Quest 6 returns to this. Don't give the ending away |
| 0:10 | Quest 1, together on the big screen | Make them say predictions out loud. Wrong ones are the best part |
| 0:30 | Quests 2 and 3, in pairs | Check that everyone has accepted the invitation by 0:35 |
| 1:00 | Break | |
| 1:10 | Quests 4 and 5, in pairs | Ask "has anyone else seen this commit?" instead of giving the command |
| 1:40 | Quest 6, symptom only | Let them argue about what comes first |
| 1:55 | **Exit card:** one thing you learned, one thing still unclear | |

**Running late?** Quests 2 and 3 are the ones that overrun. Do only round 1 of Quest 3 and have the First Mate do round 2 after class, or skip Quest 5. Don't cut Quest 6.

**Experienced people** can start at Quest 3, using a ship someone else has launched, then take the side quests.

**Odd number?** Make a group of three. All three add a crew card, and each reviews one other person. In Quest 3, all three change the motto from the same `main`: the second and third to merge each get a conflict, and the first needs round 2. Someone alone can set `SOLO=1` in `.env`.

### Debrief for Quest 6

Ask each pair what they did **first**. Many will start by deleting something. Then ask: "Between 03:40 and your first command that mattered, what could the other ship do?" The rule to leave them with is **revoke first, clean up later**.

## Follow-ups

* **One week later (10 minutes):** "A commit you pushed yesterday broke the app. Undo it without losing today's work." No notes.
* **One month later (10 minutes):** `make detective RESET=1`, then find the bug again. Every reset hides it somewhere new.

Use the exit cards to swap in something people found unclear.

## Answers (spoilers)

<details><summary>Quest 4</summary>

```bash
git restore log.md
git revert --no-edit <hash of "Go faster">
git reflog                       # find "commit: Chart the route home"
git cherry-pick <that hash>
git push
```
</details>

<details><summary>Quest 5</summary>

The commit is always "Tidy percent(): whole numbers only", at a random place in the history. It swapped `/` for `//`, which rounds down before multiplying, so everything below full shows 0%. The fix is `git revert --no-edit <hash>`.
</details>

<details><summary>Quest 6</summary>

```bash
git log -p -S"BEACON_KEY" -- beacon.conf    # the older commit, "Quick test, seems to work", is the leak
make key-revoke KEY=<old key>               # from the lab folder. FIRST.
make key-new
echo ".env" >> .gitignore
echo "BEACON_KEY=<new key>" > .env
python3 beacon.py
$EDITOR INCIDENT.md
git add .gitignore INCIDENT.md && git commit -m "Keep keys out of git, add incident note" && git push
```

The tempting wrong answer is "Send twice a minute", which also contains the key but isn't where it arrived.
</details>

## How the checks work

* `make verify-*` only reads. The one thing it runs that changes a repo is `git fetch`.
* Quest 2 asks GitHub, through `gh`, whether the partner approved **and** commented.
* Quest 3 replays each of the participant's merges to see whether `settings.py` really conflicted. It matches them by `git config user.email`, so someone who changes their email halfway through will confuse it. A conflict resolved in GitHub's web editor doesn't count either.
* Badges are files in `.quest/`. They can be faked in a second. The checks are there to help, not to police.

## About the fake keys

Quest 6's keys look like `FAKE-BEACON-` plus random characters. They're made on the participant's machine, open nothing, and are never pushed to GitHub: that quest's `origin` is a local folder. So GitHub's secret scanning never sees them.

## Moving this lab into a bigger repo

The lab works as a folder inside a larger repo. The scripts find their own location, practice repos are created outside the lab, and Quests 2 and 3 use a separate repo each pair creates from `app/`. Three things to change:

* VS Code only offers a dev container for the folder you open. Open this lab's folder rather than the whole repo, or give the big repo its own `.devcontainer/`. `/workspace` is then only this lab, without the outer repo's `.git`. Practice repos aren't affected.
* Update the `git clone` and `cd` lines in the README and welcome message.
* Don't have pairs do the pull request quests in the shared repo itself. Everyone would need write access, and pairs would collide with each other.

## The dev container

`.devcontainer/devcontainer.json` uses the `lab` service in `compose.yaml`: Ubuntu 24.04, a non-root user called `student`, and the lab folder at `/workspace`. After it's created, `scripts/verify-env.sh` confirms the tools are there.

* Ask people to open it **before** class. The first build downloads several hundred megabytes, which is slow on shared Wi-Fi.
* Docker Desktop needs a paid plan for commercial use at larger companies. People on work laptops should check, use Docker Engine, or install the tools themselves.
* Named volumes hold the practice repos, git settings and GitHub login. On a shared computer, run `docker compose down --volumes` afterwards.

## Common issues

* **`gh auth login` in WSL can't open a browser:** copy the one-time code and open <https://github.com/login/device> in Windows.
* **Push rejected with `GH007` (private email):** the README's Step 1 has the `noreply` address command. Fix the commit with `git commit --amend --reset-author --no-edit`.
* **The First Mate gets a 404:** they haven't accepted the invitation, or `gh` is logged in to another account (`gh auth status`).
* **No conflict in Quest 3:** one partner branched after the other had merged. Go again with a new motto, and both branch first.
* **Commit signing prompts everywhere:** they turned it on in the GPG lab. It's fine to leave on.
