#!/usr/bin/env bash
# Installs git, Python 3 and the GitHub CLI.
# macOS (Homebrew), Debian/Ubuntu/WSL (apt), Fedora (dnf). Safe to re-run.   DRY_RUN=1 prints only.
set -euo pipefail
DRY_RUN="${DRY_RUN:-0}"
say() { printf '%s\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }
run() { if [ "$DRY_RUN" = 1 ]; then say "   [dry-run] $*"; else say "   \$ $*"; "$@"; fi; }
SUDO=(); [ "$(id -u)" -eq 0 ] || SUDO=(sudo)
OS="$(uname -s)"
say "🧰 Installing prerequisites on $OS"
case "$OS" in
  Darwin)
    have brew || { say "Install Homebrew from https://brew.sh first, then re-run 'make prereqs'."; exit 1; }
    for tool in git gh; do have "$tool" || run brew install "$tool"; done
    have python3 || run brew install python ;;
  Linux)
    if have apt-get; then
      run ${SUDO[@]+"${SUDO[@]}"} apt-get update
      run ${SUDO[@]+"${SUDO[@]}"} apt-get install -y git make python3 gh
    elif have dnf; then
      run ${SUDO[@]+"${SUDO[@]}"} dnf install -y git make python3 gh
    else say "Unsupported distro. Install git, python3 and gh (https://cli.github.com) yourself."; exit 1; fi ;;
  *) say "Unsupported OS '$OS'. On Windows use WSL2 (see README)."; exit 1 ;;
esac
[ "$DRY_RUN" = 1 ] || say "✅ Ready. Next: make setup"
