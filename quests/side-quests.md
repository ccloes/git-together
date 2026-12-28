# 🗺️ Side quests

No badges, just bragging rights.

## ✅ Sign your commits

You made a key in [GPG from Scratch](https://github.com/ccloes/gpg-from-scratch). Use it to get GitHub's green **Verified** badge:

```bash
gpg --list-secret-keys --keyid-format=long     # copy the 40-character fingerprint
git config --global user.signingkey <FINGERPRINT>
git config --global commit.gpgsign true
```

Upload the **public** key to GitHub under **Settings → SSH and GPG keys → New GPG key**. If GitHub rejects it because of the post-quantum subkey, upload only the primary key: `gpg --armor --export '<FINGERPRINT>!'`.

The email on the key must match your `git config user.email` and be verified on GitHub. If you chose GitHub's private `noreply` address in Step 1, add it to your key first: `gpg --quick-add-uid <FINGERPRINT> "Name <the noreply address>"`, then export and upload again.

Check a commit with `git log --show-signature -1`.

## 🛡️ Make the rule real

"Nobody pushes to `main`" is only a promise so far. In your ship's repo on GitHub, go to **Settings → Branches** and add a rule for `main` that requires a pull request and one approval. Then try to push straight to `main`.

On the free plan this needs a **public** repo. Before you make one public, ask yourself the Quest 6 question: what's in its history?

## 🧪 Write the test that would have caught it

Go back to Quest 5's repo. Write `test_gauges.py` with one test that fails on the bad commit and passes after your fix. Use `app/test_board.py` as a model. Prove it by checking out both commits.

## 🧹 Tidy up before you share

Make three messy commits on a new branch, then squash them into one with `git rebase -i main`. Only do this to commits **nobody else has**. Why does that matter? (Quest 4.)

## 🔥 Rewrite history, for real

In Quest 6's repo, remove the dead key from every commit with [git-filter-repo](https://github.com/newren/git-filter-repo). It will refuse to run in a repo that isn't a fresh clone, so clone one from `$WORK/.origins/incident.git` first. Compare the hashes before and after. Which ones changed? Read [GitHub's guide](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository) for what it breaks for everyone else.

## 🚢 A real pull request

Find a project whose documentation has a typo, and fix it. Fork, branch, pull request. Read its `CONTRIBUTING.md` first.
