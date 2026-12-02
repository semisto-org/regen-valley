#!/usr/bin/env bash
# Vérifie tout le code en une commande : format, lint, build Rojo.
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.rokit/bin:$PATH"
[ -f roblox.yml ] || selene generate-roblox-std >/dev/null
[ -d ServerPackages ] || wally install >/dev/null
stylua --check src
selene src
mkdir -p build
rojo build default.project.json -o build/check.rbxl >/dev/null
echo "OK"
