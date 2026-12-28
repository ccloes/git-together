# 🧠 Concepts

## Four places your work can be

```mermaid
flowchart LR
    w["Working folder<br/>the files you edit"] -- "git add" --> s["Staging area<br/>what the next commit will hold"]
    s -- "git commit" --> l["Your repo<br/>on your machine"]
    l -- "git push" --> r["origin<br/>GitHub"]
    r -- "git fetch" --> l
    s -- "git restore --staged" --> w
```

`git pull` is `git fetch` followed by a merge.

## Commits, branches, HEAD

* A **commit** is a snapshot of every file, plus author, date, message and its **parent** commit. Its hash is calculated from all of that, so nobody can change a commit. They can only make a different one.
* A **branch** is a name that points at one commit and moves forward when you commit.
* **HEAD** is where you are now. Usually it points at a branch.
* A **merge commit** has two parents.

## Which undo?

One question decides it: **has anyone else seen it?**

| Situation | Use | Safe on shared history? |
|---|---|---|
| Bad edit, not staged | `git restore <file>` | yes, but the edit is gone for good |
| Staged by accident | `git restore --staged <file>` | yes |
| Bad last commit, not pushed | `git commit --amend`, or `git reset --soft HEAD~1` | no |
| Bad commit, pushed | `git revert <commit>` | **yes** |
| Lost commit | `git reflog`, then `git cherry-pick` or `git branch rescue <hash>` | yes |

`git reset --hard` throws away uncommitted work without asking. Run `git status` first, every time.

## Conflicts

Git merges two branches by comparing each with their **common ancestor**. If only one side changed a line, git takes that change. If both changed it, git asks you.

No conflict does not mean no problem. One branch renames a function while another adds a call to the old name: the merge is clean and the app is broken. That's why tests run after a merge too.

## Pull requests

A pull request is GitHub's, not git's. It says "please merge this branch" and gives people a place to talk about it.

* **Small.** One idea each. Reviewers skim large ones.
* **Explained.** Say why, and how you tested it. The diff already says what.
* **Kind and specific.** Comment on the code, say why, and make clear what must change and what's only a thought.

## A leaked secret

The order matters:

1. **Revoke it.** This is the only step that stops an attacker. Assume the secret was copied the moment it was pushed.
2. **Replace it**, and keep the new one out of git: `.env`, listed in `.gitignore`.
3. **Look at what it was used for** while it was out.
4. **Prevent the next one:** a committed `.env.sample`, secret scanning, a secrets manager.
5. **Maybe rewrite history.** [GitHub's guide](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository) also says to revoke first, and that a dead secret usually doesn't need its history rewritten. A rewrite changes every later commit's hash, breaks open pull requests, removes signatures, and one old clone can push the secret straight back.

Deleting the line in a new commit does **nothing** about step 1. The old version is still one `git log -p` away.
