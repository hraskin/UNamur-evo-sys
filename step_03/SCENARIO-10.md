# Scénario 10  : réunir les demandes et les tâches dans `work_item`

## 1. Changement dans le schéma

Plandora enregistre les demandes dans `requeriment` et les tâches dans `task`. On les réunit dans `work_item`. Chaque ligne a un numéro et un type, `REQUIREMENT` pour une demande ou `TASK` pour une tâche. La description et les dates de création et de fin viennent de `planning`. La date souhaitée et la date limite d'une demande viennent de `requeriment`.

Ce scénario reprend le lien entre tâches du scénario 05 et le numéro d'affectation du scénario 09. Avant la première copie, mettre en pause les modifications des demandes, des tâches, des statuts et des affectations, y compris la saisie des heures. Garder cette pause jusqu'au passage au nouveau code.

Ce premier bloc crée un numéro pour chaque demande et chaque tâche. Il conserve le type, l'ancien numéro de `planning` et le projet. Grâce au type, on peut retrouver la bonne ligne même si les deux anciennes tables utilisent le même numéro.

```sql
CREATE TABLE work_item (
    work_item_id BIGINT NOT NULL AUTO_INCREMENT,
    item_kind ENUM('REQUIREMENT', 'TASK') NOT NULL,
    planning_id VARCHAR(10) NOT NULL,
    project_id VARCHAR(10) NOT NULL,
    PRIMARY KEY (work_item_id),
    UNIQUE (item_kind, planning_id),
    FOREIGN KEY (planning_id) REFERENCES planning (id),
    FOREIGN KEY (project_id) REFERENCES project (id)
) ENGINE=InnoDB;

INSERT INTO work_item (item_kind, planning_id, project_id)
SELECT 'REQUIREMENT', id, project_id FROM requeriment
UNION ALL
SELECT 'TASK', id, project_id FROM task;
```

Avant de copier le reste, cette requête doit donner zéro ligne. Elle retrouve toute demande ou tâche qui n'a pas reçu de numéro dans le bon projet.

```sql
SELECT ancien.item_kind, ancien.id, ancien.project_id
FROM (
    SELECT 'REQUIREMENT' AS item_kind, id, project_id FROM requeriment
    UNION ALL
    SELECT 'TASK', id, project_id FROM task
) ancien
LEFT JOIN work_item w ON w.item_kind = ancien.item_kind
    AND w.planning_id = ancien.id AND w.project_id = ancien.project_id
WHERE w.work_item_id IS NULL;
```

Les étapes suivantes décrivent la suite de la migration à écrire avant de remplacer les anciennes tables.

1. **Copier les champs.** Garder la catégorie et les champs obligatoires de chaque type. Pour une demande, reprendre le demandeur, la priorité, les dates, l'acceptation et le nombre de réouvertures. Pour une tâche, reprendre le nom, le créateur et le champ qui indique si la tâche était imprévue.
2. **Relier les tâches.** Une sous-tâche peut avoir à la fois une tâche parente (`parent_work_item_id`) et une demande d'origine (`source_requirement_id`). Retrouver la parente avec le type `TASK`, et la demande avec le type `REQUIREMENT`. Garder le projet de chacune. Plandora autorise une tâche issue d'un modèle à servir une demande d'un autre projet (`TaskBUS.java`, lignes 253–259).
3. **Copier les statuts.** Dans `work_status`, donner un nouveau numéro à chaque couple formé du type et de l'ancien numéro de statut. Garder le nom, la description, l'ordre des étapes et les champs propres aux demandes (`accept_project_id` et `parent_id`). Relier chaque demande à son statut actuel. Pour les tâches, relier chaque ligne de `task_assignment` à la tâche et à son propre statut. Garder son `assignment_id` et la règle d'une affectation par tâche, personne et projet.
4. **Copier l'historique.** Copier `requeriment_history` et `task_history` dans `work_item_history` avec le statut, l'auteur, la date, l'itération et le commentaire. Pour les tâches, copier aussi l'affectation, les dates de travail et les temps prévus et réalisés. Pour chaque ancien événement, retrouver une seule ligne avec ces mêmes valeurs. Si Alice et Bob passent au même statut à la même seconde sur la même tâche, il doit y avoir deux événements, un par affectation.
5. **Retirer les anciennes tables.** Comparer les données et vérifier les rapports. Vérifier aussi les modèles de tâches. `custom_node_template.related_task_id` contient l'ancien numéro de la tâche créée (`TaskNodeTemplateDAO.java`, ligne 229). Le modèle doit pouvoir la retrouver par son `planning_id` et le type `TASK`. Une fois les liens rétablis, retirer les anciens historiques, puis les tables de tâches, de demandes et de statuts. Les autres fonctions de Plandora utilisent toujours `planning`.

