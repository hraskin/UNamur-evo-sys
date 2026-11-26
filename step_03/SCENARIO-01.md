# Scénario 01  : renommer `tool_user.phone` en `phone_number`

## 1. Changement dans le schéma

La colonne `phone` de la table `tool_user` doit être renommée en `phone_number`.

```sql
ALTER TABLE tool_user CHANGE phone phone_number varchar(20);
```

## 2. Impact sur le code

Une recherche (`Ctrl+Shift+F`) dans le code source de Plandora a permis d'identifier les occurrences suivantes.

### 2.1. Modifications obligatoires : chaînes SQL de la couche DAO

| Fichier | Lignes | Contenu |
|---|---|---|
| `UserDAO.java` | 63, 94, 127, 195, 396, 452, 513 | Requêtes `SELECT`, `INSERT` et `UPDATE` utilisant `phone` |
| `LeaderDAO.java` | 69, 121, 172 | `u.phone` dans les jointures |
| `CustomerDAO.java` | 112, 180, 210, 240, 273 | `u.phone` dans les jointures |
| `ResourceDAO.java` | 214, 264, 314, 345 | `u.phone` dans les jointures |
| `RootDAO.java` | 30 | `u.PHONE` |
| `UserDAO.java` | 553 | `rs.getString("phone")`, libellé de colonne du `ResultSet` |

Toutes ces occurrences doivent être remplacées par `phone_number` ou `u.phone_number`, selon le contexte.

### 2.2. Modification optionnelle

La couche DAO fait donc office de couche d'abstraction entre le modèle Java et le schéma SQL. Le changement de nom de la colonne n'a aucun impact sur les couches supérieures.

Il serait également possible de renommer la propriété Java `phone` en `phoneNumber` dans l'ensemble du projet, par souci de cohérence.

Cette modification est purement superficielle et concernerait environ 15 fichiers supplémentaires.

## 3. Synthèse

| Élément | Modification nécessaire |
|---|---|
| Table `tool_user` | Oui |
| Script DDL `original_mysql.sql` | Oui |
| Requêtes SQL dans les DAO | Oui |
| Renommage Java `phone` en `phoneNumber` | Optionnel |

**Conclusion :** le renommage de `tool_user.phone` en `phone_number` est un changement uniquement limité à la base de données et à la couche DAO.