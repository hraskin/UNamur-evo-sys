# Scénario 08  : enregistrer les impacts d'un risque et garder son historique

## 1. Changement dans le schéma

Le formulaire d'un risque présente quatre cases. Par exemple, un retard de livraison peut toucher à la fois le **coût** et le **délai** d'un projet. Aujourd'hui, Plandora enregistre une valeur dans chacune des quatre colonnes de `risk`. À chaque enregistrement, il copie aussi ces valeurs dans `risk_history`.

On propose d'enregistrer **une ligne par case cochée**. Si on coche deux cases, on écrit deux lignes. Deux nouvelles tables vont recevoir ces lignes, `risk_impact` pour la fiche actuelle et `risk_history_impact` pour ses anciennes versions. La colonne `impact` a un autre usage. Elle donne le niveau global du risque.

| Colonne actuelle | Valeur dans les nouvelles tables | Case du formulaire |
|---|---|---|
| `impact_cost` | `COST` | Coût |
| `impact_time` | `TIME` | Délai |
| `impact_quality` | `QUALITY` | Qualité |
| `impact_scope` | `SCOPE` | Périmètre du projet |

**Exemple du risque R7.** Le 3 mars, Alice coche « coût » et « délai » au statut S. Le 4 mars, elle décoche « délai ». Si elle rouvre la fiche, elle doit voir « coût ». Si elle ouvre sa version du 3 mars au statut S, elle doit retrouver les deux cases qu'elle avait cochées.

| Fiche ou version de R7 | Coût | Délai | Qualité | Périmètre | Lignes à créer |
|---|---|---|---|---|---|
| Fiche actuelle après le 4 mars | 1 | 0 | NULL | 0 | `COST` |
| Version d'Alice du 3 mars, statut S | 1 | 1 | NULL | 0 | `COST`, `TIME` |
| Version d'Alice du 4 mars, statut S | 1 | 0 | NULL | 0 | `COST` |

**Étape 1. Créer les deux tables.** Pour retrouver la fiche actuelle, le numéro du risque suffit. Dans `risk_history`, chaque version est identifiée par le risque, le statut, la date avec l'heure et l'auteur. Alice et Bob peuvent enregistrer le même risque à la même seconde. C'est pourquoi `risk_history_impact` reprend les quatre colonnes de la clé.

```sql
CREATE TABLE risk_impact (
    risk_id VARCHAR(10) NOT NULL,
    impact_code ENUM('COST', 'TIME', 'QUALITY', 'SCOPE') NOT NULL,
    PRIMARY KEY (risk_id, impact_code),
    FOREIGN KEY (risk_id) REFERENCES risk (id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE risk_history_impact (
    risk_id VARCHAR(10) NOT NULL,
    risk_status_id VARCHAR(10) NOT NULL,
    creation_date TIMESTAMP NOT NULL,
    user_id VARCHAR(10) NOT NULL,
    impact_code ENUM('COST', 'TIME', 'QUALITY', 'SCOPE') NOT NULL,
    PRIMARY KEY (risk_id, risk_status_id, creation_date, user_id, impact_code),
    FOREIGN KEY (risk_id, risk_status_id, creation_date, user_id)
        REFERENCES risk_history (risk_id, risk_status_id, creation_date, user_id)
        ON DELETE CASCADE
) ENGINE=InnoDB;
```

La clé primaire empêche d'ajouter deux fois `COST` à la même version. La clé étrangère relie chaque impact à une fiche ou à une version existante. Pour que MySQL accepte ces liens, reprendre les types des colonnes d'origine et, pour le texte, les mêmes règles de comparaison. Les tables utilisent ici le moteur InnoDB.

**Étape 2. Préparer la liste des cases à copier.** Mettre les modifications de risques en pause, puis garder une copie de `risk` et de `risk_history`. Maintenir la pause jusqu'à la fin de la migration. Faire la copie et les vérifications dans la même connexion SQL, car les tables temporaires ne sont visibles que depuis cette connexion.

Dans `RiskDAO.java` et `RiskHistoryDAO.java`, Java enlève les espaces avant de comparer la valeur à `"1"`. Seule cette valeur coche la case. `'0'` ou `NULL` donnent une case vide. Si la base contient une autre valeur, vérifier son usage avant de supprimer les anciennes colonnes.

