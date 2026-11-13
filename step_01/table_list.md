## Tables selection

- area
- category 
- company
- customer
- customer_function
- department
- dom_function (renamed)
- invoice
- invoice_item
- invoice_history
- invoice_status
- projects
- projects_status 
- report
- requirements
- requirements_status
- requeriment_history
- resource
- resource_capacity
- resource_task
- risk
- risk_history
- risk_status
- task
- task_history
- tool_user
- planning
- project_report (+)
- task_status (+)

## Details

- The table *function* was renamed as *dom_function* due to MySQL reserved words.
- The table *project_report* was added because it was first missed, but we believe that it provides meaningful information to the domain.
- The table *task_status* was added because it is necessary to link a *task_history* to a *resource_task*.

## Method

For the tables selection, using intuition and table reference count, we select 2 main tables: *tool_user* and *project*. Then, starting from these tables, we expanded the reference tree with depth of 2 to locate meaningful tables for the domain. The final selection was made using table pertinence.