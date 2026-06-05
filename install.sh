#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKAGES=(zsh git gh nvim ghostty cursor)
DRY_RUN=0

if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=1
fi

if ! command -v stow >/dev/null 2>&1; then
  echo "stow is required. Install it with: brew install stow" >&2
  exit 1
fi

cd "$ROOT_DIR"

for package in "${PACKAGES[@]}"; do
  if [[ ! -d "$package" ]]; then
    echo "skip missing package: $package"
    continue
  fi

  if [[ "$DRY_RUN" -eq 1 ]]; then
    stow --simulate --verbose --target="$HOME" "$package"
  else
    stow --verbose --target="$HOME" "$package"
  fi
done
