# Git Together.  Run `make` to see what you can do.
# You type the real git commands yourself (that's the point!). `make verify-*` checks your work and awards badges.
SHELL := /bin/bash
.DEFAULT_GOAL := help

-include .env

.PHONY: help prereqs setup check quest timewarp detective incident key-status key-revoke key-new \
        verify-commit verify-pr verify-collision verify-timewarp verify-detective verify-incident clean-local

help: ## Show this help
	@echo ""; echo "  🚢 Git Together   (STUDENT=$(or $(STUDENT),<not set>))"; echo ""
	@awk 'BEGIN{FS=":.*## "} /^[a-zA-Z0-9_-]+:.*## /{printf "  \033[36m%-18s\033[0m %s\n",$$1,$$2}' $(firstword $(MAKEFILE_LIST))
	@echo ""; echo "  Quests are in quests/. Start with quests/1-commit.md"; echo ""

## ---- Setup ------------------------------------------------------------------
prereqs: ## Install git, Python 3 and the GitHub CLI   (DRY_RUN=1 only prints)
	@bash scripts/install-prereqs.sh
setup: ## Create your .env (crew name, practice folder)   FORCE=1 to start over
	@bash scripts/setup-env.sh $(if $(FORCE),--force)
check: ## Check your tools, settings and GitHub login
	@bash scripts/check.sh
quest: ## Show your badges
	@bash scripts/quest.sh

## ---- Practice repos (made fresh on your machine; RESET=1 starts that one over) ----
timewarp: ## Quest 4: build the repo where things went wrong
	@bash scripts/play.sh timewarp "$(RESET)"
detective: ## Quest 5: build the repo with a bug hiding in 50 commits
	@bash scripts/play.sh detective "$(RESET)"
incident: ## Quest 6: build the repo from the night call
	@bash scripts/play.sh incident "$(RESET)"

## ---- Quest 6: the key office (a pretend service that issues beacon keys) ----------
key-status: ## Ask the office about a key   KEY=<key>
	@bash scripts/key-office.sh status "$(KEY)"
key-revoke: ## Cancel a key for good   KEY=<key>
	@bash scripts/key-office.sh revoke "$(KEY)"
key-new: ## Get a new key (shown once)
	@bash scripts/key-office.sh new

## ---- Quest checks (each one awards a badge) -------------------------------------
verify-commit: ## Quest 1: your logbook repo has a branch and a merge
	@bash scripts/verify.sh commit
verify-pr: ## Quest 2: your pull request was reviewed and merged, and you reviewed one
	@bash scripts/verify.sh pr
verify-collision: ## Quest 3: you resolved a real merge conflict
	@bash scripts/verify.sh collision
verify-timewarp: ## Quest 4: all three mistakes are undone
	@bash scripts/verify.sh timewarp
verify-detective: ## Quest 5: name the commit that broke the gauge   ANSWER=<hash>
	@bash scripts/verify.sh detective "$(ANSWER)"
verify-incident: ## Quest 6: the ship is safe again   ANSWER=<hash that leaked the key>
	@bash scripts/verify.sh incident "$(ANSWER)"

clean-local: ## Forget your badges (your practice repos and GitHub are left alone)
	@bash scripts/clean-local.sh
