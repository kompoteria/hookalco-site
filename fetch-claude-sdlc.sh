#!/usr/bin/env bash
# fetch-claude-sdlc.sh
#
# Per-project script that ensures the kompoteria-sdlc tooling repo lives as a sibling
# of THIS project, so that the relative symlinks committed under .claude/ resolve.
#
# Run this once after `git clone <project>`:
#   ./fetch-claude-sdlc.sh
#
# Behavior:
#   1. Look for ../kompoteria-sdlc/ as a sibling of this project's root.
#   2. If found and it's a git checkout: `git pull --ff-only` to update.
#   3. If not found: `git clone` it as a sibling.
#   4. Verify the project's .claude/{agents,commands,skills} symlinks resolve.
#
# Idempotent. Safe to re-run.
#
# This file is committed verbatim into every project repo by /new-repo.
# Source of truth: kompoteria/kompoteria-sdlc.

set -euo pipefail

SDLC_REPO="${KOMPOTERIA_SDLC_REPO:-git@github.com:kompoteria/kompoteria-sdlc.git}"

# Resolve project root (the directory containing this script).
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PARENT="$(dirname "$PROJECT_ROOT")"
SDLC_DIR="$PARENT/kompoteria-sdlc"

echo "Project root: $PROJECT_ROOT"
echo "Looking for SDLC tooling at: $SDLC_DIR"

# ---- 1. ensure kompoteria-sdlc exists at the sibling path ----------------------
if [ -d "$SDLC_DIR/.git" ]; then
  echo "→ kompoteria-sdlc found, pulling latest"
  git -C "$SDLC_DIR" pull --ff-only
elif [ -d "$SDLC_DIR" ]; then
  echo "✗ $SDLC_DIR exists but is not a git checkout."
  echo "  Move it aside or remove it, then re-run."
  exit 1
else
  echo "→ kompoteria-sdlc not found at sibling, cloning $SDLC_REPO"
  git clone "$SDLC_REPO" "$SDLC_DIR"
fi

# ---- 2. verify symlinks resolve -----------------------------------------------
verify() {
  local link="$PROJECT_ROOT/.claude/$1"
  if [ -L "$link" ]; then
    if [ -d "$link" ]; then
      echo "  ✓ .claude/$1 -> $(readlink "$link") resolves"
    else
      echo "  ✗ .claude/$1 symlink dangles (target: $(readlink "$link"))"
      return 1
    fi
  else
    echo "  ! .claude/$1 is not a symlink — skipping (project may have a real dir override)"
  fi
}

if [ -d "$PROJECT_ROOT/.claude" ]; then
  echo "→ verifying .claude/ symlinks"
  verify agents
  verify commands
  verify skills
else
  echo "  warn: $PROJECT_ROOT/.claude does not exist — nothing to verify."
  echo "  if this is a freshly-cloned project, the symlinks should be in git."
fi

# ---- 3. tooling sanity check (warn-only) ---------------------------------------
warn=0
check() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "  warn: '$1' not found — $2"
    warn=1
  fi
}
echo
echo "→ checking required tools"
check git "install Xcode Command Line Tools (xcode-select --install)"
check gh  "install via brew (brew install gh) and run 'gh auth login'"

[ $warn -eq 0 ] && echo "  all required tools present"

echo
echo "✓ Ready. From this folder you can now run Claude Code and use /new-idea, /new-spec, etc."
