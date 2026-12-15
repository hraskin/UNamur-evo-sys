## Procedure

To find the unused columns in the project, the first step was to generate the `pandora-queries.xml`file with SQLInspect to retreive the majority of query executions in plandora (see `Note.md` for the discussion on the queries that can be found with SQLInspect).
Then, Claude Sonnet 5.5 has been requested to analyze this `pandora-queries.xml` file and to generate, for each table in our restrected selection, its columns that are actually used. It has outputed the `columns_used.csv` file. After the analysis of this file, it has appeared that no use has been found for 8 columns, which were analysed individually with a VSC search, searching for the column name and excluding `mysql.sql`, `HSQL.sql` and `mer_plandora.xml`:

- resource_task:
  - is_acceptance_task: no occurence of "is_acceptance_task" found, so resource_task.is_acceptance_task is not used
- requirement:
  - is_acceptance: no occurence of "is_acceptance" found, so requirement.is_acceptance is not used
- project:
  - company_id: "company_id" is only used in DAO files, and only on the `tool_user` table, so project.company_id is not used
- requirements_status:
  - accept_project_id: no occurence of "accept_project_id" found, so requirements_status.accept_project_id is not used
  - parent_id: "parent_id" found in some other files than the DAO files, but for the tables `project` and `db_repository_item`, and more suprisingly in `.jsp` files for tasks listing (property="task.parentTask.id" in `web\jsp\resourceHome.jsp`), while it is not a column
    of the table `task`. Nevertheless, no occurence of requirements_status.parent_id has been found.
- resource:
  - cost_per_hour: used in `EVA.jrxml` in a query lines 26-33, and in some tests in `java\com\tests\bus\ReportBUSTest.java`
  - capacity_per_day: "capacity_per_day" found in comments in `gui\taglib\decorator\ProjectGridNumericBoxDecorator.java`, but maybe not related to Resource (not counted as used)
- customer:
  - function_id: not used, because this information is always retreived from tool_user.function_id

We see that, on the 8 columns not found by Claude based on the SQLInspect results, only one, cost_per_hour, is actually used. For the unused ones, it could be interesting to ask ourselves why those columns are declared but never used. In the case of customer.function_id, the column is maintained because the inheritance relationship between these 2 tables is hidden. In our proposed conceptual schema (`step_01/schema_conceptual/conceptual.pdf`), this relation is documented and the redundant column deleted.
For the 6 others, 2 reasons could explain why they are declared but never used: - the developpers tought when they created the tables that those information would be useful - those columns were used in precedent version of plandora, but not anymore