```sql
CREATE TEMPORARY TABLE expected_risk_impact AS
SELECT id AS risk_id, 'COST' AS impact_code FROM risk WHERE TRIM(impact_cost) = '1'
UNION ALL
SELECT id, 'TIME' FROM risk WHERE TRIM(impact_time) = '1'
UNION ALL
SELECT id, 'QUALITY' FROM risk WHERE TRIM(impact_quality) = '1'
UNION ALL
SELECT id, 'SCOPE' FROM risk WHERE TRIM(impact_scope) = '1';

CREATE TEMPORARY TABLE expected_history_impact AS
SELECT risk_id, risk_status_id, creation_date, user_id, 'COST' AS impact_code
FROM risk_history WHERE TRIM(impact_cost) = '1'
UNION ALL
SELECT risk_id, risk_status_id, creation_date, user_id, 'TIME'
FROM risk_history WHERE TRIM(impact_time) = '1'
UNION ALL
SELECT risk_id, risk_status_id, creation_date, user_id, 'QUALITY'
FROM risk_history WHERE TRIM(impact_quality) = '1'
UNION ALL
SELECT risk_id, risk_status_id, creation_date, user_id, 'SCOPE'
FROM risk_history WHERE TRIM(impact_scope) = '1';
```

La première liste lit `risk` et la seconde lit chaque ligne de `risk_history`. Copier l'état actuel de R7 dans toutes ses versions ferait disparaître le délai coché par Alice le 3 mars.

**Étape 3. Copier les lignes.** Pour chaque case de la liste, chercher si elle existe déjà dans la nouvelle table. Le `LEFT JOIN` et le test `IS NULL` permettent d'ajouter uniquement les lignes manquantes. En plaçant les deux copies dans la même transaction, on pourra les valider ou les annuler ensemble.

```sql
START TRANSACTION;

INSERT INTO risk_impact (risk_id, impact_code)
SELECT e.risk_id, e.impact_code
FROM expected_risk_impact e
LEFT JOIN risk_impact a USING (risk_id, impact_code)
WHERE a.risk_id IS NULL;

INSERT INTO risk_history_impact
    (risk_id, risk_status_id, creation_date, user_id, impact_code)
SELECT e.risk_id, e.risk_status_id, e.creation_date, e.user_id, e.impact_code
FROM expected_history_impact e
LEFT JOIN risk_history_impact a
    USING (risk_id, risk_status_id, creation_date, user_id, impact_code)
WHERE a.risk_id IS NULL;
```

**Étape 4. Vérifier les lignes dans les deux sens.** Dans l'ordre, les quatre requêtes recherchent un impact manquant sur une fiche, un impact en trop sur une fiche, un impact manquant dans l'historique et un impact en trop dans l'historique. Chacune doit renvoyer zéro ligne.

```sql
SELECT e.* FROM expected_risk_impact e
LEFT JOIN risk_impact a USING (risk_id, impact_code)
WHERE a.risk_id IS NULL;

SELECT a.* FROM risk_impact a
LEFT JOIN expected_risk_impact e USING (risk_id, impact_code)
WHERE e.risk_id IS NULL;

SELECT e.* FROM expected_history_impact e
LEFT JOIN risk_history_impact a
    USING (risk_id, risk_status_id, creation_date, user_id, impact_code)
WHERE a.risk_id IS NULL;

SELECT a.* FROM risk_history_impact a
LEFT JOIN expected_history_impact e
    USING (risk_id, risk_status_id, creation_date, user_id, impact_code)
WHERE e.risk_id IS NULL;
```

Si les quatre résultats sont vides, valider la copie avec `COMMIT`. Si une ligne ressort, noter le risque, la version et l'impact, puis annuler la copie avec `ROLLBACK`. Comparer cette ligne aux anciennes valeurs. Si un impact en trop était déjà présent avant la copie, corriger la ligne en trop. Reprendre à `START TRANSACTION` et refaire les quatre contrôles. Si la connexion SQL a été fermée, recréer d'abord les deux listes temporaires de l'étape 2.

**Étape 5. Retirer les anciennes colonnes.** Avec le nouveau DAO, ouvrir la fiche de R7. Relire les versions d'Alice au statut S des 3 et 4 mars. Dans le jeu d'essai de la section 2, vérifier aussi les versions enregistrées à la même seconde avec un autre auteur ou un autre statut. On peut alors enlever les quatre colonnes de chacune des deux tables. MySQL valide chaque `ALTER TABLE`. Pour retrouver ensuite la valeur exacte d'une ancienne case vide (`NULL` ou `'0'`), il faudra utiliser la copie de départ.

```sql
ALTER TABLE risk
    DROP COLUMN impact_cost, DROP COLUMN impact_time,
    DROP COLUMN impact_quality, DROP COLUMN impact_scope;
ALTER TABLE risk_history
    DROP COLUMN impact_cost, DROP COLUMN impact_time,
    DROP COLUMN impact_quality, DROP COLUMN impact_scope;
```

