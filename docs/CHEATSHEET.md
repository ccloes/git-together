# 🧾 Git cheat sheet

## Every day
| Do | Command |
|---|---|
| Where am I, what changed? | `git status` |
| See unstaged / staged changes | `git diff` / `git diff --staged` |
| Stage a file / only parts of it | `git add <file>` / `git add -p` |
| Commit | `git commit -m "Say what it does"` |
| History as a graph | `git log --oneline --graph --all` |
| One commit in full | `git show <commit>` |

## Branches and pull requests
| Do | Command |
|---|---|
| New branch | `git switch -c <name>` |
| Change branch / go back | `git switch <name>` / `git switch -` |
| First push of a branch | `git push -u origin <name>` |
| Open a pull request | `gh pr create --web` |
| Catch up with main | `git switch main && git pull` |
| Bring main into your branch | `git fetch && git merge origin/main` |
| Delete a merged branch | `git branch -d <name>` |

## Conflicts
| Do | Command |
|---|---|
| What's unresolved? | `git status` |
| Mark a file as settled | `git add <file>` |
| Finish / give up | `git commit --no-edit` / `git merge --abort` |

## Undo
| Do | Command |
|---|---|
| Drop an uncommitted edit (**gone for good**) | `git restore <file>` |
| Unstage | `git restore --staged <file>` |
| Undo a shared commit | `git revert --no-edit <commit>` |
| Find a lost commit | `git reflog` |
| Copy one commit here | `git cherry-pick <commit>` |

## Detective work
| Do | Command |
|---|---|
| Which commit broke it? | `git bisect start`, `bad`, `good <commit>`, then `reset` |
| ...automatically | `git bisect run <command>` |
| Which commits added or removed this text? | `git log -S"text" --all` |
| Every change, in full | `git log -p` |
| Who last changed each line? | `git blame <file>` |

**Stuck in Vim?** `Esc`, then `:wq` and Enter to save, or `:q!` and Enter to leave without saving.
