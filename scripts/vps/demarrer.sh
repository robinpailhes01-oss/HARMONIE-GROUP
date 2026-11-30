#!/usr/bin/env bash
# Démarre le manager dans une session tmux qui reste ouverte après la déconnexion.
# Revenir dessus : tmux attach -t manager   ·   Le quitter sans l'arrêter : Ctrl+b puis d
set -euo pipefail
cd "$(dirname "$0")/../.."
export PATH="$HOME/.bun/bin:$HOME/.local/bin:$PATH"
git pull --ff-only || true
if tmux has-session -t manager 2>/dev/null; then echo "Le manager tourne déjà : tmux attach -t manager"; exit 0; fi
tmux new-session -d -s manager "claude --agent manager --channels plugin:telegram@claude-plugins-official"
echo "Manager démarré. Pour le voir : tmux attach -t manager"
