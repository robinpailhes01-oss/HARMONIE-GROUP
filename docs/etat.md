# État d'Harmonie Group

**Dernière mise à jour : 26/11/2026 — session HARMONIE GROUP (comptable, factures, soldes)**

## Fait le 26/11 (comptable et soldes)
- Fiche `.claude/agents/comptable.md` (sonnet) et skill `.claude/skills/facturer/` écrits, validés par Robin pour la fiche ; le skill attend sa validation.
- MCP Qonto branché ; liste d'outils autorisés pour le comptable à ajouter à `comptable.md` (lecture, brouillons de factures, justificatifs ; jamais virements, cartes, liens de paiement).
- Base compta dans le projet Supabase `harmonie-group` : tables `compta_comptes`, `compta_mouvements`, `compta_regles_marchands` (migrations 003 à 005), rôle `groupe_lecture` (lecture seule). Les 2 comptes Qonto y sont, avec leur solde daté.
- PR « soldes » : les cartes « Trésorerie (compte principal) » et « TVA à reverser » de l'onglet Groupe lisent `compta_comptes`. Tout le reste reste « Pas branché ». Les virements internes principal ↔ TVA ne comptent jamais dans le CA (Qonto les range à tort en « Chiffre d'affaires »).
- Compte courant de Mme Cadot et CA Luma (encaissé, TTC, année civile) : mouvements enregistrés dans `compta_mouvements` (colonne `nature`, migration 006) et affichés sur les onglets Groupe et Luma (PR suivante). CA Harmonie Yacht, SumUp, Stripe, Mollie : pas encore classés ; en attente des réponses de Robin.
- Factures LAYONN INVEST : `F-2026-011` (480 €, V2 Céleste) finalisée et payée : **bonne**. `F-2026-013` (450 € TTC, V1 Céleste) finalisée, payée au 03/11/2026 (versement Mollie de 441,20 €), PDF envoyé à Robin. **À défaire** : avoir `A-2026-001` (−490 €) et facture `F-2026-012` (490 €), faits à tort (la facture F-2025-001 « prospection » était bonne) ; voir `contexte/decisions.md` du 26/11.

