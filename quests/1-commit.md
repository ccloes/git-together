# 📓 Quest 1: What is a commit?

> *Every ship keeps a log. Nobody tears pages out. They only add new ones.*

**You'll learn:** what a commit is, what staging is for, and what a branch really is.

We do this one together. Before each 🔮, **say your prediction out loud before you press Enter.** A wrong guess is useful: it shows you exactly what to look at.

## 1.1 Start a logbook

```bash
source .env                       # puts $WORK and $STUDENT in your shell
mkdir -p "$WORK" && cd "$WORK"
git init -b main logbook
cd logbook
```

You are now in a brand new repo, outside the lab folder. Everything git knows about it lives in the hidden `.git` folder.

## 1.2 First commit

```bash
echo "Day 1: came aboard" > log.md
git status
git add log.md
git status
git commit -m "Start my log"
git log
```

Read both `git status` answers. The file went from *untracked* to *staged* to *committed*.

A **commit** is a snapshot of the whole project, plus who, when, why, and **which commit came before it**. That last part is what makes a history.

## 1.3 Staging: choose what goes in

```bash
echo "Day 2: learned to stage" >> log.md
echo "buy biscuits" > todo.md
git add log.md
```

🔮 **Predict:** if you commit now, is `todo.md` in it?

```bash
git commit -m "Log day 2"
git status
```

Then give `todo.md` a commit of its own:

```bash
git add todo.md
git commit -m "Add a to-do list"
```

Staging lets one messy hour of work become two clear commits.

## 1.4 Two lines of history

```bash
git switch -c night-shift         # make a branch and move to it
echo "Night: saw a comet" > night.md
git add night.md
git commit -m "Log the comet"

git switch main
```

🔮 **Predict:** run `ls`. Is `night.md` there?

```bash
ls
echo "Day 3: calm seas" >> log.md
git commit -am "Log day 3"        # -a stages every file git already tracks
```

🔮 **Predict:** draw the history on paper. How many lines does it have? Where do they split? Then look:

```bash
git log --oneline --graph --all
```

A **branch** is only a name that points at a commit. Making one copies nothing, which is why it's instant.

## 1.5 Bring them together

🔮 **Predict:** how many parents will the next commit have?

```bash
git merge --no-edit night-shift
git log --oneline --graph --all
ls
```

> `--no-edit` accepts git's own message. Without it, git opens a text editor. If you ever land in one that won't let you out, it's probably Vim: press `Esc`, type `:wq`, press Enter.

## 🏁 Check

```bash
cd "$LAB"                         # back to the lab folder. `make` commands only work there
make verify-commit
```

🏅 **Log Keeper**

<details><summary>🤔 Think about it</summary>

* You deleted nothing in this quest. What do you think happens to the commits if you delete the branch `night-shift` now?
* Why does a commit's hash change if you change its message? (Hint: what is the hash calculated from?)
</details>

➡️ [Quest 2: First pull request](2-pull-request.md)
