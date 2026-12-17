# Scénario 06  : réunir le jour, le mois et l'année dans une seule colonne

## 1. Changement dans le schéma

Dans `resource_capacity`, la date à partir de laquelle une personne a une certaine capacité de travail est répartie sur trois colonnes. On les réunit dans `effective_date`, de type `DATE`. Par exemple, `2024`, `2` et `29` donnent `2024-02-29`. Le SQL reprend `day_of_month` du scénario 02. Dans la base d'origine, le jour s'appelle `cap_day`.

Mettre la saisie des capacités en pause, puis repérer les dates impossibles, comme un 31 avril. Corriger les lignes trouvées avant de copier les dates.

```sql
SELECT resource_id, project_id, cap_year, cap_month, day_of_month
FROM resource_capacity
WHERE CASE
    WHEN cap_year NOT BETWEEN 1000 AND 9999 OR cap_month NOT BETWEEN 1 AND 12 THEN 1
    ELSE day_of_month NOT BETWEEN 1 AND DAY(LAST_DAY(CONCAT_WS('-', cap_year, cap_month, '01')))
END;
```

Remplir `effective_date`. La requête suivante recherche une date vide ou deux lignes pour la même ressource, le même projet et le même jour.

```sql
ALTER TABLE resource_capacity ADD COLUMN effective_date DATE NULL;
UPDATE resource_capacity
SET effective_date = STR_TO_DATE(CONCAT_WS('-', cap_year, cap_month, day_of_month), '%Y-%c-%e');

SELECT resource_id, project_id, effective_date, COUNT(*) AS lignes
FROM resource_capacity
GROUP BY resource_id, project_id, effective_date
HAVING effective_date IS NULL OR COUNT(*) > 1;
```

Si cette recherche donne zéro ligne, remplacer la clé primaire et supprimer les trois anciennes colonnes. La nouvelle clé commence par `resource_id` et `project_id`, les deux colonnes qui relient la capacité à la ressource.

```sql
ALTER TABLE resource_capacity
    DROP PRIMARY KEY,
    MODIFY effective_date DATE NOT NULL,
    ADD PRIMARY KEY (resource_id, project_id, effective_date),
    DROP COLUMN cap_year, DROP COLUMN cap_month, DROP COLUMN day_of_month;
```

## 2. Impact sur le code

Avec `Ctrl+Shift+F`, chercher `cap_year` pour retrouver les requêtes sur la date. Dans `ResourceCapacityTO`, chercher `Calendar.MONTH` et `getDate()`. Dans le script de création, `insert into resource_capacity` retrouve aussi les premières capacités. Cet `INSERT` doit nommer les colonnes et prendre la date du projet avec `DATE(p.creation_date)`.

### 2.1. Modifications obligatoires : chaînes SQL de la couche DAO

| Fichier | Lignes | Contenu |
|---|---|---|
| `ResourceCapacityDAO.java` | 102, 105, 151, 155, 210, 213 | Chercher par `effective_date`. Trier la liste par projet puis par date croissante. Pour trouver la dernière capacité d'une personne dans un projet, trier par date décroissante. |
| `ResourceCapacityDAO.java` | 235, 241, 265, 276, 294, 299 | Passer une seule date aux requêtes d'ajout, de modification et de suppression. Décaler les paramètres qui suivent. |
| `ResourceCapacityDAO.java` | 336–338 | Lire `effective_date` dans le résultat SQL et en tirer le jour, le mois et l'année pour l'objet Java. |

**Vérification.** Pour la même personne et le même projet, saisir une capacité au 31 décembre puis une autre au 1er janvier suivant. Celle de janvier doit ressortir comme la plus récente. Dans le formulaire journalier, saisir 4 heures au 29 février 2024, puis remplacer 4 par 6. Il doit rester une seule ligne de 360 minutes pour ce jour (`ResCapacityEditAction.java`, lignes 194–198 et 224–241). Un deuxième `INSERT` SQL avec la même clé doit être refusé par la base.

### 2.2. Modification optionnelle

L'objet Java peut garder `getDay()`, `getMonth()` et `getYear()`. Pour janvier, il attend la valeur 1. `ResourceCapacityTO.java` fait déjà la conversion vers `Calendar.MONTH`, où janvier vaut 0 (lignes 60 et 71–72). On peut aussi adapter le formulaire pour qu'il utilise directement la date.

## 3. Synthèse

| Élément | Modification nécessaire |
|---|---|
| Date, données existantes et clé primaire | Oui |
| Requêtes de lecture, d'écriture et de tri | Oui |
| Création des premières capacités | Oui |
| Remplacement des trois méthodes Java | Optionnel |

**Conclusion :** une seule date suffit pour enregistrer une capacité et retrouver celle qui s'applique en dernier.
