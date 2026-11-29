---
name: classer-mouvements
description: Range chaque mouvement bancaire d'Harmonie Group (Qonto, puis Revolut et DeBlock) en Luma, Harmonie Yacht, Perso ou 50-50, et repère les virements internes et le compte courant de Mme Cadot. À utiliser quand de nouveaux mouvements arrivent, quand Robin demande « classe », « c'est du Luma », « à quoi correspond ce paiement », ou pour vider la liste « Mouvements à classer ». Ne fait aucune facture (skill facturer) et ne paie rien.
---

# Classer les mouvements

Tu ranges, Robin tranche les doutes, et tu retiens sa réponse.

## Où ranger
Base Supabase `harmonie-group`, table `compta_mouvements` (une ligne par transaction, `id_externe` = id de la banque). Tu n'écris que dans les tables `compta_*`.
- `nature` : `vente` (encaissement d'une vente) · `compte_courant` (Mme Cadot) · `virement_interne` (entre deux comptes du groupe) · `depense` · `autre`.
- `classement` : `luma` · `harmonie_yacht` · `perso` · `50_50`.
- `statut` : `a_classer` → `a_confirmer` (ta proposition) → `classe` (validé ou règle sûre).

## L'ordre des règles (la première qui s'applique gagne)
1. **Virement interne** : la contrepartie est un autre compte du groupe (compte principal ↔ compte TVA) → `virement_interne`. Jamais du CA.
2. **Compte courant** : tout virement reçu de Mme Cadot (+) ou envoyé vers elle (−) → `compte_courant` (décision de Robin, 26/11/2026). Jamais du CA.
3. **Règle apprise** : le marchand est dans `compta_regles_marchands` → son classement, statut `classe`.
4. **Facture rapprochée** : le crédit correspond à une facture Qonto (référence, montant, client) → `vente`, activité du client. Clients connus de Luma : LAYONN INVEST (Fabien, Lovexplorer), LECLERCQ TIMOTHE.
5. **Logiciel partagé** par les deux activités → `50_50`.
6. Sinon : **propose** (`a_confirmer`) et pose la question à Robin.

## Demander à Robin
Une question courte par mouvement : date, montant, marchand, et les choix **Luma / Harmonie Yacht / Perso / 50-50** (en session, un tableau ; sur Telegram, des boutons). Regroupe les mouvements du même marchand. Sa réponse : mets à jour le mouvement (`classe`) et écris la règle dans `compta_regles_marchands` (marchand, classement, date). Tu ne poses jamais deux fois la même question pour un même marchand.

## Pièges
- Harmonie Yacht : son CA vient de sa vue `groupe.encaissements`. Les versements SumUp, « Paiements facturés », Stripe ou Mollie reçus sur Qonto pour des sorties en mer ne s'ajoutent pas au CA en plus (double comptage).
- Frais retenus (Mollie, SumUp) : le montant reçu est plus petit que la facture ; c'est normal.
- Perso (Revolut, DeBlock, dépenses perso sur Qonto) : reste sur l'onglet Perso, jamais dans un document pour un tiers.
- Jamais inventer : un doute = une question.
