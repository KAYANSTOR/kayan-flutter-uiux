#!/usr/bin/env bash
set -euo pipefail
ref="${1:?Usage: bash install-light.sh COMMIT_SHA [destination]}"
dest="${2:-kayan-flutter-uiux}"
[[ "$ref" =~ ^[0-9a-f]{40}$ ]] || { echo "Pin a full commit SHA" >&2; exit 2; }
git clone --filter=blob:none --no-checkout https://github.com/KAYANSTOR/kayan-flutter-uiux.git "$dest"
git -C "$dest" sparse-checkout init --cone
git -C "$dest" sparse-checkout set skills packages apps catalogs docs templates scripts design_tokens
git -C "$dest" checkout --detach "$ref"
python3 "$dest/scripts/validate_skills.py"

