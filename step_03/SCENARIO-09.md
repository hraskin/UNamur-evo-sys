# Scénario 09  : donner un numéro à chaque affectation de tâche

## 1. Changement dans le schéma

Une affectation indique qui travaille sur une tâche dans un projet. Aujourd'hui, Plandora la retrouve avec trois colonnes de `resource_task`, `task_id`, `resource_id` et `project_id`. On renomme la table en `task_assignment` et on donne à chaque affectation un numéro, `assignment_id`.

Utiliser le schéma complet de Plandora, qui contient aussi les deux tables de créneaux de travail. Avant le renommage, relever les trois clés étrangères avec la requête de la section 2. Mettre en pause les changements d'affectation, de statut et d'heures pendant la migration. Relever le nombre de lignes dans l'historique et dans chaque table de créneaux, puis copier les numéros.

```sql
ALTER TABLE resource_task
    ADD COLUMN assignment_id BIGINT NOT NULL AUTO_INCREMENT,
    ADD UNIQUE KEY uq_assignment_id (assignment_id);
RENAME TABLE resource_task TO task_assignment;

ALTER TABLE task_history ADD COLUMN assignment_id BIGINT NULL;
ALTER TABLE resource_task_alloc ADD COLUMN assignment_id BIGINT NULL;
ALTER TABLE resource_task_alloc_plann ADD COLUMN assignment_id BIGINT NULL;

UPDATE task_history h JOIN task_assignment a USING (task_id, resource_id, project_id)
SET h.assignment_id = a.assignment_id, h.creation_date = h.creation_date;
UPDATE resource_task_alloc r JOIN task_assignment a USING (task_id, resource_id, project_id)
SET r.assignment_id = a.assignment_id;
UPDATE resource_task_alloc_plann p JOIN task_assignment a USING (task_id, resource_id, project_id)
SET p.assignment_id = a.assignment_id;
```

Comparer les nombres de lignes avec ceux du départ. Attribuer un créneau d'Alice au numéro de Bob conserve le nombre total de lignes. La requête suivante retrouve les numéros manquants ou reliés à la mauvaise tâche, personne ou projet. Elle doit donner zéro ligne.

```sql
SELECT l.*
FROM (
    SELECT 'historique' AS origine, task_id, resource_id, project_id, assignment_id FROM task_history
    UNION ALL
    SELECT 'allocation', task_id, resource_id, project_id, assignment_id FROM resource_task_alloc
    UNION ALL
    SELECT 'planification', task_id, resource_id, project_id, assignment_id FROM resource_task_alloc_plann
) l
LEFT JOIN task_assignment a USING (task_id, resource_id, project_id, assignment_id)
WHERE a.assignment_id IS NULL;
```

Une fois les contrôles réussis, remplacer les clés dans les trois tables. Garder le statut et la date dans la clé de l'historique, et le numéro de créneau (`sequence`) dans celle des heures.

```sql
ALTER TABLE task_history
    DROP FOREIGN KEY task_hist_res_task,
    MODIFY assignment_id BIGINT NOT NULL,
    DROP PRIMARY KEY, ADD PRIMARY KEY (assignment_id, task_status_id, creation_date),
    ADD FOREIGN KEY (assignment_id) REFERENCES task_assignment (assignment_id),
    DROP COLUMN task_id, DROP COLUMN resource_id, DROP COLUMN project_id;

ALTER TABLE resource_task_alloc
    DROP FOREIGN KEY alloc_res_task,
    MODIFY assignment_id BIGINT NOT NULL,
    DROP PRIMARY KEY, ADD PRIMARY KEY (assignment_id, sequence),
    ADD FOREIGN KEY (assignment_id) REFERENCES task_assignment (assignment_id),
    DROP COLUMN task_id, DROP COLUMN resource_id, DROP COLUMN project_id;

ALTER TABLE resource_task_alloc_plann
    DROP FOREIGN KEY alloc_plan_res_task,
    MODIFY assignment_id BIGINT NOT NULL,
    DROP PRIMARY KEY, ADD PRIMARY KEY (assignment_id, sequence),
    ADD FOREIGN KEY (assignment_id) REFERENCES task_assignment (assignment_id),
    DROP COLUMN task_id, DROP COLUMN resource_id, DROP COLUMN project_id;

ALTER TABLE task_assignment
    DROP PRIMARY KEY, ADD PRIMARY KEY (assignment_id),
    ADD UNIQUE KEY uq_task_resource_project (task_id, resource_id, project_id);
ALTER TABLE task_assignment DROP INDEX uq_assignment_id;
```

