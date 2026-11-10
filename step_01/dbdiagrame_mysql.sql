-- tool_user
create table tool_user (
	id varchar(10) not null,
	username varchar(30) not null,
	password varchar(70) null,
	name varchar(50) not null,
	email varchar(70),
	phone varchar(20),
	color varchar(10),
	department_id varchar(10) not null,
	area_id varchar(10) not null,
	function_id varchar(10) null,
	company_id varchar(10) null,
	country varchar(2) not null,
	language varchar(2) not null,
	auth_mode varchar(200) null,
	birth date null,
	permission text null,
	pic_file mediumblob null,
	final_date timestamp null,
	creation_date timestamp null,	
primary key pk_user (id) 
);

-- company
create table company (
	id varchar(10) not null,
	name varchar(25) not null,
	full_name varchar(255) null,
	company_number varchar(255) null,
	address varchar(255) null,
	city varchar(255) null,
	state_province varchar(50) null,
	country varchar(100) null,
primary key pk_company (id) 
);
 
-- department 
create table department (
	id varchar(10) not null,
	name varchar (50),
	description varchar (100),
primary key pk_department (id) 
);

-- dom_function 
create table dom_function (
	id varchar(10) not null,
	name varchar (50),
	description varchar (100),
primary key pk_dom_function (id)
);

-- area 
create table area (
	id varchar(10) not null,
	name varchar (50),
	description varchar (100),
primary key pk_area (id)
);

-- category 
create table category (
	id varchar(10) not null,
	name varchar (50),
	description varchar (100),
	type int(2) null,
	project_id varchar (10) null,
    billable int(1) NULL,
	disable_view int(1) NULL,
	is_defect int(1) NULL,
	is_testing int(1) NULL,
	is_developing int(1) NULL,
	category_order int(2) null,
primary key pk_category (id)
);

-- customer 
create table customer (
	id varchar (10) not null,
	project_id varchar (10) not null,
	is_disable int(1) null,	
	is_req_acceptable int(1) null,
	can_see_tech_comment int(1) null,
    pre_approve_req int(1) null,
	can_see_discussion int(1) null,
	function_id varchar(10) null,
	can_see_other_reqs int(1) null,
	can_open_otherowner_reqs int(1) null,
primary key pk_customer (id, project_id)
);

-- resource 
create table resource (
	id varchar (10) not null,
	project_id varchar (10) not null,
	can_self_alloc int(1) null,
	can_see_repository int(1) null,
	can_see_invoice int(1) null,
	cost_per_hour decimal(9,2) null,
	can_see_customer int(1) null,
	capacity_per_day decimal(9,2) null,
primary key pk_resource (id, project_id)
);

-- project_status
create table project_status (
	id varchar(10) not null,
	name varchar (50),
	note varchar (100),
	state_machine_order bigint(4) ,
primary key pk_proj_status (id)
);

-- requeriment_status
create table requeriment_status (
	id varchar(10) not null,
	name varchar (50),
	description varchar (100),
	state_machine_order bigint(4),
	accept_project_id varchar(10) null,
	parent_id varchar(10) null,
primary key pk_req_status (id)
);

-- task_status
create table task_status (
	id varchar(10) not null,
	name varchar (50),
	description varchar (100),
	state_machine_order bigint(4),
primary key pk_task_status (id)
);

-- project
create table project (
	id varchar(10) not null,
	name varchar (30),
	parent_id varchar (10),
	can_alloc varchar(1) null,
	project_status_id varchar (10) not null,
	repository_url varchar (200),
	repository_class varchar (200),
	repository_user varchar(40),
	repository_pass varchar(40),
	estimated_closure_date timestamp null,
	allow_billable int(1) null,
	company_id varchar(10) null,
	budget bigint(20) NOT NULL,
primary key pk_project (id)
) ;

-- project_report
create table project_report (
	report_id varchar(10) not null,
	project_id varchar(10) not null,
primary key pk_project_report (report_id, project_id)
);


-- requeriment
create table requeriment (
	id varchar(10) not null,
	suggested_date timestamp null,
	deadline_date timestamp null,	
	project_id varchar (10) not null,
	user_id varchar (10) not null,
	requeriment_status_id varchar (10) not null,
	priority int(1) not null,
	is_acceptance int(1) null,
	category_id varchar (10) null,
	reopening bigint(6) null,
primary key pk_req (id)
);

-- task
create table task (
	id varchar(10) not null,
	name varchar (50),
	project_id varchar (10) not null,
	requeriment_id varchar (10),
	category_id varchar (10) not null,
	task_id varchar (10),
	is_parent_task int(1),
	created_by varchar (10) null,
	is_unpredictable int(1) null,
primary key pk_task (id)
);