Reporter ce changement dans les scripts de création de la base. Créer les tables d'impacts après `risk` et `risk_history`. Dans la partie du script qui efface les tables, supprimer les tables d'impacts en premier.

## 2. Impact sur le code

L'IA générative GPT a été utilisée pour rédiger ce scénario et préparer les contrôles de migration. « GPT-6.2-Astra High » est le nom de modèle communiqué par l'auteur du projet.

La recherche avec `Ctrl+Shift+F` permet de suivre une case depuis la base jusqu'à l'écran de Plandora 1.14.0.

1. Chercher le mot entier `impact_cost`, puis `impact_time`, `impact_quality` et `impact_scope`. On retrouve les requêtes qui lisent et écrivent les cases.
2. Dans `RiskDAO.java`, chercher `populateHistory`. Cette méthode copie les choix vers `RiskHistoryTO`, puis appelle `RiskHistoryDAO.insert` pour enregistrer la version.
3. Chercher `getCostImpact` et `property="costImpact"` pour suivre la case « coût » jusqu'au formulaire et à l'écran d'historique.
4. Dans `original_mysql.sql`, chercher `pk_risk_history` pour retrouver les quatre colonnes qui identifient une version.

### 2.1. Modifications obligatoires : chaînes SQL de la couche DAO

| Fichier | Lignes | Contenu |
|---|---|---|
| `RiskDAO.java` | 72, 108, 153, 422–432 | Lire les cases quand on cherche un risque par numéro, les risques d'un projet ou ceux compris entre deux numéros. |
| `RiskDAO.java` | 192–219, 245–272 | Retirer les anciennes colonnes des `UPDATE` et `INSERT`. Enregistrer la fiche, ses cases et sa nouvelle version avec la même connexion. |
| `RiskDAO.java` | 375–401 | `populateHistory` réunit les choix, le statut, l'auteur et l'heure. Utiliser ces valeurs pour écrire la version et les cases qui lui appartiennent. |
| `RiskHistoryDAO.java` | 24–51, 82–96, 147–157 | Enregistrer les cases de chaque version et les relire dans l'ordre des dates. |
| `RiskDAO.java` | 347, 351 | Lors d'une suppression, le DAO efface d'abord l'historique puis le risque. `ON DELETE CASCADE` efface les impacts de chaque ligne supprimée. |
| `DataAccess.java` | 208–222 | `performExecute` annule les écritures si une étape échoue. Utiliser sa connexion pour que les nouvelles tables participent aussi à cette annulation. |

**Afficher les cases.** Le 3 mars, Alice a coché deux cases. Sa version doit occuper une seule ligne à l'écran. Avec `EXISTS`, la requête peut demander pour chaque case « existe-t-il une ligne avec ce code ? ». Voici la lecture de la case « coût » sur la fiche et dans l'historique.

```sql
SELECT r.id,
       EXISTS (SELECT 1 FROM risk_impact i
               WHERE i.risk_id = r.id AND i.impact_code = 'COST') AS impact_cost
FROM risk r;

SELECT h.risk_id, h.risk_status_id, h.creation_date, h.user_id,
       EXISTS (SELECT 1 FROM risk_history_impact i
               WHERE i.risk_id = h.risk_id AND i.risk_status_id = h.risk_status_id
                 AND i.creation_date = h.creation_date AND i.user_id = h.user_id
                 AND i.impact_code = 'COST') AS impact_cost
FROM risk_history h;
```

Faire la même recherche pour `TIME`, `QUALITY` et `SCOPE`. Garder les filtres sur le projet et les droits de lecture. Grâce au nom `AS impact_cost`, `RiskAction.java` peut encore transmettre « coché » ou « décoché » au formulaire (lignes 318–321 et 358–361). On retrouve les cases dans `manageRisk.jsp` (222–225) et dans `riskHistory.jsp` (68–71).

**Enregistrer une modification.** Quand Alice décoche « délai », mettre à jour `risk` et remplacer les impacts actuels de R7 par sa nouvelle sélection. Écrire ensuite la version du 4 mars et ses propres impacts. Pour toutes ces lignes, reprendre la date et l'heure déjà enregistrées dans le même `RiskHistoryTO`. Si une écriture échoue, annuler toute l'opération. Dans l'`UPDATE` de `RiskDAO`, `risk_type` et `id` passent aux places 11 et 12 après le retrait des quatre anciens paramètres.

