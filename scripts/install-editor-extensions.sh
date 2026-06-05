#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BREWFILE_VSCODE="$ROOT_DIR/Brewfile.vscode"
DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ ! -f "$BREWFILE_VSCODE" ]]; then
  echo "missing $BREWFILE_VSCODE" >&2
  exit 1
fi

EXTENSIONS=()
while IFS= read -r ext; do
  [[ -n "$ext" ]] && EXTENSIONS+=("$ext")
done < <(sed -n 's/^vscode "\(.*\)"$/\1/p' "$BREWFILE_VSCODE")

if [[ "${#EXTENSIONS[@]}" -eq 0 ]]; then
  echo "no extensions found in $BREWFILE_VSCODE"
  exit 0
fi

found_cli=0
for cli in code cursor; do
  if ! command -v "$cli" >/dev/null 2>&1; then
    echo "skip $cli (not installed)"
    continue
  fi
  found_cli=1
  echo "installing ${#EXTENSIONS[@]} extensions into $cli"
  for ext in "${EXTENSIONS[@]}"; do
    if [[ "$DRY_RUN" -eq 1 ]]; then
      echo "  would install: $ext"
    else
      "$cli" --install-extension "$ext" --force || echo "  failed: $ext" >&2
    fi
  done
done

if [[ "$found_cli" -eq 0 ]]; then
  echo "no editor CLI (code/cursor) found on PATH"
fi
