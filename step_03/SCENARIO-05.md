# Scénario 05  : retrouver les tâches parentes à partir de leurs sous-tâches

## 1. Changement dans le schéma

Dans la table `task`, la colonne `task_id` contient le numéro de la tâche parente. On la renomme en `parent_task_id` et on supprime `is_parent_task`. Une tâche devient parente dès qu'on lui rattache sa première sous-tâche.

Mettre les modifications des tâches en pause. Avant de retirer la case « est parente », repérer les deux groupes qui changeront de rôle. La première requête trouve les tâches marquées comme parentes qui deviendront ordinaires. La seconde trouve celles qui ont déjà une sous-tâche et qui deviendront parentes, même si leur case est vide.

```sql
SELECT t.id FROM task t
WHERE t.is_parent_task = 1
  AND NOT EXISTS (SELECT 1 FROM task child WHERE child.task_id = t.id);

SELECT t.id FROM task t
WHERE COALESCE(t.is_parent_task, 0) <> 1
  AND EXISTS (SELECT 1 FROM task child WHERE child.task_id = t.id);
```

Vérifier les liens des tâches trouvées, puis appliquer le changement.

```sql
ALTER TABLE task DROP FOREIGN KEY task_task;
ALTER TABLE task
    CHANGE task_id parent_task_id VARCHAR(10) NULL,
    DROP COLUMN is_parent_task,
    ADD CONSTRAINT task_task FOREIGN KEY (parent_task_id) REFERENCES task (id);
```

## 2. Impact sur le code

Avec `Ctrl+Shift+F`, chercher `is_parent_task`, puis `getParentTaskId` et `t.task_id` (mot entier). Lire le `FROM` pour savoir à quelle table appartient la colonne. Dans `TaskDAO`, `t.task_id` désigne le parent. Dans la même requête, `rt.task_id` désigne la tâche confiée à une personne. Dans le schéma, chercher `task_task` pour retrouver la clé étrangère du parent. Les modèles de tâches ont aussi leur propre champ `custom_node_template.is_parent_task`.

### 2.1. Modifications obligatoires : chaînes SQL de la couche DAO

| Fichier | Lignes | Contenu |
|---|---|---|
| `TaskDAO.java` | 286, 364, 370, 406, 411, 451, 541, 545 | Lire `parent_task_id`. Pour savoir si une tâche est parente, chercher au moins une sous-tâche avec `EXISTS`. |
| `TaskDAO.java` | 603, 614, 679, 689, 758, 993, 1004 | Enregistrer et relire le numéro du parent, y compris dans `updateByResource`. Le `SELECT` peut appeler son résultat calculé `is_parent_task`. |
| `RequirementDAO.java` et `ResourceTaskDAO.java` | 170 (demandes) et 450, 478 (affectations) | Retrouver les tâches sans sous-tâche avec `NOT EXISTS`. |
| `ResourceTaskDAO.java` | 437, 536, 563 | Renommer aussi `t.task_id` dans les lectures et le `GROUP BY`. Les écrans lisent le numéro sous le nom `PARENT_TASK_ID`. |
| `TaskAction.java` et `manageTask.jsp` | 488, 575, 667, 672 (action) et 171, 226, 299 (JSP) | Retirer la case « est parente » et son champ caché. Garder la liste qui sert à choisir le parent. |
| `TaskForm.java` | 366–371 | Le formulaire utilise la case pour autoriser une tâche parente sans personne affectée. Lors d'une modification, vérifier si la tâche a des sous-tâches. |
| `TaskBUS.java` | 241–248 | Quand on change la demande d'une tâche parente, la transmettre à ses sous-tâches. Retrouver ces sous-tâches à partir du numéro du parent. |

Dans la liste des parents possibles, enlever le filtre `t.is_parent_task=1` de `TaskDAO.java` (ligne 411). Sinon, une tâche qui attend sa première sous-tâche reste impossible à choisir. Garder les filtres sur le projet, la demande et les tâches ouvertes. À l'enregistrement, refuser une tâche qui se désigne elle-même ou qui choisit l'une de ses descendantes.

**Vérification.** Créer deux tâches A et B. Rattacher B à A, puis la détacher. A doit apparaître comme parente seulement pendant que B lui est rattachée. Refaire le rattachement avec une tâche A créée depuis un modèle.

### 2.2. Modification optionnelle

Java peut afficher le résultat sous le nom `isParentTask`. Choisir `hasChildren` demanderait aussi de renommer cette propriété dans les écrans qui l'affichent.

## 3. Synthèse

| Élément | Modification nécessaire |
|---|---|
| Table `task` et lien vers la tâche parente | Oui |
| Requêtes qui cherchent les parents et les tâches sans sous-tâche | Oui |
| Choix du parent dans le formulaire | Oui |
| Renommage de la propriété Java | Optionnel |

**Conclusion :** Plandora peut retrouver les tâches parentes à partir des liens entre les tâches, même lorsqu'on ajoute ou qu'on retire une sous-tâche.
