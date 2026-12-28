#!/usr/bin/env bash
# Forget badges. Never touches your practice repos or anything on GitHub.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
if [ -d "$ROOT/.quest" ]; then find "$ROOT/.quest" -type f -delete; rmdir "$ROOT/.quest"; fi
say "🧽 Badges cleared. Your practice repos are still in $WORK; delete that folder yourself when you're done with it."
