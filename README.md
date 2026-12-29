# 🚢 Git Together

**Goal:** by the end of this session you have had a change **reviewed and merged with a partner**, and you can **recover from the mistakes everyone makes**: conflicts, lost commits, hidden bugs and a leaked key.

> **The story.** You've joined the crew of the *Mainline*. The ship keeps a log, runs a status board, and has one rule: nobody changes the code alone. Learn the log, find your partner, and be ready. Somebody is going to call you in the middle of the night.

| Quest | Badge | You'll learn |
|---|---|---|
| [1. What is a commit?](quests/1-commit.md) | 📓 Log Keeper | commits, staging, branches, merges |
| [2. First pull request](quests/2-pull-request.md) | 🤝 Crewmate | small changes, helpful reviews |
| [3. Collision](quests/3-collision.md) | 🧭 Calm Navigator | resolving a merge conflict |
| [4. Time machine](quests/4-time-machine.md) | ⏳ Time Traveler | `restore`, `revert`, `reflog` |
| [5. Detective](quests/5-detective.md) | 🔍 Detective | `git bisect` |
| [6. The night call](quests/6-night-call.md) | 🔑 Key Keeper | you'll see |
| [Side quests](quests/side-quests.md) *(optional)* | | signed commits, protected branches, rewriting history |

The help fades as you go. Quest 1 gives you every command, the middle quests give hints, and the last one gives you only a symptom.

```mermaid
flowchart LR
    subgraph you["Your laptop"]
        a["your branch"]
    end
    subgraph gh["GitHub: our-ship"]
        pr{{"pull request<br/>your partner reviews it"}}
        m["main"]
    end
    subgraph partner["Your partner's laptop"]
        b["their branch"]
    end
    a -- "git push" --> pr
    b -- "git push" --> pr
    pr -- "merge" --> m
    m -- "git pull" --> you
    m -- "git pull" --> partner
```

Ideas in one place: [`docs/CONCEPTS.md`](docs/CONCEPTS.md). Commands in one place: [`docs/CHEATSHEET.md`](docs/CHEATSHEET.md).

---

## Step 0: Open the lab

