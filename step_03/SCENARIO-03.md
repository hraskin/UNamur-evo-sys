# Scénario 03  : supprimer la province de la fiche société

## 1. Changement dans le schéma

On retire la colonne `state_province` de la table `company`. Les provinces déjà saisies seront effacées. La première requête compte les sociétés pour lesquelles ce champ est rempli.

```sql
SELECT COUNT(*) AS societes_avec_province
FROM company
WHERE NULLIF(TRIM(state_province), '') IS NOT NULL;

ALTER TABLE company DROP COLUMN state_province;
```

## 2. Impact sur le code

Dans IntelliJ, ouvrir `CompanyTO.java`, faire un clic droit sur `getStateProvince()` (ligne 76) et choisir **Find Usages**. On retrouve les deux appels de `CompanyDAO` qui enregistrent la province, aux lignes 70 et 92. Refaire la recherche sur `setStateProvince` (ligne 79) mène à la lecture de `"state_province"` dans `CompanyDAO`, ligne 127. Suivre aussi les appels dans `CompanyAction` jusqu'au formulaire. Dans `manageCompany.jsp`, le champ correspondant s'appelle `property="stateProvince"` (ligne 84) et son libellé se trouve juste au-dessus (ligne 82).

### 2.1. Modifications obligatoires : chaînes SQL de la couche DAO

| Fichier | Lignes | Contenu |
|---|---|---|
| `CompanyDAO.java` | 21, 43, 127 | Retirer la province des deux `SELECT` et de la lecture du résultat. |
| `CompanyDAO.java` | 62, 70, 85, 92, 94 | Retirer la colonne, son `?` et l'appel à `setString` dans l'`INSERT` et l'`UPDATE`. Dans l'`UPDATE`, le numéro de la société passe de la 8e à la 7e place. |
| `CompanyAction.java` | 160, 172 | Retirer la copie de la province entre la fiche et l'objet Java. |
| `manageCompany.jsp` | 84 | Enlever le champ de saisie et son libellé. |

**Vérification.** Ouvrir deux sociétés et changer la ville de la seconde. En rouvrant les fiches, vérifier que seule la seconde affiche la nouvelle ville. Ce test permet de voir si l'`UPDATE` utilise le bon numéro de société.

### 2.2. Modification optionnelle

On peut aussi retirer `stateProvince` de `CompanyTO.java` et de `CompanyForm.java`, puis supprimer la traduction du libellé.

## 3. Synthèse

| Élément | Modification nécessaire |
|---|---|
| Table `company` et scripts de création | Oui |
| Lecture et écriture de la société | Oui |
| Fiche société et code qui la remplit | Oui |
| Suppression des méthodes Java devenues inutiles | Optionnel |

**Conclusion :** il faut retirer la province de l'écran et des requêtes qui enregistrent la société.