-- resource_task
create table resource_task (
	task_id varchar (10) not null,
	resource_id varchar (10) not null,
	project_id varchar (10) not null,
	start_date timestamp not null,
	estimated_time bigint(6) not null,
	actual_date timestamp null,
	actual_time bigint(6) null,	
	task_status_id varchar (10) not null,
	is_acceptance_task int(1),
	billable int(1) null,
primary key pk_resourcetask (task_id, resource_id, project_id)
);


-- requeriment_history
create table requeriment_history (
	requeriment_id varchar (10) not null,
	requeriment_status_id varchar (10) not null,
	creation_date timestamp not null,
	user_id varchar (10),	
	iteration varchar(10) null,
	comment text,		
primary key pk_req_hist (requeriment_id, requeriment_status_id, creation_date)
);


-- task_history
create table task_history (
	task_id varchar (10) not null,
	resource_id varchar (10) not null,
	project_id varchar (10) not null,
	task_status_id varchar (10) not null,
	creation_date timestamp not null,	
	start_date timestamp not null,
	estimated_time bigint(6) not null,
	actual_date timestamp null,
	actual_time bigint(6) null,		
	user_id varchar (10),
	iteration varchar(10) null,	
	comment text,
primary key pk_task_hist (task_id, resource_id, project_id, task_status_id, creation_date)
);


-- report
create table report (
	id varchar(10) not null,
	name varchar(100) null,
	description text null,
	type int(2) not null,
	kpi_type int(2) null,
	report_perspective_id varchar(10) not null,
	sql_text text null,
	execution_hour int(2) not null,
	last_execution timestamp null,
	project_id varchar(10) not null,
	final_date timestamp null,
	data_type int(2) not null,
	file_name varchar(100) null,
	category_id varchar(10) null,
	profile_view varchar(1) null,
	goal varchar(25) null,
	tolerance varchar(25) null,
	tolerance_type varchar(2) null,
primary key pk_report (id)
);


-- risk   
create table risk (
	id varchar (10) not null,
	project_id varchar(10) not null,
	category_id varchar(10) not null,
	name varchar(50) not null,
	probability varchar(2) not null,
	impact varchar(2) not null,
	tendency varchar(2) not null,	
	responsible varchar(40) null,	
	risk_status_id varchar (10) not null,
	strategy TEXT null,	
	contingency TEXT null,
	impact_cost varchar(1) null,
	impact_time varchar(1) null,
	impact_quality varchar(1) null,
	impact_scope varchar(1) null,
	risk_type varchar(1) null,
primary key pk_risk (id)
);

-- risk_history
create table risk_history (
	risk_id varchar (10) not null,
	risk_status_id varchar (10) not null,
	risk_status_label varchar (60) null,	
	creation_date timestamp not null,
	user_id varchar (10) not null,
	history TEXT,
	probability varchar(2) null,
	impact varchar(2) null,
	tendency varchar(2) null,	
	impact_cost varchar(1) null,
	impact_time varchar(1) null,
	impact_quality varchar(1) null,
	impact_scope varchar(1) null,
	risk_type varchar(1) null,	
	name text null,
	description text null,
	responsible varchar(40) null,
    category_id varchar(10) null,
    strategy TEXT null,
    contingency TEXT null,	
primary key pk_risk_history (risk_id, risk_status_id, creation_date, user_id)
);

-- risk_status
create table risk_status (
	id varchar(10) not null,
	name varchar (50),
	description varchar (100),
	status_type varchar(1) not null,
primary key pk_risk_status (id)
);


-- resource_capacity
create table resource_capacity (
	resource_id varchar(10) NOT NULL,
	project_id varchar(10) NOT NULL,
    cap_year int(4) NOT NULL,
	cap_month int(2) NOT NULL,
	cap_day int(2) NOT NULL,
	capacity int(4) NOT NULL,
	cost_per_hour int(10) NULL,
primary key pk_resource_capacity (resource_id, project_id, cap_year, cap_month, cap_day)	
);

-- customer_function
create table customer_function (
	customer_id varchar(10) NOT NULL,
	project_id varchar(10) NOT NULL,
	function_id varchar(10) NOT NULL,
	creation_date timestamp NOT NULL,	
primary key pk_customer_function (customer_id, project_id, function_id)	
);

-- invoice_status
create table invoice_status (
	id varchar(10) not null,
	name varchar (50),
	description varchar (100),
	state_machine_order bigint(4),
primary key pk_invoice_status (id)
);

-- invoice
create table invoice (
	id varchar(10) NOT NULL,
	name varchar(50) NOT NULL,
	project_id varchar(10) NOT NULL,
    category_id varchar(10) NOT NULL,
	due_date timestamp NOT NULL,
	invoice_status_id varchar(10) NOT NULL,
	invoice_date timestamp NULL,
	invoice_number varchar(40) NULL,
	purchase_order varchar(40) NULL,
	contact varchar(70) NULL,
primary key pk_invoice (id)	
);

