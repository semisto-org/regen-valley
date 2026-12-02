#!/usr/bin/env bash
# Installation SG Game Studio sur Mac (Apple Silicon ou Intel).
# Usage : ./scripts/setup-mac.sh   (relançable sans risque)
set -euo pipefail

say() { printf "\n\033[1;32m▶ %s\033[0m\n" "$1"; }
cd "$(dirname "$0")/.."

# 1. Homebrew
if ! command -v brew >/dev/null; then
	say "Installation de Homebrew"
	/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
	eval "$(/opt/homebrew/bin/brew shellenv 2>/dev/null || /usr/local/bin/brew shellenv)"
fi

# 2. Git et GitHub CLI
say "Git et GitHub CLI"
brew install git gh

# 3. Rokit (gestionnaire des outils Roblox)
if ! command -v rokit >/dev/null && [ ! -x "$HOME/.rokit/bin/rokit" ]; then
	say "Installation de Rokit"
	curl -sSf https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.sh | bash
fi
export PATH="$HOME/.rokit/bin:$PATH"
if ! grep -q '.rokit/bin' "$HOME/.zshrc" 2>/dev/null; then
	echo 'export PATH="$HOME/.rokit/bin:$PATH"' >>"$HOME/.zshrc"
fi

# 4. Rojo, Selene, StyLua, Wally (versions fixées dans rokit.toml) et paquets Wally
say "Rojo, Selene, StyLua et Wally"
rokit install --no-trust-check
wally install

# 5. Plugin Rojo dans Roblox Studio
if [ -d "$HOME/Documents/Roblox" ] || [ -d "/Applications/RobloxStudio.app" ]; then
	say "Plugin Rojo pour Roblox Studio"
	rojo plugin install || echo "Ouvre Studio une première fois, puis relance ce script."
fi

# 6. Claude Code
if ! command -v claude >/dev/null; then
	say "Installation de Claude Code"
	curl -fsSL https://claude.ai/install.sh | bash
fi

# 7. Éditeur : extensions recommandées (Cursor ou VS Code)
for editor in cursor code; do
	if command -v "$editor" >/dev/null; then
		say "Extensions pour $editor"
		for ext in JohnnyMorganz.luau-lsp evaera.vscode-rojo JohnnyMorganz.stylua Kampfkarren.selene-vscode; do
			"$editor" --install-extension "$ext" --force >/dev/null || true
		done
		break
	fi
done

# 8. Vérification
say "Vérification"
rojo --version && selene --version && stylua --version
./scripts/check.sh

cat <<'MSG'

✅ Tout est prêt.

Ouvre un nouveau terminal (ou tape : source ~/.zshrc) pour que rokit, rojo et wally soient trouvés.

À faire à la main si ce n'est pas déjà fait :
  • Roblox Studio : https://create.roblox.com/docs/studio/setup
  • gh auth login        (connexion GitHub)
  • claude               (connexion à ton compte Claude)

Pour travailler :
  rojo serve            puis dans Studio : onglet Plugins > Rojo > Connect
MSG
