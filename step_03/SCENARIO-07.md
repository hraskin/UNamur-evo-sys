# Scénario 07  : enregistrer le prix des factures avec deux décimales

## 1. Changement dans le schéma

Pour un article à 12,50, Plandora enregistre aujourd'hui `1250` dans `invoice_item.price`. Le prix devient `unit_price` et la base enregistre directement `12.50`. La quantité `amount` devient `quantity`. Il faut aussi convertir les totaux des anciennes factures dans `invoice_history`.

Mettre la saisie des factures en pause. Copier les prix et les totaux depuis les anciennes colonnes, puis comparer chaque montant à sa valeur d'origine.

```sql
ALTER TABLE invoice_item ADD COLUMN unit_price DECIMAL(20,2) NULL;
ALTER TABLE invoice_history CHANGE total_price total_price_cents BIGINT NULL;
ALTER TABLE invoice_history ADD COLUMN total_price DECIMAL(20,2) NULL;

UPDATE invoice_item SET unit_price = price * 0.01;
UPDATE invoice_history SET total_price = total_price_cents * 0.01, creation_date = creation_date;

SELECT invoice_id, invoice_item_id FROM invoice_item
WHERE unit_price IS NULL OR unit_price * 100 <> price;
SELECT invoice_id, creation_date FROM invoice_history
WHERE NOT (total_price * 100 <=> total_price_cents);
```

Les deux `SELECT` doivent donner zéro ligne. Le second vérifie aussi qu'un ancien total vide (`NULL`) est toujours vide. L'affectation `creation_date = creation_date` garde la date de l'événement, même si MySQL met cette colonne à jour automatiquement. On peut alors supprimer les colonnes en centimes.

```sql
ALTER TABLE invoice_item
    MODIFY unit_price DECIMAL(20,2) NOT NULL,
    CHANGE amount quantity INT NOT NULL,
    DROP COLUMN price;
ALTER TABLE invoice_history DROP COLUMN total_price_cents;
```

## 2. Impact sur le code

Faire un **test unitaire** sur `InvoiceTO.getTotal()`. Dans IntelliJ, placer `InvoiceTotalTest.java` à côté de `ReportTOTest.java` dans `java/com/tests` et lancer `testTotalAvecRemise` avec JUnit. Le test crée une facture en mémoire, calcule le total de deux articles, puis ajoute une remise de 0,75.

```java
package com.tests;

import com.pandora.InvoiceItemTO;
import com.pandora.InvoiceTO;
import com.pandora.helper.StringUtil;
import java.util.Locale;
import java.util.Vector;
import junit.framework.TestCase;

public class InvoiceTotalTest extends TestCase {
    public void testTotalAvecRemise() {
        Vector<InvoiceItemTO> lignes = new Vector<InvoiceItemTO>();
        lignes.add(ligne("12,50", 2, 1));
        InvoiceTO facture = new InvoiceTO();
        facture.setItemsList(lignes);
        assertEquals(2500L, facture.getTotal().longValue());

        lignes.add(ligne("0,75", 1, -1));
        assertEquals(2425L, facture.getTotal().longValue());
    }

    private InvoiceItemTO ligne(String prix, int quantite, int signe) {
        InvoiceItemTO ligne = new InvoiceItemTO();
        ligne.setPrice(StringUtil.getStringToCents(prix, Locale.FRANCE));
        ligne.setAmount(quantite);
        ligne.setTypeIndex(signe);
        return ligne;
    }
}
```

| Cas testé | Résultat obtenu avec Plandora 1.14.0 (centimes) | Total attendu après la migration (décimal) |
|---|---|---|
| Deux articles à 12,50 | `2500` | 25,00 |
| Même facture avec une ligne de 0,75 à déduire | `2425` | 24,25 |

Pour retrouver le calcul, ouvrir `getTotal()` dans `InvoiceTO.java`. À la ligne 55, la méthode appelle `InvoiceItemTO.calculatePrice()` pour obtenir le prix avec son signe, puis le multiplie par la quantité. Le signe est appliqué à la ligne 23 de `InvoiceItemTO.java`. Après la migration, donner au test les prix décimaux `12.50` et `0.75` et comparer les totaux en `BigDecimal` pour vérifier aussi les centimes.

### 2.1. Modifications obligatoires : chaînes SQL de la couche DAO

| Fichier | Lignes | Contenu |
|---|---|---|
| `InvoiceDAO.java` | 212, 216, 232, 235, 269, 323, 324 | Utiliser les nouveaux noms. Lire et écrire le prix avec `getBigDecimal` et `setBigDecimal`. La quantité est un entier. |
| `InvoiceHistoryDAO.java` | 42, 59, 60, 81, 129 | Lire et enregistrer le total avec ses décimales, ou `NULL` si le total est vide. |
| `InvoiceItemTO.java` et `InvoiceTO.java` | 20, 23 (article) et 55 (facture) | Calculer le total en `BigDecimal` avec le prix, la quantité et le signe donné par `type_index`. Adapter aussi le type du total dans l'historique. |
| `InvoiceItemAction.java` et `InvoiceAction.java` | 57, 112, 151, 155 (article) et 319 (facture) | Lire le prix saisi avec la virgule ou le point prévu par la langue du formulaire. Retirer les conversions en centimes. |
| `InvoicePriceDecorator.java` et `InvoiceTotalDecorator.java` | 27 (prix) et 42, 49 (totaux) | Afficher le montant et son signe sans le diviser à nouveau par 100. |
| `InvoiceIncomeHighchartGadget.java` | 121, 145, 146 | Utiliser les nouveaux noms dans la somme. Lire le résultat comme un décimal et retirer la division par 100. `Integer.parseInt` échoue sur `24.25`. |
| `original_mysql.sql` et `AccountabilityReport.jrxml` | 1330 (script) et 14, 18, 31, 34, 238, 247 (rapport) | Calculer `ii.quantity * ii.unit_price` pour les factures et `i.value * 0.01` pour les coûts. Lire `value` en `BigDecimal` et retirer les `intValue()/100` du rapport. |

Adapter aussi la requête du rapport enregistrée dans `report.sql_text` et celle du script de création. Elles filtrent les factures payées (`state_machine_order=100`) et les projets choisis. Garder ces filtres et recréer le fichier `.jasper` à partir du `.jrxml`.

**Vérification.** Avec les deux articles et la remise du test, la facture et sa nouvelle ligne d'historique doivent afficher 24,25. Marquer la facture comme payée. Si le seul autre montant du projet est un coût de 1 250 centimes, le solde du rapport doit être de 11,75 (24,25 moins 12,50).

### 2.2. Modification optionnelle

En Java, on peut aussi renommer `getAmount()` en `getQuantity()` et `getPrice()` en `getUnitPrice()`.

## 3. Synthèse

| Élément | Modification nécessaire |
|---|---|
| Prix, quantités et anciens totaux | Oui |
| Saisie, calcul et affichage des montants | Oui |
| Rapport financier et graphique des recettes | Oui |
| Renommage des méthodes Java | Optionnel |

**Conclusion :** le passage aux décimales touche aussi les écrans et les rapports. Si un écran divise encore par 100, il affiche un total cent fois trop petit.