You need a free [GitHub account](https://github.com/signup), and the lab open in one of these two ways.

### The easy way: a dev container (any computer)

Everything is installed for you inside a container, and it's the same for the whole class.

1. Install [VS Code](https://code.visualstudio.com), its [Dev Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers), and [Docker Desktop](https://www.docker.com/products/docker-desktop/) (or Docker Engine on Linux). Start Docker.
2. Get the lab: `git clone https://github.com/ccloes/git-together`. No git on your computer? On the repo page choose **Code → Download ZIP** and unzip it.
3. In VS Code, choose **File → Open Folder** and pick the `git-together` folder. Then press `F1` and choose **Dev Containers: Reopen in Container**.
4. Wait for the first build, which takes a few minutes. When it ends with `✅ Tools`, open a terminal in VS Code: **Terminal → New Terminal**.

Your practice repos, git settings and GitHub login are kept in Docker volumes, so rebuilding the container doesn't lose them. To edit a practice repo in VS Code, run `code "$WORK/ship"` in that terminal.

<details><summary>Dev container without VS Code</summary>

```bash
git clone https://github.com/ccloes/git-together && cd git-together
docker compose run --rm -p 8000:8000 -e HOST=0.0.0.0 lab bash
```
Use `nano` to edit files. Your practice repos are kept after you type `exit`.
</details>

### Or install the tools yourself

You need **git** 2.28 or newer, **make**, **Python 3.8** or newer, and the **GitHub CLI** (`gh`). `make prereqs` installs whatever is missing.

<details><summary><b>🍎 macOS</b></summary>

```bash
xcode-select --install              # gives you git + make
# Install Homebrew from https://brew.sh, then:
git clone https://github.com/ccloes/git-together && cd git-together
make prereqs
```
</details>

<details><summary><b>🪟 Windows</b></summary>

Use WSL2 (a real Ubuntu inside Windows). In PowerShell **as Administrator**:
```powershell
wsl --install -d Ubuntu     # reboot when asked, then open "Ubuntu" from the Start menu
```
Then inside Ubuntu:
```bash
sudo apt-get update && sudo apt-get install -y git make
git clone https://github.com/ccloes/git-together && cd git-together
make prereqs
```
</details>

<details><summary><b>🐧 Linux (Ubuntu/Debian/Fedora)</b></summary>

```bash
sudo apt-get install -y git make     # or: sudo dnf install -y git make
git clone https://github.com/ccloes/git-together && cd git-together
make prereqs
```
</details>

## Step 1: Come aboard

```bash
make setup        # asks for your crew name and a folder for practice repos
source .env       # puts $STUDENT, $WORK and $LAB in your shell, so you can paste quest commands as-is
```

Run `source .env` again in every new terminal. You'll move between two places all session: `cd "$LAB"` is this folder, where `make` works, and `$WORK` holds your practice repos.

**Log in to GitHub.** Choose *GitHub.com*, *HTTPS*, say yes to authenticating Git, and log in with your browser:
```bash
gh auth login
```

**Tell git who you are.** This goes on every commit you make, for anyone who can see the repo:
```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
```

Prefer to keep your email private? GitHub gives everyone an address that hides it. Use this for the second line instead:
```bash
git config --global user.email "$(gh api user --jq '"\(.id)+\(.login)@users.noreply.github.com"')"
```

Then:
```bash
make check        # four ✅ lines
```

## Step 2: The quests

Do them in order, with your partner. **You type the real `git` commands yourself.** `make verify-*` only *checks* your work and awards badges.

```bash
make quest        # your badges so far
make help         # every command
```

Working alone? Say yes to that question in `make setup`, or set `SOLO=1` in `.env`.

## Step 3: Clean up

* `make clean-local` forgets your badges.
* Your practice repos are in `~/git-together-work`. Delete that folder when you're done. Used the dev container? `docker compose down --volumes`, run from the lab folder on your computer, deletes the container, your practice repos and the saved GitHub login.
* Delete `our-ship` on GitHub under **Settings → Danger Zone**, or keep it. Your first reviewed pull request is worth showing.

## Troubleshooting

| Symptom | Fix |
|---|---|
| Stuck in a text editor after a merge or revert | Vim: press `Esc`, type `:wq`, press Enter |
| `fatal: not a git repository` | You're in the wrong folder. `pwd`, then `cd "$WORK/<quest repo>"` |
| The container won't start | Is Docker running? Then `F1` → **Dev Containers: Rebuild Container** |
| `Your .env was made somewhere else` | You ran `make setup` outside the container, or moved the folder: `make setup FORCE=1` |
| `make: *** No rule to make target` | `make` commands run from the **lab** folder: `cd "$LAB"` |
| `cd: /logbook: No such file or directory` | `$WORK` is empty. Run `source .env` in the lab folder |
| `Please tell me who you are` | The two `git config` lines in Step 1 |
| `Permission denied` or `404` when you push or clone | Accept the invitation from your partner. Then check `gh auth status` |
| Git asks for a password for github.com | `gh auth setup-git` |
| `GH007: Your push would publish a private email address` | Use the `noreply` address from Step 1, then `git commit --amend --reset-author --no-edit` and push again |
| `rejected ... (fetch first)` or `non-fast-forward` | Someone pushed before you: `git pull`, then push. Don't reach for `--force` |
| `need to specify how to reconcile divergent branches` | `git pull --no-rebase` |
| `Address already in use` | `PORT=9000 python3 app.py` |
| I broke a practice repo | `make timewarp RESET=1` (or `detective`, `incident`) |

## Instructors

See [`docs/INSTRUCTOR.md`](docs/INSTRUCTOR.md): timing, answers, follow-up exercises, and `make rehearse`.

## Layout

```
.env.sample           template for your personal .env (make setup)
.devcontainer/        the dev container: image, VS Code settings
compose.yaml          the container service that the dev container uses
Makefile              student commands (make help)
quests/               the quests, one page each
app/                  the ship's status board, a small Python web app you copy in Quest 2
scripts/              setup, checks, badges, practice repo builder (spoilers!)
admin/                instructor console: rehearse the whole lab
docs/                 concepts, cheat sheet, instructor guide (spoilers!)
examples/             welcome message to send participants
```
