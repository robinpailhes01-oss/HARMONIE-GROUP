# Plan : le manager sur Telegram (ticket → compta)

Préparé le 29/11/2026. Rien n'est construit. Décisions déjà prises : un seul manager global sur Telegram, sur un VPS, avec Claude Code (Agent SDK), qui lit les mêmes fichiers que les sessions (`contexte/decisions.md`, 22/11).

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
