# 🤝 Quest 2: First pull request

> *The Mainline has a status board. It runs on code, and the code has one rule: nobody changes it alone.*

**You'll learn:** branches on a shared repo, small pull requests, and how to give a review that helps.

Find your partner. Decide who is the **Captain** (sets up the repo) and who is the **First Mate**. You'll swap in Quest 3.

*Working alone? Do the Captain's steps, skip the invitation, and merge your own pull request.*

## 2.1 Captain: launch the ship

From the lab folder:

```bash
source .env
cp -r app "$WORK/ship"
cd "$WORK/ship"
git init -b main
git add .
git commit -m "Launch the status board"
gh repo create our-ship --private --source=. --remote=origin --push
```

Allow only one kind of merge, so Quest 3 leaves a history you can read:

```bash
gh api -X PATCH "repos/{owner}/{repo}" -F allow_squash_merge=false -F allow_rebase_merge=false --jq .html_url
```

Type `{owner}/{repo}` exactly like that: `gh` fills it in. It prints your repo's address. Open it, then invite your partner under **Settings → Collaborators → Add people**.

## 2.2 First Mate: come aboard

Accept the invitation (check your email, or open `https://github.com/<captain>/our-ship/invitations`). Then, from the lab folder:

```bash
source .env
gh repo clone <captain>/our-ship "$WORK/ship"
cd "$WORK/ship"
```

## 2.3 Both: look around

```bash
python3 app.py            # open http://localhost:8000, then press Ctrl+C here
python3 -m unittest       # the tests should pass
```

(Port taken? `PORT=9000 python3 app.py`.)

## 2.4 Both: make one small change

Add yourself to the crew. Each of you makes your own file, so you won't get in each other's way yet.

```bash
git switch -c add-$STUDENT
```

Create `crew/<your crew name>.json`, with the same name as `STUDENT` in your `.env`. Copy the shape from `crew/computer.json`: a `name`, a `role` and a `status`.

Check your work before anyone else has to:

```bash
python3 -m unittest
git diff                  # 🔮 predict: will your new file show up here? Then try git status
git add crew/$STUDENT.json
git commit -m "Add $STUDENT to the crew"
git push -u origin add-$STUDENT
```

## 2.5 Both: open a pull request

Git prints a link after the push. Open it, or run `gh pr create --web`.

* **Title:** what changes, such as "Add Ada to the crew".
* **Description:** why, and how you checked it. Two sentences are plenty.
* **Reviewers:** pick your partner.

## 2.6 Both: review your partner

Open your partner's pull request and go to **Files changed**. Better still, run it:

```bash
git fetch
git switch add-<partner>
python3 app.py
git switch add-$STUDENT
```

Leave **at least one comment on a line**, by clicking the **+** next to it. Use one of these:

| Kind | Example |
|---|---|
| Question | "Should the status say where you are, or how you are?" |
| Suggestion | "How about 'Navigator' here? 'Nav' may confuse newcomers." |
| Praise, but specific | "Nice, short and it passes the tests." |

A good comment is about the code, not the person, and says *why*.

**Author:** answer the comment. If you change something, commit on the same branch and push. The pull request updates itself.

**Reviewer:** when you're happy, **Review changes → Approve**.

## 2.7 Merge

Press **Merge pull request**, then **Delete branch**. Once both are merged, catch up:

```bash
git switch main
git pull
python3 app.py            # you're both on the board
```

## 🏁 Check

From the lab folder:

```bash
cd "$LAB"
make verify-pr
```

🏅 **Crewmate**

<details><summary>🤔 Think about it</summary>

* Which is easier to review well: one pull request with 400 lines, or eight with 50?
* Your partner approved your change and it broke something. Whose fault is it? Is that a useful question?
</details>

➡️ [Quest 3: Collision](3-collision.md)
