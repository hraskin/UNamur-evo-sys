## Content

- **table_list.txt:** contains the selected tables for the analysis
- **original_mysql.sql:** SQL dump to create the database (contains all tables from the original source code)
- **reduced_mysql.sql:** SQL dump with the tables selected for the analysis

## Step 1 From the DDL sql extract all the schemas (PS, LS, CS)

- Table selection:
  - 3 main table was selected by reference count and some intuition. The most refenrences table was: project(around 16 ref), planning(around 13 ref), tool_user(around 7 ref).
  - Expand the tree starting from these 3 main table by following the foreign keys to a given depth (around 2).
  - Check composite keys so joins are complete
  - Then choose table based on their pertinence and our goal
    - Drop `planning` even though it is has many ref: it is just a technical supertype.

- Sql cleaning: the main sql file was cleaned based on thhe selected table and every drop table and insert table queries was removed

- Physical schema extraction
  Dbdiagram.io was used to get a physical schema by importing the cleaned sql file