On peut voir pourquoi le type compte en cherchant le statut `1` dans la base d'origine.

```sql
SELECT 'TASK' AS item_kind, id, name FROM task_status WHERE id = '1'
UNION ALL
SELECT 'REQUIREMENT', id, name FROM requeriment_status WHERE id = '1';
```

Pour une tâche, `1` signifie `Open`. Pour une demande, il signifie `Waiting Approve`, en attente d'approbation.

## 2. Impact sur le code

Avec `Ctrl+Shift+F`, chercher `requeriment`, l'orthographe utilisée dans le SQL, puis `RequirementDAO`, le nom de la classe Java. Chercher aussi les noms des deux historiques et `state_machine_order` pour retrouver les étapes. Les titres `My Tasks Report` et `Requirement Overview` mènent aux requêtes enregistrées dans la table `report`.

### 2.1. Modifications obligatoires : chaînes SQL de la couche DAO

| Fichier | Lignes | Contenu |
|---|---|---|
| `RequirementDAO.java` et `TaskDAO.java` | 40, 805 (demandes) et 40, 602 (tâches) | Lire et créer chaque ligne avec le bon type et son lien vers `planning`. |
| `RequirementStatusDAO.java` et `TaskStatusDAO.java` | 27, 66, 92 (demandes) et 64, 99, 133 (tâches) | Préciser le type quand on cherche un statut par numéro ou par ordre. |
| `RequirementHistoryDAO.java` et `TaskHistoryDAO.java` | 30 (demande) et 378 (tâche) | Écrire les événements dans le même historique. Pour une tâche, préciser l'affectation. |
| `ResourceTaskDAO.java` | 720, 858, 1142 | Enregistrer le statut de chaque affectation et retrouver ses changements dans l'historique. |
| `ReqOverview.jrxml` et `MyTaskReport.jrxml` | 15, 17, 75, 83 (demandes) et 17 (tâches) | Adapter les requêtes des deux rapports et recréer leurs fichiers Jasper. Le rapport des demandes appelle aussi les deux sous-rapports ci-dessous. |
| `ReqOverviewHistory.jrxml` et `ReqOverviewTask.jrxml` | 15–20 (historique) et 16–20 (tâches) | Les deux reçoivent le numéro de demande `REQ_ID`. Adapter leurs requêtes et recompiler les deux fichiers `.jasper` pour afficher l'historique et les tâches de la bonne demande. |
| `original_mysql.sql` | 1218, 1225, 1326, 1327 | Adapter les statuts et les rapports fournis à l'installation. Mettre aussi à jour `report.sql_text` dans la base existante, y compris pour les rapports personnalisés qui utilisent les anciennes tables. |

**Vérification.** Avant la copie, prendre une demande avec une tâche, une sous-tâche et deux personnes affectées. Clôturer le travail d'Alice et laisser celui de Bob ouvert. Après la copie, vérifier les deux statuts, les heures et les auteurs. Avec le même compte et les mêmes dates, comparer les lignes et les totaux de `My Tasks Report`, puis ouvrir `Requirement Overview` et vérifier aussi ses deux listes, l'historique et les tâches.

### 2.2. Modification optionnelle

Les écrans peuvent continuer à utiliser `RequirementTO` pour une demande et `TaskTO` pour une tâche. On peut décider plus tard de réunir les deux écrans.

## 3. Synthèse

| Élément | Modification nécessaire |
|---|---|
| Table commune et liens entre tâches et demandes | Oui |
| Statuts, affectations et historiques | Oui |
| Requêtes Java et rapports | Oui |
| Écran unique pour les demandes et les tâches | Optionnel |

**Conclusion :** après la fusion, on doit pouvoir partir d'une demande, retrouver ses tâches et voir où en est chaque personne.
