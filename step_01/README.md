## Content

- **table_list.md:** contains the selected tables for the analysis and method.
- **db:** contains the original database schema
- **schema_physic:** contains the data and diagram related to the physical schema.
- **schema_logic:** contains the data and diagram related to the logical schema.
- **schema_conceptual:** contains the data and diagram related to the conceptual schema.


## Notes
Because the original project uses an old MySQL version, please run in the database:
```sql
SET GLOBAL restrict_fk_on_non_standard_key = OFF;
```
