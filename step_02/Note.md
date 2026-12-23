## Step 2: ANALYSIS OF THE SOURCE CODE and EXTRACTION OF THE LOGICAL SUBSCHEMA

### 2.1 Analysis of the source code

We have used two techniques to analyse the source code, which were:

- SQL Inspect
- VSCode Search

#### SQLInpect

SQL inspect was very useful to find a large part of the SQL queries in the project. However, because SQL inspect inferes there's a query wherever a **query executor(exec)** is called (this is defined in the SQL inspect **extractor** setting which used JDBC, JPA, SPRING or/and Android hotspot finder), it missed cases where the query string is not at the same place as the query executor, or when the query executor is not covered by one of these hotspot finders.
This is for example the case for the classes in `com.pandora.bus.gadget`. They run their queries through a project-specific wrapper instead of a standard API:

```java
DbQueryDelegate qdel = new DbQueryDelegate(); // com.pandora.delegate.DbQueryDelegate
qdel.performQuery(sql);
```

`DbQueryDelegate` is the project's own class. It forwards the call to `DbQueryBUS`, so the query string is passed through custom methods before it reaches JDBC. No standard hotspot matches `qdel.performQuery(...)`, so SQL Inspect does not recognize these calls as query executors.

By contrast, SQL Inspect does track code that calls the JDBC API directly, for example:

```java
pstmt = c.prepareStatement("select current_timestamp as actualDate");
pstmt.executeQuery();
```

Here the call is a standard JDBC hotspot (`prepareStatement` / `executeQuery`) and the SQL string is passed to it directly.

The analysis results of SQLInspect are available in `resources/pandora-queries.xml`, `resources/pandora-taa.xml`.

Infered using SQL Inspect, the table name appears in at least one `pandora-queries.xml` query value.

- **area**: used (6 query references)
- **category**: used (127 query references)
- **company**: used (6 query references)
- **customer**: used (33 query references)
- **customer_function**: used (5 query references)
- **department**: used (1 query references)
- **dom_function**: used (3 query references)
- **invoice**: used (6 query references)
- **invoice_history**: used (3 query references)
- **invoice_item**: used (4 query references)
- **invoice_status**: used (5 query references)
- **planning**: used (194 query references)
- **project**: used (167 query references)
- **project_report**: used (36 query references)
- **project_status**: used (16 query references)
- **report**: used (39 query references)
- **requeriment**: used (105 query references)
- **requeriment_history**: used (8 query references)
- **requeriment_status**: used (95 query references)
- **resource**: used (30 query references)
- **resource_capacity**: used (12 query references)
- **resource_task**: used (38 query references)
- **risk**: used (14 query references)
- **risk_history**: used (6 query references)
- **risk_status**: used (9 query references)
- **task**: used (87 query references)
- **task_history**: used (23 query references)
- **task_status**: used (34 query references)
- **tool_user**: used (165 query references)

#### VSCode Search

To take our analysis a step further, we used a second technique, the VSCode Search, to find those queries SQLInpect could not find. To do so, we created a common SQL search pattern using a regular expression and searched for it in the whole source code. The first thing we noticed was that almost all query executors for this project were DAO files, which have already been found by SQLIndpect, so we exclude them from our VSCode Search. Here is the detailed search we performed:

- **Regex pattern used** (VS Code search, _Use Regular Expression_ on, _Match Case_ off):

