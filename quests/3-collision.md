# 🧭 Quest 3: Collision

> *Two officers. One motto. Neither asked the other.*

**You'll learn:** a merge conflict is not an error. Git is asking a question only a human can answer: *which of these did you mean?*

You'll do this twice so that each of you resolves one. **Both** of you branch before **anyone** merges, or there's no collision.

*Working alone? Play both parts: make both branches yourself, from the same `main`. One round is enough.*

## 3.1 Round 1: the motto

**Both**, at the same time, in `$WORK/ship`:

```bash
git switch main
git pull
git switch -c motto-$STUDENT
```

Open `settings.py` and change `MOTTO` to something you like. Don't tell each other what you wrote.

```bash
git commit -am "Change the motto"
git push -u origin motto-$STUDENT
```

Each open a pull request. Then approve and merge **the First Mate's** one.

🔮 **Predict:** what does the Captain's pull request page say now?

## 3.2 Captain: resolve it

GitHub says the branch has conflicts. Do this on your own machine rather than in the browser:

```bash
git switch motto-$STUDENT
git fetch
git merge origin/main
```

`CONFLICT` 💥 Nothing is broken. Look before you touch anything:

```bash
git status
git diff
```

Open `settings.py`:

```
<<<<<<< HEAD
MOTTO = "yours"
=======
MOTTO = "theirs"
>>>>>>> origin/main
```

The top is your branch. The bottom is what's on `main`. **Talk to your partner** and agree on one motto, which can be a mix of the two. Edit the file so only that line is left and all three marker lines are gone.

```bash
python3 -m unittest       # did we leave a mess?
git add settings.py       # "this one is settled"
git commit --no-edit
git push
```

Look at the pull request again, then approve and merge it.

> **Panicking?** `git merge --abort` puts everything back to before the merge. You can always try again.

## 3.3 Round 2: the alert, roles swapped

Same again with the `ALERT` line and fewer instructions:

1. Both update `main`, and both make a branch called `alert-<name>`.
2. Both change `ALERT`, push, and open a pull request.
3. Merge **the Captain's** first.
4. **The First Mate** resolves the conflict.

<details><summary>💡 Hint</summary>

It's the block of commands in 3.2, with your `alert-` branch. Check where you are with `git status` before you start.
</details>

## 🏁 Check

From the lab folder, both of you:

```bash
cd "$LAB"
make verify-collision
```

🏅 **Calm Navigator**

<details><summary>🤔 Think about it</summary>

* In Quest 2 you both added files to the same folder and nothing collided. Why not?
* What could a team change about *how it works* to have fewer conflicts?
* Can two changes merge with no conflict and still break the app?
</details>

Good time for a break. ➡️ [Quest 4: Time machine](4-time-machine.md)
