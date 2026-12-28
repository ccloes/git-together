# 🔑 Quest 6: The night call

> *03:40. Your phone rings.*
>
> *"Something is sending signals with **our** beacon key, and it isn't us. Linus says the key was in the repo for a bit, but he took it out days ago. So it can't be that... right?"*

From the lab folder:

```bash
make incident
source .env && cd "$WORK/incident"
python3 beacon.py
```

No steps this time. You and your partner are on call.

**The key office** issues the ship's beacon keys. Call it from the lab folder:

| Command | What it does |
|---|---|
| `make key-status KEY=<key>` | is this key active, and who used it last? |
| `make key-revoke KEY=<key>` | cancel a key for good |
| `make key-new` | issue a new key, shown once |

## You're done when

* nobody can use the leaked key
* you know which commit leaked it **first**
* `python3 beacon.py` works again
* what happened here can't easily happen again
* `INCIDENT.md` tells the story in about five lines: what happened, when, impact, fix, prevention
* it's all pushed

**Talk before you type.** What has to happen first, and why?

<details><summary>💡 Nudge 1: where to look</summary>

"He took it out" changes the newest version. What about the older ones? `git log -p` shows every change ever made. `git log -S"some text"` lists only the commits that added or removed that text.
</details>

<details><summary>💡 Nudge 2: what to do first</summary>

Someone is using the key *right now*. Which of your options stops them: deleting it from the code, rewriting the history, or cancelling the key?
</details>

<details><summary>💡 Nudge 3: where the new key goes</summary>

Read what `beacon.py` says when it has no key. Then think back to `.env` in the EC2 lab. What stops git from picking that file up?
</details>

## 🏁 Check

From the lab folder:

```bash
cd "$LAB"
make verify-incident ANSWER=<hash of the commit that leaked it first>
make quest
```

🏅 **Key Keeper**, and with all six: ⚓ **full member of the Mainline's crew.**

<details><summary>🤔 Think about it</summary>

* The old key is still in the history. Why is that acceptable now, and why wasn't it an hour ago?
* When *would* you rewrite history? Who has to do something afterwards? (See [Concepts](../docs/CONCEPTS.md#a-leaked-secret).)
* Linus did what many people do. What would you change about the *system* so the next person can't?
</details>

➡️ [Side quests](side-quests.md)
