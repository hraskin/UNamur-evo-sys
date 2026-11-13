# Foreign keys count

The following report the number of table references found and missed. The methodology uses name-based matching on the tables' columns.

| Table | Outcoming (found/expected) | Incoming (found/expected) | Missing outcoming | Missing incoming |
|---|---|---|---|---|
| `project` | 2/4 | 13/13 | `project -> project` ; `project -> planning` | / |
| `project_status` | 0/0 | 1/1 | / | / |
| `company` | 0/0 | 2/2 | / | / |
| `tool_user` | 4/4 | 0/4 | / | `task_history -> tool_user` ; `requirement_history -> tool_user` ; `requirement -> tool_user` ; `customer -> tool_user` |
| `dom_function` | 0/0 | 3/3 | / | / |
| `customer` | 2/3 | 1/2 | `customer -> tool_user` | `resource -> customer` |
| `customer_function` | 0/0 | 3/3 | / | / |
| `department` | 0/0 | 1/1 | / | / |
| `area` | 0/0 | 1/1 | / | / |
| `planning` | 0/0 | 0/4 | / | `task -> planning` ; `invoice -> planning` ; `project -> planning` ; `requirement -> planning` |
| `category` | 1/1 | 7/7 | / | / |
| `requirement` | 3/5 | 2/2 | `requirement -> planning` ; `requirement -> tool_user` | / |
| `requirement_status` | 0/0 | 2/2 | / | / |
| `requirement_history` | 2/3 | 0/0 | `requirement_history -> tool_user` | / |
| `risk` | 1/1 | 3/3 | / | / |
| `risk_status` | 0/0 | 2/2 | / | / |
| `risk_history` | 3/3 | 0/0 | / | / |
| `task` | 4/5 | 2/2 | `task -> planning` | / |
| `task_status` | 0/0 | 2/2 | / | / |
| `task_history` | 4/6 | 0/0 | `task_history -> tool_user` ; `task_history -> resource_task` | / |
| `resource` | 1/2 | 3/5 | `resource -> customer` | `resource_capacity -> resource` (double) ; `resource_task -> resource` (double) |
| `resource_capacity` | 2/3 | 0/0 | `resource_capacity -> resource` (double) | / |
| `resource_task` | 4/5 | 0/1 | `resource_task -> resource` (double) | `task_history -> resource_task` |
| `report` | 2/2 | 1/1 | / | / |
| `project_report` | 2/2 | 0/0 | / | / |
| `invoice` | 3/4 | 2/2 | `invoice -> planning` | / |
| `invoice_item` | 1/1 | 0/0 | / | / |
| `invoice_status` | 0/0 | 2/2 | / | / |
| `invoice_history` | 3/3 | 0/0 | / | / |

## Notes
- Recurrent references are counted has outcoming reference. 
