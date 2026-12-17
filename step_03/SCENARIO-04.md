# Scénario 04  : renommer le numéro de bon de commande et retirer le contact de la facture

## 1. Changement dans le schéma

Le numéro de bon de commande, `purchase_order`, devient `purchase_order_number` dans `invoice` et `invoice_history`. On supprime aussi `contact` de la facture. Dans l'historique, ce champ permet de retrouver le nom saisi à l'époque.

Avant de retirer un contact à conserver, vérifier qu'il figure dans l'historique de la facture. Si nécessaire, enregistrer une dernière version datée, avec le contact, l'auteur, le statut et le total.

```sql
ALTER TABLE invoice_history
    CHANGE purchase_order purchase_order_number VARCHAR(40) NULL;
ALTER TABLE invoice
    CHANGE purchase_order purchase_order_number VARCHAR(40) NULL,
    DROP COLUMN contact;
```

## 2. Impact sur le code

Dans `InvoiceHistoryDAO.java`, placer le curseur sur `insert(TransferObject, Connection)` (ligne 34). Ouvrir **Call Hierarchy** et afficher les méthodes qui l'appellent. On retrouve `InvoiceDAO.insert` (appel ligne 73) et `InvoiceDAO.update` (appel ligne 109). Juste avant ces appels, les deux méthodes créent un `InvoiceHistoryTO`. En ouvrant son constructeur, on voit où le bon de commande et le contact sont copiés dans l'historique (lignes 50 et 51).

### 2.1. Modifications obligatoires : chaînes SQL de la couche DAO

| Fichier | Lignes | Contenu |
|---|---|---|
| `InvoiceDAO.java` | 51, 61, 62, 94, 103, 104, 159, 291, 340, 347 | Utiliser le nouveau nom du bon et retirer le contact des lectures et des écritures. Décaler le paramètre `id` dans l'`UPDATE`. |
| `InvoiceHistoryDAO.java` | 41, 55, 56, 80, 118, 128 | Renommer le bon. Lire le contact des anciennes versions et écrire `NULL` pour les nouvelles. |
| `InvoiceHistoryTO.java` | 50, 51 | Lors de la copie d'une facture, reprendre son bon et laisser le contact vide. |
| `InvoiceAction.java` et `manageInvoice.jsp` | 303, 333 (action) et 186, 299 (JSP) | Retirer le contact du formulaire et de la liste des factures. |

**Vérification.** Une ancienne facture porte le bon « BC-12 » et le contact « Alice ». Changer le bon en « BC-13 ». Dans `invoiceHistory.jsp` (lignes 59 et 64), on doit voir « BC-12 » avec Alice sur l'ancienne ligne et « BC-13 » avec un contact vide sur la nouvelle.

### 2.2. Modification optionnelle

En Java, la propriété du bon peut garder le nom `purchaseOrder`. Si on choisit `purchaseOrderNumber`, il faut aussi adapter les formulaires et les listes qui l'utilisent.

## 3. Synthèse

| Élément | Modification nécessaire |
|---|---|
| Tables `invoice` et `invoice_history` et scripts de création | Oui |
| Lecture et écriture des factures et de leur historique | Oui |
| Formulaire et liste des factures | Oui |
| Renommage de `purchaseOrder` en Java | Optionnel |

**Conclusion :** une nouvelle facture se saisit sans contact. Une personne qui consulte une ancienne version doit toujours pouvoir y lire le contact d'origine.
