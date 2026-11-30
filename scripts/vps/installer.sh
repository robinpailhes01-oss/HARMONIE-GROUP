#!/usr/bin/env bash
# Installation du manager Harmonie Group sur un VPS Ubuntu 24.04 (étape 1 : manager + comptable sur Telegram).
# À lancer depuis le dossier du dépôt cloné : bash scripts/vps/installer.sh
# Aucun secret ici : le jeton Telegram et les connexions (Claude, Qonto) sont faits à la main par Robin ensuite.
set -euo pipefail

echo "1/4 Outils de base"
apt-get update -y
apt-get install -y git tmux unzip curl

echo "2/4 Bun (demandé par le plugin Telegram)"
if ! command -v bun >/dev/null 2>&1; then curl -fsSL https://bun.sh/install | bash; fi
export PATH="$HOME/.bun/bin:$PATH"

echo "3/4 Claude Code"
if ! command -v claude >/dev/null 2>&1; then curl -fsSL https://claude.ai/install.sh | bash; fi
export PATH="$HOME/.local/bin:$PATH"
claude --version

echo "4/4 Plugin Telegram officiel"
claude plugin marketplace add anthropics/claude-plugins-official || true
claude plugin install telegram@claude-plugins-official

grep -q 'bun/bin' ~/.bashrc || echo 'export PATH="$HOME/.bun/bin:$HOME/.local/bin:$PATH"' >> ~/.bashrc
echo
echo "Installation terminée. Suite (à faire à la main, voir docs/plan-manager-telegram.md) :"
echo "  a) claude           -> se connecter avec le compte claude.ai (touche c pour copier le lien)"
echo "  b) /telegram:configure <jeton du bot>   (tapé par Robin, jamais dans le chat)"
echo "  c) bash scripts/vps/demarrer.sh"
