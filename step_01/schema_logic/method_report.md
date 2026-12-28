# Foreign keys count

## Name Matching

The following report the number of table references found and missed. The methodology uses name-based matching on the tables' columns.

In total, we found 44 outgoing logic relations and 53 incoming logic relations with this technique.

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

### Notes
- Recurrent references are counted has outcoming reference. 

## Code Source Exploration

The following report the foreigning keys identified by exploring the source code.

### invoice_history -> tool_user

The column *user_id* reference the class UserDAO which is the class associated to the table *tool_user*. When inserting a new *invoice_history* the *user_id* is the one of the associated *tool_user*.

### resource -> customer

The class ResourceDAO (class associated to the table *resource*) extends the class CustomerDAO (class associated to the table *customer*) using the id as the common reference. Resource is therefore a child of customer.

### task_history -> tool_user

The column *user_id* reference the class UserDAO which is the class associated to the table *tool_user*. When inserting a new *task_history* the *user_id* is the one of the associated *tool_user*.

### task -> tool_user

The column *created_by* reference the class UserDAO which is the class associated to the table *tool_user*. When inserting a new *task* the *created_by* is the one of the associated *tool_user*.

### task -> planning

The class TaskDAO (class associated to the table *task*) extends the class PlanningDAO (class associated to the table *planning*) using the id as the common reference. Task is therefore a child of planning.

### requeriment_history -> tool_user

The column *user_id* reference the class UserDAO which is the class associated to the table *tool_user*. When inserting a new *requeriment_history* the *user_id* is the one of the associated *tool_user*.

### risk_history -> tool_user

The column *user_id* reference the class UserDAO which is the class associated to the table *tool_user*. When inserting a new *risk_history* the *user_id* is the one of the associated *tool_user*.

### invoice -> planning

The class InvoiceDAO (class associated to the table *invoice*) extends the class PlanningDAO (class associated to the table *planning*) using the id as the common reference. Invoice is therefore a child of planning.

### requeriment -> planning

The class RequerimentDAO (class associated to the table *requeriment*) extends the class PlanningDAO (class associated to the table *planning*) using the id as the common reference. Requeriment is therefore a child of planning.

### requeriment -> customer

The column *user_id* reference the class CustomerDAO which is the class associated to the table *customer* (sub-type of *tool_user*). When inserting a new *requeriment* the *user_id* is the one of the associated *customer*.

### risk -> planning

The class RiskDAO (class associated to the table *risk*) extends the class PlanningDAO (class associated to the table *planning*) using the id as the common reference. Risk is therefore a child of planning.

### customer -> tool_user

The class CustomerDAO (class associated to the table *customer*) extends the class UserDAO (class associated to the table *tool_user*) using the id as the common reference. Customer is therefore a child of tool_user.

### project -> project

The column *parent_id* reference another id inside the table *project*, it is an auto-reference.

### project -> planning

The class ProjectDAO (class associated to the table *project*) extends the class PlanningDAO (class associated to the table *planning*) using the id as the common reference. Project is therefore a child of planning.

#### Notes
- In addition to the manual exploration of source code, we prompted Claude to identify the foreign keys using the code source. We identify the same keys, with the exception of `task_history -> resource_task` where Claude indicates that it uses the column *resource_id* as the reference, but no trace in the code confirmed this.