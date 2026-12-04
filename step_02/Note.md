Get started with DB main where I can parse the DDL SQL and generate me a schema

### Step 1 From the DDL sql extract all the schemas (PS, LS, CS)

- Table selection:
  - 3 main table was selected by reference count and some intuition. The most refenrences table was: project(16 ref), planning(13 ref), tool_user(7 ref).
  - Expand the tree starting from these 3 main table by following the foreign keys to a given depth (around 2).
  - Check composite keys so joins are complete
  - Then choose table based on their pertinence and our goal

- Sql cleaning: the main sql file was cleaned based on thhe selected table and every drop table and insert table queries was removed

- Physical schema extraction
  Dbdiagram.io was used to get a physical schema by importing the cleaned sql file

Use datagrip to generate the logical schema from the physical schema, I can use my sql

## STEP 2.1 ANALYSING THE SOURCE CODE TO ENRICH THE LOGICAL SCHEMA

### SQL Inspect

SQL inspect help us to do the statics analysis of sql query to obtain more information if any new about foreign key, type of assiocaitions between tables and so on.
SQL inspect infered there's a query wherever a **query executor(exec)** is called; this is defined in the SQL inspect **extractor** setting which used JDBC, JPA, SPRING or/and Android hotspot finder. This intuition is based on the **queries** tool used after the project analysis. In it configuration the sql analyzer was setted up as the mysql file
containing the DDL and DML of this project to help sql inspector build the schema.
The additional information for this analysis was gotten using the SQL inspect metrics tool.

#### FK counts

select join queries in the project was very useful to analyze foreing keys

tool_user:

- c.id = company_id

task:

- t.requeriment_id = ? / requiremets
- t.id = p.id // planning // so the task id is also a foreign key to planning id // confirmed in task dao and the deletion flow of a task
- but not all p.id is a task id so may be task is a child or sub table of planning // from a comment actual line 615 TaskDAO
-

task_status: not

task_history:

- task_status_id = ts.id / task status
- u.id = th.user_id / tool user
- th.task_id = t.id / task
- resource_id=? / ressource
- th.id = th.iteration / confirmed iteration is a foreign key

requirements

-

Counts: 6

#### Others Constraints

Insert and delete and update queries in the project was very useful to analyze constraints

task_history:

- in com.pandor.dao: TakHistoryDAO.java
  - creation_date: if not provided then now else provided
  - $\text{task\_history.iteration} \neq \text{NULL} \Rightarrow \exists o \in \text{occurrence} : o.id = \text{task\_history.iteration} \And \text{task\_history.iteration} \notin \{\text{""},\ \text{"-1"}\}$
  - from this file perspective may be iteration refered to occurance
  - Important thing i we want to keep iteration then we must add occurence

task:

- when we delete a task we delete where it's referenced: task_history, planning, resource_task

## Step 2: ANALYSING THE SOURCE CODE TO FIND QUERIES THAT SQL INSPECT MISSES

### Method 1: VS Code Search with Regex

As it's known sql inspect infered that there's a query wherever a **query executor(exec)** is called, but what if the query string is not at the same place as the query executor. To start simply a simple methode was used to find queries missed by sql inspect which what to form common sql query pattern using regular expression outside the files where the query executors were, we notices the almost all query execitors for this project where DAO files, so we exclude them.

> AI Refactored: SQL Inspect infers that a query exists wherever a **query executor** (`exec`) is called. However, the query string is not always in the same place as the executor (for example, it may be built in a constant, a service class, or a helper method). To find the queries SQL Inspect missed, we used a simple method: we wrote regular expressions for common SQL query patterns and searched **outside** the files that contain the query executors. We noticed that almost all query executors in this project are in DAO files, so we excluded those files from the search.

### Forming SQL Patterns with Regex to Match the MySQL Queries Used in the Project

- **Regex pattern used** (VS Code search, _Use Regular Expression_ on, _Match Case_ off):

```regex
\b(SELECT\s+.+\s+FROM|INSERT\s+(IGNORE\s+)?INTO|REPLACE\s+INTO|UPDATE\s+[`\w.]+\s+SET|DELETE\s+(\w+\s+)?FROM)\s+[`\w.]*
```

- **Files excluded** (DAO classes, `.sql` files, and dependency/build folders):

```
**/*DAO*, **/*Dao*, **/*.sql, **/node_modules, **/target, **/build, **/.git
```

![Vscode search query](resources/vscode-search-query.png)

### Findings

SQL Inspect only detected queries in most of the files of `com.pandora.dao` and in one file of `com.pandora.bus.alert` (`ReplicateTableNotification`). Searching with the regex outside the DAO files found additional queries in the gadgets, the Jasper reports and a JSP page. Only queries that use tables from the table selection are listed.

#### Confirmed (table name visible in the matched line)

| File                                                             | Line(s)            | Tables from the list                         |
| ---------------------------------------------------------------- | ------------------ | -------------------------------------------- |
| `java/com/pandora/bus/gadget/Gadget.java`                        | 221, 225, 242, 246 | resource, customer, tool_user                |
| `java/com/pandora/bus/gadget/ResourceAllocationChartGadget.java` | 111                | resource, tool_user                          |
| `web/jsp/showAllRequirement.jsp`                                 | 197, 227           | project (also `occurrence`, not in the list) |
| `projectReqPriority.jrxml`                                       | 27                 | requeriment                                  |
| `estimatedActualAnalysis.jrxml`                                  | 16                 | project (subquery)                           |

#### To verify (query mixed with non listed tables)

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

### Discussion

> Before Ai organize my idea: sql inspect may not find if it doesn't support the hospot. For the file in bus gadget sql inspect didn't find find them cause the sql execution calling is qdel.performQuery with qdel = new DbQueryDelegate from import com.pandora.delegate.DbQueryDelegate; while sql inspct track pstmt.executeQuery with pstmt = c.prepareStatement("select current_timestamp as actualDate");

SQL Inspect infers that a query exists wherever a **query executor** (`exec`) is called. Query executors are defined in SQL Inspect's **extractor** settings, which can use the JDBC, JPA, Spring and/or Android hotspot finders. A query executor that is not covered by one of these hotspot finders is not detected, so SQL Inspect does not find the queries that go through it.

This is the case for the classes in `com.pandora.bus.gadget`. They run their queries through a project-specific wrapper instead of a standard API:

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
