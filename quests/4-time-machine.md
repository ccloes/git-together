# ⏳ Quest 4: Time machine

> *You come back from lunch. Three things have gone wrong, and everyone is looking at you.*

**You'll learn:** which undo to use, and why it depends on whether anyone else has seen the mistake.

From the lab folder:

```bash
make timewarp
source .env && cd "$WORK/timewarp"
git status
git log --oneline
```

This repo has a shared copy, `origin`, just like GitHub. Whatever is on `origin/main` is already on other people's machines.

## The three mistakes

**1. The cat.** The ship's cat walked across the keyboard, and `log.md` is nonsense. Nobody has committed it.

**2. The engine.** Someone made the ship "go faster". Both engine settings are now dangerous, and that commit **has been shared**. Later work sits on top of it, and must stay.

**3. The lost chart.** Grace committed `route.md`, her chart of the route home. Then somebody ran `git reset --hard HEAD~1` to "clean up". The commit isn't in `git log`, and nobody remembers what the chart said.

Fix all three and push. **Decide which kind of undo each one needs before you type.**

| The mistake is... | Undo it with | What it does |
|---|---|---|
| not committed | `git restore <file>` | puts back the last committed version. **Your edits are gone for good** |
| committed and shared | `git revert <commit>` | adds a new commit that does the opposite |
| a commit that "vanished" | `git reflog` | lists everywhere you've been, even places `git log` no longer shows |

<details><summary>💡 Hint for 1</summary>

`git diff` shows the damage first. `git status` even tells you the command.
</details>

<details><summary>💡 Hint for 2</summary>

`git show <commit>` lets you check that you have the right one. Add `--no-edit` to skip the text editor.
</details>

<details><summary>💡 Hint for 3</summary>

Find the line in `git reflog` that says what Grace did. Copy its hash. Then you want *that one commit* on your branch: `git cherry-pick <hash>`.
</details>

<details><summary>🆘 I made it worse</summary>

That's allowed, it's a practice repo. `make timewarp RESET=1` builds a fresh one.
</details>

## 🏁 Check

```bash
git push
```

Then from the lab folder:

```bash
cd "$LAB"
make verify-timewarp
```

🏅 **Time Traveler**

<details><summary>🤔 Think about it</summary>

* Why not use `git reset --hard` for mistake 2? Who would notice, and when?
* The reflog saved Grace's chart. Would it have saved the cat's victim, if someone had written a page and never committed it?
* The reflog lives only on your machine, and old entries expire. What does that say about how often to push?
</details>

➡️ [Quest 5: Detective](5-detective.md)
