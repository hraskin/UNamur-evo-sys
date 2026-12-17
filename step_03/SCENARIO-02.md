# Scénario 02  : renommer `resource_capacity.cap_day` en `day_of_month`

## 1. Changement dans le schéma

La colonne `cap_day` contient le jour du mois. Elle devient `day_of_month`. Elle fait partie de la clé primaire qui identifie une ressource, un projet et une date.

```sql
ALTER TABLE resource_capacity CHANGE cap_day day_of_month int(2) NOT NULL;
```

Sur une base existante, MySQL met aussi la clé à jour. Dans les scripts de création, il faut remplacer `cap_day` à deux endroits, dans la liste des colonnes et dans la clé `pk_resource_capacity`.

## 2. Impact sur le code

Avec `Ctrl+Shift+F`, chercher le mot entier `cap_day`. Dans le code Java, les dix résultats se trouvent dans `ResourceCapacityDAO.java`.

### 2.1. Modifications obligatoires : chaînes SQL de la couche DAO

| Fichier | Lignes | Contenu |
|---|---|---|
| `ResourceCapacityDAO.java` | 103, 105 | Lire la capacité d'une ressource pour un jour donné. |
| `ResourceCapacityDAO.java` | 152, 155 | Lire et trier les capacités par date. Dans cette requête, `rc.cap_day` devient `rc.day_of_month`. |
| `ResourceCapacityDAO.java` | 211, 213 | Trouver la capacité la plus récente. |
| `ResourceCapacityDAO.java` | 236 | Enregistrer le jour dans l'`INSERT`. |
| `ResourceCapacityDAO.java` | 265, 294 | Retrouver la bonne date dans l'`UPDATE` et le `DELETE`. |
| `ResourceCapacityDAO.java` | 338 | Lire le jour avec `getInteger(rs, "day_of_month")`. |

### 2.2. Modification optionnelle

Le DAO peut lire `day_of_month` et passer sa valeur à `setDay`. Renommer aussi `day` en `dayOfMonth` dans `ResourceCapacityTO.java` est un choix. Dans ce cas, chercher `getDay` et `setDay` pour adapter leurs appels dans le DAO et dans `ResCapacityEditAction.java`.

## 3. Synthèse

| Élément | Modification nécessaire |
|---|---|
| Table `resource_capacity` et clé primaire | Oui |
| Scripts `original_mysql.sql`, `reduced_mysql.sql` et `physic_script.sql` | Oui |
| Requêtes et lecture du jour dans le DAO | Oui |
| Renommage de `day` en Java | Optionnel |

**Conclusion :** une seule classe Java utilise le nom SQL du jour. C'est dans cette classe qu'il faut adapter la lecture, le tri et l'enregistrement des capacités.