```regex
\b(SELECT\s+.+\s+FROM|INSERT\s+(IGNORE\s+)?INTO|REPLACE\s+INTO|UPDATE\s+[`\w.]+\s+SET|DELETE\s+(\w+\s+)?FROM)\s+[`\w.]*
```

- **Files excluded** (DAO classes, `.sql` files, and dependency/build folders):

```
**/*DAO*, **/*Dao*, **/*.sql, **/node_modules, **/target, **/build, **/.git
```

![Vscode search query](resources/vscode-search-query.png)

#### Findings

SQL Inspect only detected queries in most of the files of `com.pandora.dao` and in one file of `com.pandora.bus.alert` (`ReplicateTableNotification`). Searching with the regex outside the DAO files found additional queries in the gadgets, the Jasper reports and a JSP page. Only queries that use tables from the table selection are listed.

##### Confirmed (table name visible in the matched line)

| File                                                             | Line(s)            | Tables from the list                         |
| ---------------------------------------------------------------- | ------------------ | -------------------------------------------- |
| `java/com/pandora/bus/gadget/Gadget.java`                        | 221, 225, 242, 246 | resource, customer, tool_user                |
| `java/com/pandora/bus/gadget/ResourceAllocationChartGadget.java` | 111                | resource, tool_user                          |
| `web/jsp/showAllRequirement.jsp`                                 | 197, 227           | project (also `occurrence`, not in the list) |
| `projectReqPriority.jrxml`                                       | 27                 | requeriment                                  |
| `estimatedActualAnalysis.jrxml`                                  | 16                 | project (subquery)                           |

##### To verify (query mixed with non listed tables)

| File                                                                    | Line(s)  | Likely tables (from aliases)                             |
| ----------------------------------------------------------------------- | -------- | -------------------------------------------------------- |
| `java/com/pandora/bus/gadget/BillableTaskHighchartGadget.java`          | 154      | category, resource_task                                  |
| `java/com/pandora/bus/gadget/DefectTaskHighchartGadget.java`            | 153      | category, resource_task                                  |
| `java/com/pandora/bus/gadget/PredictableTaskHighchartGadget.java`       | 127      | task                                                     |
| `java/com/pandora/bus/gadget/KanbanLimitWIPChartGadget.java`            | 184, 205 | task_history                                             |
| `java/com/pandora/bus/gadget/ResourceAllocationChartGadget.java`        | 138, 140 | resource_task                                            |
| `java/com/pandora/bus/gadget/ResourceCategoryAllocHighchartGadget.java` | 181, 183 | category                                                 |
| `java/com/pandora/bus/gadget/ResourceProjectAllocHighchartGadget.java`  | 133, 134 | project                                                  |
| `java/com/pandora/bus/gadget/WorkflowTimeHighchartGadget.java`          | 165      | unknown (matched line only shows `custom_node_template`) |
| `projectReqAttendTime.jrxml`                                            | 29       | unknown                                                  |

### 2.2 Database Access

SQL Inspect was first used to analyze the project and exported its results into XML files. Copilot was used to organize those XML results into structured CSVs file with more insightful information. Because SQL Inspect did not detect every query, a searche on the source with regex scripts was conducted, the results were reviewed, Copilot was used to organize the additional accesses into structured CSVs file with more insightful information.

| Data                                         | Files                                                                                                  |
| -------------------------------------------- | ------------------------------------------------------------------------------------------------------ |
| SQL Inspect exports                          | [pandora-queries.xml](./resources/pandora-queries.xml), [pandora-taa.xml](./resources/pandora-taa.xml) |
| SQL Inspect database accesses                | [sqlinspect_database_accesses.csv](./sqlinspect_database_accesses.csv)                                 |
| Additional accesses found with regex scripts | [additional_database_accesses.csv](./additional_database_accesses.csv)                                 |

#### 2.3 Statistics

These statistics were derived using copilot from the SQL Inspect XML exports and the additional regex-search results. The table usage was checked against the selected table list.

| Result                                                  | Count |
| ------------------------------------------------------- | ----: |
| Total recorded accesses                                 |   618 |
| SQL Inspect detected queries                            |   603 |
| Additional queries found with regex scripts             |    15 |
| Selected tables used by SQL Inspect (logical subschema) |    29 |

The [statistics.json](./statistics.json) contains more detailed statistics.

### 2.4 Find the columns used

To find the (un)used columns in the project, the first step was to generate the `pandora-queries.xml`file with SQLInspect to retreive the majority of query executions in plandora (not all, as stated before).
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
