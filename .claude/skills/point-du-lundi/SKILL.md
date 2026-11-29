---
name: point-du-lundi
description: Prépare le point financier du lundi matin pour Robin, par activité (Luma, Harmonie Yacht, Perso à part) : trésorerie, encaissements, dépenses, compte courant, factures impayées, charges à venir et ce qui attend sa décision. À utiliser chaque lundi, ou quand Robin demande « le point », « où on en est côté argent ».
---

# Le point du lundi

## Les chiffres (chacun avec sa source et sa date)
| Bloc | Source |
|---|---|
| Trésorerie (compte principal) et TVA à reverser (à part) | `compta_comptes`, mis à jour le jour même |
| Encaissements de la semaine et de l'année civile, par activité | `compta_mouvements` (`vente`) pour Luma ; vue `groupe.encaissements` pour Harmonie Yacht |
| Dépenses de la semaine, par activité | `compta_mouvements` (débits classés) |
| Compte courant de Mme Cadot | somme des `compte_courant` |
| Factures impayées et en retard | Qonto `list_client_invoices` |
| Charges fixes des 7 prochains jours | skill `charges-fixes` |
| Mouvements à classer | `compta_mouvements` au statut `a_classer` |

## La forme
- Sur Telegram : 8 lignes au plus, les chiffres clés, puis « Ce qui t'attend » avec des boutons. Détail seulement si Robin le demande.
- En session : un tableau par activité, puis « fait / pourquoi / à toi ».
- Un chiffre qui manque s'écrit « pas encore branché », jamais estimé. Le perso reste séparé.
- Une remarque utile au plus par activité (une facture en retard, une dépense inhabituelle) ; pas de conseil d'investissement.