La règle `UNIQUE` empêche d'affecter deux fois la même personne à la même tâche dans le même projet.

## 2. Impact sur le code

Avant de renommer `resource_task`, on peut demander à la base MySQL complète de Plandora quelles clés étrangères pointent vers cette table. Cette requête donne la table et la colonne de chaque lien.

```sql
SELECT TABLE_NAME, CONSTRAINT_NAME, COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = DATABASE()
  AND REFERENCED_TABLE_SCHEMA = DATABASE()
  AND REFERENCED_TABLE_NAME = 'resource_task'
ORDER BY TABLE_NAME, CONSTRAINT_NAME, ORDINAL_POSITION;
```

Le script `original_mysql.sql` donne les clés de `task_history` (ligne 1064), `resource_task_alloc` (1070) et `resource_task_alloc_plann` (1072). Chacune reprend `task_id`, `resource_id` et `project_id`. Pour suivre le changement de personne côté Java, ouvrir `ResourceTaskDAO.changeAssignment`. Les rapports `.jrxml` et les requêtes de `report.sql_text` peuvent aussi utiliser ces colonnes.

### 2.1. Modifications obligatoires : chaînes SQL de la couche DAO

| Fichier | Lignes | Contenu |
|---|---|---|
| `ResourceTaskDAO.java` | 115, 537, 720, 810, 858, 1286 | Retrouver l'affectation par son numéro. Après l'`INSERT`, récupérer ce numéro pour enregistrer les heures et l'historique. |
| `TaskDAO.java` | 796, 800, 804, 821 | Quand on efface une tâche, retrouver ses affectations pour supprimer leur historique et leurs créneaux avant de supprimer les affectations. |
| `TaskHistoryDAO.java` | 313, 336, 355, 378 | Lire et enregistrer l'historique par `assignment_id`. Pour chercher par personne ou par projet, passer par `task_assignment`. |
| `ResourceTaskAllocDAO.java` | 57, 90, 126, 180, 219 | Relier chaque créneau à son affectation. `sequence` donne sa place dans la liste. |
| `ResourceTaskAllocPlannedDAO.java` | 27, 53, 83, 114 | Utiliser le numéro pour copier, lire et supprimer les créneaux prévus. |
| `MyTaskReport.jrxml` et `original_mysql.sql` | 17 (rapport) et 1327 (script) | Relier les heures aux tâches avec le nouveau numéro. Vérifier aussi les requêtes des graphiques et des outils d'échange. |

`changeAssignment` efface et recrée aujourd'hui des lignes d'historique et d'heures (`ResourceTaskDAO.java`, lignes 1268–1312). Avec le nouveau numéro, modifier la personne sur l'affectation et ajouter l'événement à l'historique dans la même transaction. Les anciens événements et les deux listes de créneaux sont déjà reliés au bon numéro.

**Vérification.** Alice et Bob ont des heures sur la même tâche. Confier le travail d'Alice à Camille. L'affectation d'Alice doit garder son numéro, ses heures prévues et réalisées, ainsi que les auteurs des anciens événements. Les heures de Bob doivent toujours lui appartenir. Essayer ensuite de confier la même affectation à Bob. La règle `UNIQUE` doit refuser le doublon et le DAO doit annuler la transaction. Aucun événement ne doit être ajouté.

### 2.2. Modification optionnelle

Les formulaires peuvent encore envoyer la tâche, la personne et le projet pour retrouver l'affectation. Ils peuvent aussi envoyer directement `assignment_id`.

## 3. Synthèse

| Élément | Modification nécessaire |
|---|---|
| Table des affectations, clé primaire et règle contre les doublons | Oui |
| Historique et deux tables de créneaux | Oui |
| Requêtes, rapports et changement de personne | Oui |
| Utilisation du nouveau numéro dans les formulaires | Optionnel |

**Conclusion :** une affectation garde son numéro quand elle change de personne. Ce numéro permet de retrouver les heures qui lui appartiennent.
