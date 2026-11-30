# Plan : le manager sur Telegram (ticket → compta)

Préparé le 29/11/2026, choix confirmé le 30/11 : VPS + Claude Code + plugin Telegram officiel. Rien n'est encore installé. Décisions déjà prises : un seul manager global sur Telegram, sur un VPS, avec Claude Code (Agent SDK), qui lit les mêmes fichiers que les sessions (`contexte/decisions.md`, 22/11).

## Le parcours visé
1. Robin envoie une photo de ticket (ou un message, un vocal) au bot Telegram.
2. Le manager reconnaît une tâche de compta et la passe au comptable (`.claude/agents/comptable.md`).
3. Le comptable applique le skill `justificatifs` : lit le ticket, trouve la transaction Qonto, joint la photo, range la dépense.
4. Robin reçoit une réponse courte avec des boutons OK / Non quand une décision est nécessaire (classement douteux, facture à finaliser).

## Ce qu'il faut avant de construire
| # | Quoi | Qui |
|---|---|---|
| 1 | Choisir le VPS : garder le Hostinger d'Hermes ou en prendre un nouveau (OVH ~3,81 € HT ou Hetzner ~6 €/mois) | Robin |
| 2 | Créer le bot Telegram (avec @BotFather) ; le jeton va dans les secrets du VPS, jamais dans le chat | Robin |
| 3 | Clé Anthropic pour le VPS, avec un plafond de dépense | Robin |
| 4 | Connexion Qonto sur le VPS (mode de connexion du MCP officiel à vérifier dans docs.qonto.com/mcp) | Claude puis Robin |
| 5 | Reprendre sur le VPS les mêmes garde-fous que `.claude/settings.json` : règles « deny » et « ask », boutons OK / Non via `canUseTool` | Claude |
| 6 | Liste blanche : seul le compte Telegram de Robin peut parler au bot | Claude |
| 7 | Vérifier que le plugin Telegram officiel accepte bien les photos et les vocaux (non confirmé au 22/11) | Claude |

## Points d'attention (recherche du 22/11)
- Agent SDK : `settingSources: ["project"]` et mémoire automatique coupée, pour que la mémoire reste dans les fichiers du dépôt.
- Un message reçu peut contenir des instructions piégées : le manager ne les suit jamais sans l'OK de Robin.
- Coûts : plafond par session ; le point du lundi peut passer par l'API Batch (−50 %).

## Ce que dit la doc du plugin Telegram (vérifié le 30/11/2026)
- Lancement : `claude --channels plugin:telegram@claude-plugins-official`, dans un terminal qui reste ouvert (tmux ou service). Statut : « research preview ».
- **Photos : oui** (enregistrées dans `~/.claude/channels/telegram/inbox/`, Claude les lit ; mieux vaut les envoyer « en fichier », Telegram compresse sinon). Vocaux : non précisé.
- Réponses : texte et fichiers (PDF de facture). Boutons : non précisé ; l'accord se donne en répondant `yes <code>` / `no <code>` (relais de permission, Claude Code 2.1.234 ou plus), à vérifier au premier test.
- Jeton : `/telegram:configure <jeton>`, tapé par Robin dans le terminal du VPS (jamais dans le chat). Accès : appairage par code puis `/telegram:access policy allowlist` (Robin seul).
- Qonto sur le VPS : connexion du MCP officiel à refaire là-bas (à vérifier à l'installation).

## Qonto sur le VPS (vérifié le 30/11/2026, docs.qonto.com/mcp)
- Adresse : `https://mcp.qonto.com/mcp` (HTTP). Connexion **OAuth seulement** (pas de clé API) : dans Claude Code, `/mcp` puis « Authenticate ». Le cas d'un serveur sans navigateur n'est pas documenté : à tester (copier le lien d'autorisation sur le téléphone).
- **Nommer le serveur `Qonto`** (`claude mcp add --transport http Qonto https://mcp.qonto.com/mcp`) : les règles ask/deny de `.claude/settings.json` et la liste d'outils du comptable utilisent le préfixe `mcp__Qonto__`. Un autre nom les rendrait inopérantes.
- Qonto ne permet pas de couper ses outils d'écriture côté serveur : la sécurité repose sur nos règles « deny », les droits OAuth accordés et la double authentification Qonto (aucun virement possible par le MCP).

## Installation pas à pas (préparée le 30/11/2026)
Depuis la console du VPS (connecté en root) :
1. `apt-get update -y && apt-get install -y gh git` puis `gh auth login --web` : GitHub affiche un **code à 8 caractères** ; Robin ouvre github.com/login/device sur son téléphone et le tape.
2. `gh repo clone robinpailhes01-oss/HARMONIE-GROUP harmonie-group && cd harmonie-group`
3. `bash scripts/vps/installer.sh` (Bun, Claude Code, plugin Telegram).
4. `claude` : connexion avec le compte claude.ai (touche `c` pour copier le lien, l'ouvrir sur le téléphone, recoller le code). Les connecteurs claude.ai, dont **Qonto**, arrivent alors tout seuls (outils `mcp__claude_ai_Qonto__…`, couverts par nos règles ask/deny). Vérifier avec `/mcp` que Qonto est là et que les outils interdits n'apparaissent pas utilisables.
5. Dans Claude : `/telegram:configure <jeton>` (Robin tape le jeton), puis appairage : Robin écrit au bot, recopie le code, `/telegram:access pair <code>` puis `/telegram:access policy allowlist`.
6. `bash scripts/vps/demarrer.sh` : le manager tourne dans tmux (`claude --agent manager --channels …`).
7. Test : une photo de ticket envoyée au bot → jointe à la transaction Qonto.

Points à vérifier pendant l'installation : nom exact du connecteur Qonto côté claude.ai (préfixe des outils), relais des demandes d'accord sur Telegram (Claude Code 2.1.234+), vocaux.

## Connecteurs ouverts sur le VPS (décision du 30/11/2026)
Étape 1 : **seulement Qonto**. Les autres connecteurs claude.ai (Gmail, Agenda, Drive, Supabase, Vercel, GitHub, Figma, Dropbox, Zernio, HeyGen…) sont bloqués par des règles « deny » `mcp__claude_ai_<Nom>` dans `.claude/settings.json`. **À vérifier à l'installation** avec `/mcp` : le nom exact de chaque connecteur ; un nom différent laisserait le connecteur ouvert. On en rouvre un quand le manager en a besoin, avec ses propres règles (ex. Gmail : OK de Robin avant tout envoi ; Supabase : rôle limité à la compta).
