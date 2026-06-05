#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=0
INSTALL_DOTFILES=1
PROFILE="dev"
INSTALL_VSCODE=0

usage() {
  cat <<'EOF'
Usage: ./bootstrap.sh [options]

Options:
  --minimal      Install only core bootstrap packages.
  --dev          Install core + CLI development packages. This is the default.
  --full         Install core + dev + GUI apps + AI CLIs.
  --vscode       Also install editor extensions (Brewfile.vscode) into code/cursor.
  --dry-run      Check what is missing and preview Stow links without installing.
  --no-dotfiles  Install packages only; skip Stow links.
  -h, --help     Show this help.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --minimal)
      PROFILE="minimal"
      ;;
    --dev)
      PROFILE="dev"
      ;;
    --full)
      PROFILE="full"
      ;;
    --vscode)
      INSTALL_VSCODE=1
      ;;
    --dry-run)
      DRY_RUN=1
      ;;
    --no-dotfiles)
      INSTALL_DOTFILES=0
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
  shift
done

ensure_homebrew() {
  if command -v brew >/dev/null 2>&1; then
    return
  fi

  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "Homebrew is not installed."
    return
  fi

  read -r -p "Homebrew is not installed. Install it now? [y/N] " answer
  case "$answer" in
    y|Y|yes|YES)
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
      if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
      elif [[ -x /usr/local/bin/brew ]]; then
        eval "$(/usr/local/bin/brew shellenv)"
      fi
      ;;
    *)
      echo "Homebrew is required. Install it first, then rerun this script." >&2
      exit 1
      ;;
  esac
}

brewfiles_for_profile() {
  case "$PROFILE" in
    minimal)
      echo "Brewfile"
      ;;
    dev)
      echo "Brewfile"
      echo "Brewfile.dev"
      ;;
    full)
      echo "Brewfile"
      echo "Brewfile.dev"
      echo "Brewfile.apps"
      echo "Brewfile.ai"
      ;;
  esac
}

run_brew_bundle() {
  local file="$1"

  if [[ ! -f "$ROOT_DIR/$file" ]]; then
    echo "skip missing $file"
    return
  fi

  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "checking $file"
    brew bundle check --file="$ROOT_DIR/$file" || true
  else
    echo "installing $file"
    brew bundle install --file="$ROOT_DIR/$file"
  fi
}

main() {
  cd "$ROOT_DIR"

  ensure_homebrew
  if ! command -v brew >/dev/null 2>&1; then
    exit 1
  fi

  while IFS= read -r brewfile; do
    run_brew_bundle "$brewfile"
  done < <(brewfiles_for_profile)

  if [[ "$INSTALL_VSCODE" -eq 1 ]]; then
    if [[ "$DRY_RUN" -eq 1 ]]; then
      ./scripts/install-editor-extensions.sh --dry-run
    else
      ./scripts/install-editor-extensions.sh
    fi
  fi

  if [[ "$INSTALL_DOTFILES" -eq 1 ]]; then
    if [[ "$DRY_RUN" -eq 1 ]]; then
      ./install.sh --dry-run
    else
      ./install.sh
    fi
  fi
}

main