**Relire un seul risque dans la base.** La requête ci-dessous permet de retrouver chaque case avec son auteur. Elle donne une ligne par case cochée. Le `LEFT JOIN` permet aussi de voir une version sans case cochée, avec `NULL` dans la dernière colonne.

```sql
SELECT h.creation_date, h.risk_status_id, h.user_id, i.impact_code
FROM risk_history h
LEFT JOIN risk_history_impact i
    ON i.risk_id = h.risk_id
   AND i.risk_status_id = h.risk_status_id
   AND i.creation_date = h.creation_date
   AND i.user_id = h.user_id
WHERE h.risk_id = 'R7'
ORDER BY h.creation_date, h.risk_status_id, h.user_id, i.impact_code;
```

Dans le jeu d'essai, Bob a aussi coché « qualité » le 3 mars à 10 h et Alice a coché « périmètre » au statut T à la même seconde. Pour ces identifiants fictifs, la requête donne les cinq lignes suivantes.

| Date et heure | Statut | Auteur | Case cochée |
|---|---|---|---|
| 3 mars, 10:00:00 | S | Alice | `COST` |
| 3 mars, 10:00:00 | S | Alice | `TIME` |
| 3 mars, 10:00:00 | S | Bob | `QUALITY` |
| 3 mars, 10:00:00 | T | Alice | `SCOPE` |
| 4 mars, 10:00:00 | S | Alice | `COST` |

Si Bob voit le délai d'Alice, vérifier la condition sur `user_id`. Si Alice voit « périmètre » dans sa version au statut S, vérifier celle sur `risk_status_id`. Dans les deux cas, le numéro du risque et l'heure sont identiques.

**Cas à vérifier.**

| Manipulation | Résultat attendu |
|---|---|
| Ouvrir un risque coché aujourd'hui et une ancienne version dont les quatre cases valaient `'0'` ou `NULL` | La fiche affiche ses choix actuels. L'ancienne version reste visible avec zéro case cochée. |
| Ouvrir R7, puis sa version du 3 mars au nom d'Alice et au statut S | Une seule fiche dans la liste. « Coût » aujourd'hui, « coût » et « délai » dans cette version. |
| Relire les versions d'Alice et de Bob enregistrées à la même seconde | Chaque auteur retrouve les cases de sa version. |
| Cocher les quatre cases, puis toutes les décocher | Quatre impacts dans la première version, zéro dans la suivante. |
| Faire échouer l'écriture d'un impact historique | L'enregistrement entier est annulé. On retrouve la fiche et l'historique tels qu'ils étaient avant la tentative. |
| Supprimer un risque et rechercher son numéro dans les deux nouvelles tables | Tous ses impacts sont supprimés. Les autres risques gardent les leurs. |

**Résultat de l'essai.** Sur une base SQLite en mémoire, 4 risques et 7 versions ont donné 6 impacts actuels et 9 impacts historiques. Les quatre contrôles de l'étape 4 ont donné zéro ligne. En déplaçant exprès le `TIME` d'Alice vers Bob à la même seconde, le total est resté à 9. Le troisième contrôle a signalé la ligne manquante d'Alice et le quatrième la ligne en trop de Bob.

L'essai a aussi vérifié la reprise de la copie, l'annulation après une erreur et la suppression des impacts avec leur risque. Pour SQLite, la déclaration `ENUM`, le moteur, le début de transaction et la suppression de plusieurs colonnes ont été adaptés. Les commandes de création et de modification des tables restent à vérifier sur MySQL.

### 2.2. Modification optionnelle

`RiskTO` et `RiskHistoryTO` peuvent garder leurs quatre méthodes qui indiquent si une case est cochée. On pourrait aussi les remplacer par une liste de codes d'impact. Il faudrait alors adapter `RiskForm`, `RiskAction` et le code qui affiche les cases dans les tableaux.

## 3. Synthèse

| Élément | Modification nécessaire |
|---|---|
| `risk` et `risk_history` | Oui, retirer quatre colonnes dans chaque table après la copie. |
| `risk_impact` et `risk_history_impact` | Oui, créer une ligne par case cochée sur une fiche ou une version. |
| Copie des anciennes valeurs | Oui, vérifier les fiches et chaque version de leur historique. |
| Requêtes des deux DAO | Oui, lire, enregistrer et supprimer les impacts avec la bonne fiche ou version. |
| Remplacement des quatre méthodes Java | Optionnel. |

**Conclusion :** Alice peut décocher « délai » aujourd'hui et retrouver ce choix dans la version qu'elle avait enregistrée hier. C'est ce que la copie et les requêtes de lecture doivent préserver.
