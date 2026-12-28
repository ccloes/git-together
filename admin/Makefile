# Instructor commands. Run from admin/.
SHELL := /bin/bash
.DEFAULT_GOAL := help
.PHONY: help rehearse
help: ## Show this help
	@awk 'BEGIN{FS=":.*## "} /^[a-zA-Z0-9_-]+:.*## /{printf "  \033[36m%-12s\033[0m %s\n",$$1,$$2}' $(MAKEFILE_LIST)
rehearse: ## Play all six quests in a temporary folder (no GitHub needed, nothing of yours is touched)
	@bash rehearse.sh
