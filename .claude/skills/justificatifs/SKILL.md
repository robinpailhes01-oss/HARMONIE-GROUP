---
name: justificatifs
description: Joint la photo d'un ticket ou d'une facture fournisseur à la bonne transaction Qonto, et range la dépense. À utiliser dès que Robin envoie une photo de ticket, un PDF de facture d'achat, ou demande « mets ce ticket en compta ». Ne paie rien et ne supprime aucun justificatif sans l'OK de Robin.
---

# Justificatifs

1. **Lire le ticket** : date, montant TTC, marchand, TVA si elle est écrite. Si un de ces points est illisible, demande-le, ne le devine pas.
2. **Trouver la transaction** : `list_transactions` (débits), même montant, date à plus ou moins 5 jours, sur les deux comptes Qonto. Un seul résultat : c'est elle. Plusieurs ou aucun : montre les candidats à Robin et demande.
3. **Joindre** : `request_attachment_upload` (nom, type : PDF, JPEG ou PNG, 15 Mo au plus), envoie le fichier sur l'adresse donnée, puis `upload_attachment` avec la cible `transaction` et l'id de la transaction. Vérifie avec `list_transaction_attachments`.
4. **Ranger** la dépense avec le skill `classer-mouvements` (Luma, Harmonie Yacht, Perso ou 50-50) et passe `ticket_joint` à vrai dans `compta_mouvements`.
5. **Réponse à Robin** : une ligne (marchand, montant, date, classement) + « fait / pourquoi / à toi ».

Ne joins jamais un ticket à une transaction dont tu n'es pas sûr. Retirer un justificatif (`remove_transaction_attachment`) demande l'OK de Robin.