-- invoice_item
create table invoice_item (
	invoice_id varchar(10) NOT NULL,
	invoice_item_id varchar(10) NOT NULL,
	name varchar(50) null,
	type int(1) NOT NULL,
	price bigint(20) NOT NULL,
    amount int(3) NOT NULL,
    type_index int(2) NOT NULL,
primary key pk_invoice_item (invoice_id, invoice_item_id)	
);

-- invoice_history
create table invoice_history (
	invoice_id varchar (10) not null,
	creation_date timestamp not null,
	name varchar(50) NOT NULL,
    category_id varchar(10) NOT NULL,
    invoice_status_id varchar(10) NOT NULL,
	due_date timestamp NOT NULL,
	invoice_date timestamp NULL,
	invoice_number varchar(40) NULL,
	purchase_order varchar(40) NULL,
	contact varchar(70) NULL,
	description TEXT NULL,
	total_price bigint(20) NULL,
	user_id varchar (10) not null,
primary key pk_invoice_hist (invoice_id, creation_date)
);


alter table invoice add constraint invoice_category foreign key (category_id) references category (id);

alter table invoice add constraint invoice_status foreign key (invoice_status_id) references invoice_status (id);

alter table invoice_item add constraint inv_item_invoice foreign key (invoice_id) references invoice (id);

alter table tool_user add constraint user_department foreign key (department_id) references department (id);

alter table tool_user add constraint user_area foreign key (area_id) references area (id);

alter table tool_user add constraint user_function foreign key (function_id) references dom_function (id); 

alter table tool_user add constraint user_company foreign key (company_id) references company (id);

alter table customer add constraint customer_user foreign key (id) references tool_user (id);

alter table resource add constraint resource_customer foreign key (id, project_id) references customer (id, project_id);

alter table customer add constraint customer_project foreign key (project_id) references project (id);

alter table project add constraint project_parent_project foreign key (parent_id) references project (id); 

alter table project add constraint project_status_project foreign key (project_status_id) references project_status (id); 

alter table project add constraint proj_company foreign key (company_id) references company (id);

alter table requeriment add constraint req_cat foreign key (category_id) references category (id); 

alter table requeriment add constraint req_project foreign key (project_id) references project (id); 

alter table requeriment add constraint req_status_req foreign key (requeriment_status_id) references requeriment_status (id); 

alter table requeriment add constraint req_user foreign key (user_id) references tool_user (id); 

alter table requeriment_history add constraint req_hist_req foreign key (requeriment_id) references requeriment (id); 

alter table requeriment_history add constraint req_hist_status foreign key (requeriment_status_id) references requeriment_status (id); 

alter table requeriment_history add constraint req_hist_user foreign key (user_id) references tool_user (id); 
 
alter table task add constraint task_proj foreign key (project_id) references project (id); 

alter table task add constraint task_req foreign key (requeriment_id) references requeriment (id); 

alter table task add constraint task_cat foreign key (category_id) references category (id); 

alter table task add constraint task_task foreign key (task_id) references task (id); 

alter table resource_task add constraint task_res_task foreign key (task_id) references task (id); 

alter table resource_task add constraint res_res_task foreign key (resource_id, project_id) references resource (id, project_id); 

alter table resource_task add constraint res_task_status_task foreign key (task_status_id) references task_status (id); 

alter table task_history add constraint task_hist_res_task foreign key (task_id, resource_id, project_id) references resource_task (task_id, resource_id, project_id); 

alter table task_history add constraint task_hist_status_task foreign key (task_status_id) references task_status (id);

alter table task_history add constraint task_hist_user foreign key (user_id) references tool_user (id); 

alter table report add constraint report_project foreign key (project_id) references project (id); 

alter table report add constraint report_cat foreign key (category_id) references category (id); 
	
alter table category add constraint cat_project foreign key (project_id) references project (id); 

alter table risk add constraint risk_project foreign key (project_id) references project (id); 

alter table risk_history add constraint risk_risk_hist foreign key (risk_id) references risk (id); 

alter table risk_history add constraint risk_status_hist foreign key (risk_status_id) references risk_status (id); 

alter table resource_capacity add constraint res_cap_resource foreign key (resource_id, project_id) references resource (id, project_id);

alter table customer_function add constraint cus_func_customer foreign key (customer_id, project_id) references customer (id, project_id);

alter table customer_function add constraint cus_func_project foreign key (project_id) references project (id);

alter table customer_function add constraint cus_func_function foreign key (function_id) references dom_function (id);

alter table project_report add constraint proj_rep_report foreign key (report_id) references report (id);

alter table project_report add constraint proj_rep_proj foreign key (project_id) references project (id);