## Où on en est
- **Contexte fusionné** dans `main` le 23/11 (PR #2). La production du tableau de pilotage suit `main`.
- **Contexte commun** : en place dans `contexte/` (socle, groupe, organisation, voix, décisions, questions ouvertes, index). Le socle est installé dans chaque nouvelle session de l'environnement cloud « Robin » par son script de démarrage (à confirmer à la prochaine session neuve).
- **Tableau de pilotage** : la carapace est en ligne sur harmoniegroup.vercel.app (connexion validée par Robin le 22/11). Aucune donnée branchée ; pas de mode démo.
- **Prochain agent** : le comptable (nouvelle conversation, message de démarrage prêt).

## À faire
2. Sécurité de la connexion avant de brancher des données : limite d'essais par IP (pare-feu Vercel), refus d'un code déjà utilisé, retirer `HG_TOTP_ENROLL` après le scan. Couper toutes les sessions : changer `HG_SESSION_SECRET`.
3. Accès en lecture seule aux bases : relais envoyé au QG le 22/11 (id f8bbdcb9-80c5-4991-b10b-2c5fb56a71d5) pour un schéma `groupe` + rôle `groupe_lecture` sur `luma-agence` et une vue datée des encaissements. Base Harmonie Yacht : inviter le compte Supabase de Claude dans l'organisation `harmonieyacht` (rôle Developer), quand Robin le décide.

## Points d'attention
- Qonto : la décision Luma du 10/11 cite `lib/qonto/`, qui n'existe pas (le code est dans `robin-lp/lib/studio/qonto.ts`). Le groupe lit les transactions synchronisées par Harmonie Yacht.
- La compta d'Harmonie Yacht contient aussi les mouvements Luma et perso (même compte Qonto).
- Restauration Harmonie Yacht incomplète (4 820 / 4 880 lignes) : ses chiffres peuvent être faux d'ici là.
- Luma n'a pas de CA daté (`luma_v_stats` est un cumul) : il faudra une vue datée pour l'année 2027.
- Période du CA : année civile (décision du 22/11).

## À vérifier (26/11/2026)
- **Avoir `A-2026-001` (−490 €) + facture `F-2026-012` (490 €) sur LAYONN INVEST** : faits sur la base d'un virement du 31/10/**2025** (« PAIEMENT LOGICIEL IA », facture `F-2025-001` « prospection commerciale »). Or la base Luma dit que la V1 de Lovexplorer (agent Céleste) vaut **450 € TTC, encaissés**, et sa proposition la date du 16/10/**2026**. L'identification V1 = F-2025-001 est donc probablement fausse. Les factures ont déjà été envoyées au client. À trancher avec Robin avant toute autre écriture.
- Mot de passe du rôle `groupe_lecture` : tapé dans le chat par Robin (donc à changer) ; variable `COMPTA_LECTURE_URL` pas encore posée dans Vercel.

## Feuille de route du comptable jusqu'à la production (28/11/2026)
📱 = faisable par Robin depuis son téléphone.

**A. Sécurité**
1. Fusionner la PR n° 6 (outils Qonto en liste fermée, règles ask/deny) — Robin : « OK fusion » 📱
2. Vérifier dans une session neuve que les outils interdits ont disparu — Claude
3. Donner au comptable un accès en écriture limité aux seules tables `compta_*` (rôle dédié), au lieu de l'accès administrateur — Claude, OK de Robin pour la migration 📱

**B. Données complètes**
4. Skill `classer-mouvements` + règles par marchand — Claude, réponses de Robin 📱
5. Importer tout l'historique Qonto (depuis 09/2025, entrées et sorties) dans `compta_mouvements`, classé — Claude
6. Trancher les encaissements inconnus (Stripe, J. Jorge, Mlle Radisson, Mangopay, Mollie) — Robin 📱
7. Harmonie Yacht : OK à la migration 📱, mot de passe du rôle `groupe_lecture_hy` (plus simple sur ordinateur), `HY_LECTURE_URL` dans Vercel ; puis carte CA Harmonie Yacht sans double comptage des versements SumUp — Robin puis Claude
8. Synchro SumUp d'Harmonie Yacht : `SUMUP_MERCHANT_CODE` dans ses secrets Supabase — Robin / session Harmonie Yacht
9. Revolut et DeBlock : export CSV depuis les applis → onglet Perso — Robin 📱 puis Claude

**C. Automatique**
10. Mise à jour chaque matin (tâche planifiée) : soldes et nouveaux mouvements depuis Qonto — Claude, OK de Robin 📱
11. Brouillon de facture préparé dès qu'un virement client arrive, OK de Robin avant de finaliser — Claude
12. Skill `justificatifs` : photo de ticket → jointe à la transaction Qonto — Claude, tickets de Robin 📱
13. Skill `charges-fixes` + liste des abonnements, impôts, URSSAF — Robin dicte 📱, Claude écrit
14. Skill `point-du-lundi` + tâche planifiée du lundi matin — Claude

**D. Tableau de pilotage**
15. Cartes restantes : CA Harmonie Yacht, CA total, dépenses par activité, dépenses perso, mouvements à classer, graphique par mois ; HT ou TTC — Claude
16. Sécurité de la connexion avant d'ajouter des données (limite d'essais, code déjà utilisé refusé, `HG_TOTP_ENROLL` retiré) — Claude + Robin

**E. Expert-comptable et conformité**
17. Note à l'expert-comptable : F-2026-012 et avoir A-2026-001 à défaire, date de F-2026-013, HT/TTC, TVA des nuits à bord, mentions de la SAS, pénalités — Claude rédige, Robin envoie 📱
18. Activer la plateforme agréée de Qonto (facture électronique) — Robin dans l'appli Qonto 📱

**F. Telegram (le but final)**
19. Manager sur le VPS, Telegram avec boutons OK / Non, mêmes garde-fous dans l'Agent SDK — Claude, choix du VPS par Robin
20. Test de bout en bout : virement reçu → facture préparée → OK sur Telegram → PDF → tableau à jour — Claude + Robin 📱

## Factures de décembre 2026
- 15/12 : facture d'acompte `F-2026-014` (SARL Domaine de la Tour - Montpellier, proposition 2026-11-D01, 250 € HT = 300 € TTC, 50 % de la mise en place), finalisée et **envoyée par mail** à contrat@domaine-de-la-tour-montpellier.fr (copie à Robin), sur son OK. Paiement pas encore reçu ; échéance 30/12. Solde de 300 € TTC à facturer à l'installation, en rappelant F-2026-014.
- À vérifier : versement de 114,70 € de Mme Cadot le 03/12 (compte courant, pas encore en base) ; référence « SATD » sur un virement interne du 11/12 (saisie administrative ?), signalée à Robin.
- 15/12 : mail de Qonto Developers « Endpoint sunset » : des requêtes avec une **clé API Qonto** appellent `/v1|v2/organizations/{slug}`, fermés le **01/02/2027**. Ni le comptable (MCP, OAuth, pas de clé) ni le code sur `main` de Luma (`lib/studio/qonto.ts`, `/v2/organization`) ni d'Harmonie Yacht (`qonto-sync`, `/organization`) n'appellent cette adresse. Source à trouver : un autre outil ayant la clé (ancien Hermes/VPS ?). À faire : liste des clés API dans Qonto, supprimer celles qui ne servent plus ; transmettre aux sessions Luma et Harmonie Yacht pour vérification.
