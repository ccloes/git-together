# 🔍 Quest 5: Detective

> *The fuel tank is half full. The gauge says 0%. It used to work, and nobody knows when it stopped.*

**You'll learn:** finding the commit that broke something, without reading every commit.

From the lab folder:

```bash
make detective
source .env && cd "$WORK/detective"
python3 gauges.py fuel 45 90
```

45 of 90 should be **50%**. Somewhere in 50 commits, one broke it.

## Your job

1. Find the commit that broke the gauge.
2. Fix it on `main` without losing anyone's later work.

`git bisect` finds it for you. You name one bad commit and one good one, it jumps halfway between them, and you say which side you landed on. Each answer throws away half of what's left.

🔮 **Predict:** how many commits will you have to test out of 50?

| Command | Meaning |
|---|---|
| `git bisect start` | begin |
| `git bisect bad` | the bug is here |
| `git bisect good <commit>` | the bug is not here |
| `git bisect reset` | finish, and go back to where you started |

<details><summary>💡 Hint: where's a good commit?</summary>

Try the very first one: `git log --oneline --reverse | head -1`. Always test that it really is good instead of assuming.
</details>

<details><summary>💡 Hint: what do I do at each stop?</summary>

Run the gauge again. 50% means `git bisect good`. Anything else means `git bisect bad`. Repeat until git says *"is the first bad commit"*. **Write down the hash**, then `git bisect reset`.
</details>

<details><summary>💡 Hint: the fix</summary>

The commit is already part of the history. You did this in Quest 4, mistake 2.
</details>

## Faster 🚀

A computer can answer the good-or-bad question too. Start a bisect, name a good and a bad commit, then:

```bash
git bisect run sh -c 'python3 gauges.py fuel 45 90 | grep -q "50%"'
```

`grep -q` succeeds when it finds `50%`, and git reads success as *good*.

## 🏁 Check

From the lab folder:

```bash
cd "$LAB"
make verify-detective ANSWER=<the hash>
```

🏅 **Detective**

<details><summary>🤔 Think about it</summary>

* Read the guilty commit's message. Would you have suspected it?
* `python3 gauges.py fuel 90 90` was right the whole time. What one-line test would have caught this on day one?
* How does bisect get harder when a commit mixes five changes, or doesn't run at all?
</details>

➡️ [Quest 6: The night call](6-night-call.md)
