drop table if exists project_qualifier_value;
drop table if exists user_edi_link;
drop table if exists external_data_attach;
drop table if exists external_data;
drop table if exists artifact_template;
drop table if exists artifact;
drop table if exists db_repository_version;
drop table if exists db_repository_item;
drop table if exists db_repository_sequence;
drop table if exists expense;
drop table if exists cost_history;
drop table if exists cost_installment;
drop table if exists cost;
drop table if exists cost_status;
drop table if exists invoice_history;
drop table if exists invoice_item;
drop table if exists invoice;
drop table if exists invoice_status;
drop table if exists repository_history;
drop table if exists repository_file_plan;
drop table if exists repository_file_project;
drop table if exists repository_file;
drop table if exists customer_function;
drop table if exists resource_capacity;
drop table if exists question_answer;
drop table if exists question_alternative;
drop table if exists survey_question;
drop table if exists survey;
drop table if exists custom_form;
drop table if exists meta_form;
drop table if exists custom_node_template;
drop table if exists step_node_template;
drop table if exists decision_node_template;
drop table if exists node_template;
drop table if exists template;
drop table if exists plan_relation;
drop table if exists risk_history;
drop table if exists risk;
drop table if exists risk_status;
drop table if exists attachment_history;
drop table if exists attachment;
drop table if exists occurrence_field_table;
drop table if exists occurrence_kpi;
drop table if exists occurrence_history;
drop table if exists occurrence_field;
drop table if exists occurrence_dependency; 
drop table if exists occurrence;
drop table if exists additional_table;
drop table if exists additional_field;
drop table if exists meta_field;
drop table if exists preference;
drop table if exists report_result;
drop table if exists project_report;
drop table if exists report;
drop table if exists notification_field;
drop table if exists notification;
drop table if exists resource_task_alloc;
drop table if exists resource_task_alloc_plann;
drop table if exists task_history;
drop table if exists project_history;
drop table if exists requeriment_history;
drop table if exists resource_task;
drop table if exists task;
drop table if exists requeriment;
drop table if exists task_status;
drop table if exists requeriment_status;
drop table if exists root;
drop table if exists leader;
drop table if exists resource;
drop table if exists customer;
drop table if exists discussion_topic;
drop table if exists discussion;
drop table if exists category;
drop table if exists repository_policy;
drop table if exists project;
drop table if exists project_status;
drop table if exists planning;
drop table if exists tool_user;
drop table if exists area;
drop table if exists dom_function;
drop table if exists department;
drop table if exists company;
drop table if exists event_log;
drop table if exists p_sequence;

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
	dom_function_id varchar(10) null,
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
 
create table department (
	id varchar(10) not null,
	name varchar (50),
	description varchar (100),
primary key pk_department (id) 
);

create table dom_function (
	id varchar(10) not null,
	name varchar (50),
	description varchar (100),
primary key pk_function (id)
);

create table area (
	id varchar(10) not null,
	name varchar (50),
	description varchar (100),
primary key pk_area (id)
);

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

create table project_status (
	id varchar(10) not null,
	name varchar (50),
	note varchar (100),
	state_machine_order bigint(4) ,
primary key pk_proj_status (id)
);

create table requeriment_status (
	id varchar(10) not null,
	name varchar (50),
	description varchar (100),
	state_machine_order bigint(4),
	accept_project_id varchar(10) null,
	parent_id varchar(10) null,
primary key pk_req_status (id)
);

create table task_status (
	id varchar(10) not null,
	name varchar (50),
	description varchar (100),
	state_machine_order bigint(4),
primary key pk_task_status (id)
);

create table planning (
	id varchar(10) not null,
	description text,
	creation_date timestamp not null,
	final_date timestamp null,
	iteration varchar(10) null,
 	rich_text_desc text null,
	visible varchar(1) null,
primary key pk_planning (id)
);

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

create table requeriment_history (
	requeriment_id varchar (10) not null,
	requeriment_status_id varchar (10) not null,
	creation_date timestamp not null,
	user_id varchar (10),	
	iteration varchar(10) null,
	comment text,		
primary key pk_req_hist (requeriment_id, requeriment_status_id, creation_date)
);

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

create table project_report (
	report_id varchar(10) not null,
	project_id varchar(10) not null,
primary key pk_project_report (report_id, project_id)
);
        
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

create table risk_status (
	id varchar(10) not null,
	name varchar (50),
	description varchar (100),
	status_type varchar(1) not null,
primary key pk_risk_status (id)
);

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

create table customer_function (
	customer_id varchar(10) NOT NULL,
	project_id varchar(10) NOT NULL,
	dom_function_id varchar(10) NOT NULL,
	creation_date timestamp null,	
primary key pk_customer_function (customer_id, project_id, dom_function_id)	
);

create table invoice_status (
	id varchar(10) not null,
	name varchar (50),
	description varchar (100),
	state_machine_order bigint(4),
primary key pk_invoice_status (id)
);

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

/*
alter table invoice add constraint invoice_category foreign key (category_id) references category (id);

alter table invoice add constraint invoice_status foreign key (invoice_status_id) references invoice_status (id);

alter table invoice add constraint invoice_planning foreign key (id) references planning (id);

alter table invoice_item add constraint inv_item_invoice foreign key (invoice_id) references invoice (id);

alter table tool_user add constraint user_department foreign key (department_id) references department (id);

alter table tool_user add constraint user_area foreign key (area_id) references area (id);

alter table tool_user add constraint user_function foreign key (function_id) references function (id); 

alter table tool_user add constraint user_company foreign key (company_id) references company (id);

alter table customer add constraint customer_user foreign key (id) references tool_user (id);

alter table resource add constraint resource_customer foreign key (id, project_id) references customer (id, project_id);

alter table customer add constraint customer_project foreign key (project_id) references project (id);

alter table project add constraint project_parent_project foreign key (parent_id) references project (id); 

alter table project add constraint project_status_project foreign key (project_status_id) references project_status (id); 

alter table project add constraint proj_company foreign key (company_id) references company (id);

alter table requeriment add constraint req_parent foreign key (id) references planning (id); 

alter table requeriment add constraint req_cat foreign key (category_id) references category (id); 

alter table project add constraint project_parent foreign key (id) references planning (id); 

alter table requeriment add constraint req_project foreign key (project_id) references project (id); 

alter table requeriment add constraint req_status_req foreign key (requeriment_status_id) references requeriment_status (id); 

alter table requeriment add constraint req_user foreign key (user_id) references tool_user (id); 

alter table requeriment_history add constraint req_hist_req foreign key (requeriment_id) references requeriment (id); 

alter table requeriment_history add constraint req_hist_status foreign key (requeriment_status_id) references requeriment_status (id); 

alter table requeriment_history add constraint req_hist_user foreign key (user_id) references tool_user (id); 

alter table task add constraint task_parent foreign key (id) references planning (id); 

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

alter table customer_function add constraint cus_func_customer foreign key (customer_id) references customer (id);

alter table customer_function add constraint cus_func_project foreign key (project_id) references project (id);

alter table customer_function add constraint cus_func_function foreign key (function_id) references dom_function (id);

alter table project_report add constraint proj_rep_report foreign key (report_id) references report (id);

alter table project_report add constraint proj_rep_proj foreign key (project_id) references project (id);
*/

insert into area (id,name,description) values ('1','Development','Development'); 
insert into area (id,name,description) values ('10','Purchasing','Purchasing'); 
insert into area (id,name,description) values ('2','Maintenance','Maintenance'); 
insert into area (id,name,description) values ('3','Suport','Suport'); 
insert into area (id,name,description) values ('4','Researching','Researching'); 
insert into area (id,name,description) values ('5','Account','Account'); 
insert into area (id,name,description) values ('6','Selling','Selling'); 
insert into area (id,name,description) values ('7','Customer Care','Customer Care'); 
insert into area (id,name,description) values ('8','Finance','Finance '); 
insert into area (id,name,description) values ('9','Directory','Directory'); 

insert into department (id,name,description) values ('1','Purchasing','Purchasing Department'); 
insert into department (id,name,description) values ('2','Finance','Finance Department'); 
insert into department (id,name,description) values ('3','HR','Human Resouce Department'); 
insert into department (id,name,description) values ('4','IT','IT Department'); 
insert into department (id,name,description) values ('5','Marketing','Marketing Department'); 
insert into department (id,name,description) values ('6','Directory','Directory'); 
insert into department (id,name,description) values ('7','Account','Account Department'); 
insert into department (id,name,description) values ('8','Commercial','Commercial Department'); 

insert into dom_function (id,name,description) values ('1','Purchase Analist','Purchase Analist'); 
insert into dom_function (id,name,description) values ('10','Customer Attendent','Customer Care Attendent'); 
insert into dom_function (id,name,description) values ('11','Finance Analist','Finance Analist'); 
insert into dom_function (id,name,description) values ('12','Secretary','Secretary'); 
insert into dom_function (id,name,description) values ('13','DBA','Data Base administrator'); 
insert into dom_function (id,name,description) values ('14','Support Analist','Support Analist (Helpdesk)'); 
insert into dom_function (id,name,description) values ('15','Computer Programmer','Computer Programmer');
insert into dom_function (id,name,description) values ('16','Final User','Final User');
insert into dom_function (id,name,description) values ('2','Adm.Assistent','Adm.Assistent'); 
insert into dom_function (id,name,description) values ('3','Coordenator','Coordenator'); 
insert into dom_function (id,name,description) values ('4','Diretor','Diretor'); 
insert into dom_function (id,name,description) values ('5','President','President'); 
insert into dom_function (id,name,description) values ('6','Manager','Manager Department'); 
insert into dom_function (id,name,description) values ('7','System Analist','System Analist'); 
insert into dom_function (id,name,description) values ('8','Purchaser','Purchaser'); 
insert into dom_function (id,name,description) values ('9','Seller','Seller'); 

insert into project_status (id,name,note,state_machine_order) values ('1','Open','Open Project',1); 
insert into project_status (id,name,note,state_machine_order) values ('2','Closed','Closed Project',3); 
insert into project_status (id,name,note,state_machine_order) values ('3','Aborted','Aborted Project',3); 
insert into project_status (id,name,note,state_machine_order) values ('4','on-Hold','On-hold Project',2); 

insert into task_status (id,name,description,state_machine_order) values ('1','Open','Open',1); 
insert into task_status (id,name,description,state_machine_order) values ('2','Closed','Close',100); 
insert into task_status (id,name,description,state_machine_order) values ('3','Canceled','Canceled',101); 
insert into task_status (id,name,description,state_machine_order) values ('4','in-Progress','in-Progress',20); 
insert into task_status (id,name,description,state_machine_order) values ('5','on-Hold','on-Hold',50); 
insert into task_status (id,name,description,state_machine_order) values ('6','Reopen','Reopen',2);

insert into requeriment_status (id,name,description,state_machine_order) values ('1','Waiting Approve','Waiting Approve',1); 
insert into requeriment_status (id,name,description,state_machine_order) values ('3','Refused','Refused',202); 
insert into requeriment_status (id,name,description,state_machine_order) values ('4','Closed','Closed',201); 
insert into requeriment_status (id,name,description,state_machine_order) values ('5','Canceled','Canceled',200); 
insert into requeriment_status (id,name,description,state_machine_order) values ('6','Planned','Planned',100); 
insert into requeriment_status (id,name,description,state_machine_order) values ('7','in-Progress','in-Progress', 300); 

insert into tool_user (id,username,password,name,email,phone,color,department_id,area_id,dom_function_id,country,language) values ('2','franz','','Franz Kafka',NULL,NULL,'C0c0c0','2','4','11','BR','pt'); 
insert into tool_user (id,username,password,name,email,phone,color,department_id,area_id,dom_function_id,country,language) values ('3','root','','System Root', 'DO NOT REMOVE THIS USER',NULL,'000000','4','2','7','BR','pt'); 
insert into tool_user (id,username,password,name,email,phone,color,department_id,area_id,dom_function_id,country,language) values ('4','camus','','Albert Camus',NULL,NULL,'1199AA','6','9','3','BR','pt'); 
insert into tool_user (id,username,password,name,email,phone,color,department_id,area_id,dom_function_id,country,language) values ('5','noam','','Noam Chomsky',NULL,NULL,'F1E3AB','4','4','3','BR','pt'); 

insert into invoice_status (id,name,description,state_machine_order) values ('1','Bugdet','Bugdet',1); 
insert into invoice_status (id,name,description,state_machine_order) values ('2','Paid','Paid',100); 
insert into invoice_status (id,name,description,state_machine_order) values ('3','Canceled','Canceled',101); 
insert into invoice_status (id,name,description,state_machine_order) values ('4','Reviewed','Reviewed',40); 
insert into invoice_status (id,name,description,state_machine_order) values ('5','Submitted','Submitted',50); 

insert into project (id,name,parent_id,project_status_id,budget) values ('0','',NULL,'1',0); 
insert into project (id,name,parent_id,project_status_id,budget) values ('1','Help Desk Project Example','0','1',0); 
insert into project (id,name,parent_id,project_status_id,budget) values ('2','Development Project Example','0','1',0);

insert into category (id,name,description, type, project_id) values ('0','',NULL,NULL,NULL); -- MANDATORY
insert into category (id,name,description, type, project_id, billable) values ('1','Implementation' ,'',0, NULL, 1); 
insert into category (id,name,description, type, project_id, billable) values ('2','Analisys'       ,'',0, NULL, 1); 
insert into category (id,name,description, type, project_id, billable, is_defect, is_testing) values ('3','Testing','',0, NULL, 0, 0, 1); 
insert into category (id,name,description, type, project_id, billable, is_defect, is_testing) values ('4','Maintenance','',0, NULL, 0, 1, 0); 
insert into category (id,name,description, type, project_id, billable) values ('5','Support Service','',0, NULL, 1); 
insert into category (id,name,description, type, project_id, billable) values ('6','Trainning','',0, NULL, 0); 
insert into category (id,name,description, type, project_id) values ('7','Bug','',1, 2); 
insert into category (id,name,description, type, project_id) values ('8','Enhancement','',1, 2); 
insert into category (id,name,description, type, project_id) values ('9','Change','',1, 2); 
insert into category (id,name,description, type, project_id) values ('10','Failure-Software-Application','',1,1); 
insert into category (id,name,description, type, project_id) values ('11','Failure-Software-ERP', '',1, 1); 
insert into category (id,name,description, type, project_id) values ('12','Failure-Software-eMail', '',1, 1); 
insert into category (id,name,description, type, project_id) values ('13','Failure-Software-Internet', '',1, 1); 
insert into category (id,name,description, type, project_id) values ('14','Failure-Software-Other', '',1, 1); 
insert into category (id,name,description, type, project_id) values ('15','Failure-Hardware-Desktop', '',1, 1); 
insert into category (id,name,description, type, project_id) values ('16','Failure-Hardware-Printer', '',1, 1); 
insert into category (id,name,description, type, project_id) values ('17','Failure-Hardware-Connectivity', '',1, 1); 
insert into category (id,name,description, type, project_id) values ('18','Failure-Hardware-Other', '',1, 1); 
insert into category (id,name,description, type, project_id) values ('19','Service-HelpDesk-Password', '',1, 1); 
insert into category (id,name,description, type, project_id) values ('20','Service-HelpDesk-Connectivity', '',1, 1); 
insert into category (id,name,description, type, project_id) values ('21','Service-HelpDesk-Software', '',1, 1); 
insert into category (id,name,description, type, project_id) values ('22','Service-HelpDesk-Other', '',1, 1); 
insert into category (id,name,description, type, project_id) values ('23','Other','',1, NULL); 
insert into category (id,name,description, type, project_id) values ('24','Technical Risk','',4, NULL); 
insert into category (id,name,description, type, project_id) values ('25','Project Management Risk','',4, NULL); 
insert into category (id,name,description, type, project_id) values ('26','Organizational Risk','',4, NULL); 
insert into category (id,name,description, type, project_id) values ('27','External Risk','',4, NULL);
insert into category (id,name,description, type, project_id) values ('28','Project Management','', 2, NULL); 
insert into category (id,name,description, type, project_id) values ('29','Resource Management','', 2, NULL); 
insert into category (id,name,description, type, project_id) values ('30','Business Management','', 2, NULL); 
insert into category (id,name,description, type, project_id) values ('31','Management','', 3, NULL); 
insert into category (id,name,description, type, project_id) values ('32','Customer Relationship','', 3, NULL); 
insert into category (id,name,description, type, project_id) values ('33','Cost Center A','', 7, NULL);
insert into category (id,name,description, type, project_id) values ('34','Cost Center B','', 7, NULL);
insert into category (id,name,description, type, project_id) values ('35','Cost Center N','', 7, NULL); 
insert into category (id,name,description, type, project_id) values ('36','Specification','', 8, NULL);
insert into category (id,name,description, type, project_id) values ('37','Food','', 9, NULL);
insert into category (id,name,description, type, project_id) values ('39','Transport','', 9, NULL);
insert into category (id,name,description, type, project_id) values ('40','Aquisition','', 9, NULL);  

insert into customer (id,project_id) values ('2','0'); 
insert into customer (id,project_id) values ('3','0'); 
insert into customer (id,project_id) values ('4','0'); 
insert into customer (id,project_id) values ('5','0'); 
insert into customer (id,project_id) values ('2','1'); 
insert into customer (id,project_id) values ('4','1'); 
insert into customer (id,project_id) values ('5','1'); 
insert into customer (id,project_id) values ('2','2'); 
insert into customer (id,project_id) values ('4','2'); 
insert into customer (id,project_id) values ('5','2'); 

insert into resource (id,project_id,capacity_per_day) values ('3','0', 480); 
insert into resource (id,project_id,capacity_per_day) values ('5','1', 480); 
insert into resource (id,project_id,capacity_per_day) values ('2','2', 480); 
insert into resource (id,project_id,capacity_per_day) values ('4','2', 480); 

insert into customer (id,project_id) values ('3','1'); 
insert into customer (id,project_id) values ('3','2'); 
insert into resource (id,project_id,capacity_per_day) values ('3','1', 480); 
insert into resource (id,project_id,capacity_per_day) values ('3','2', 480); 

insert into risk_status (id, name, description, status_type) values ('1', 'Identified', 'Identified', '0'); 
insert into risk_status (id, name, description, status_type) values ('2', 'Materialized', 'Materialized', '1'); 
insert into risk_status (id, name, description, status_type) values ('3', 'Canceled', 'Canceled', '2'); 

insert into report (id, name, type, report_perspective_id, sql_text, execution_hour, last_execution, project_Id, final_date, data_type, file_name, profile_view) values ('2', 'Project KPI Histogram', 0, '', 'select rr.report_id as report_id , r.name as name, cast(rr.value as SIGNED) as val, count(rr.value) as count from report_result rr, report r where rr.report_id = r.id and r.report_perspective_id <> 0 and r.data_type = 0 and rr.last_execution >= ?#Initial Date{}(2)# and rr.last_execution <= ?#Final Date{}(2)# and rr.value <> "0" group by report_id, val', 0, null, 0, null, 0, '#CLASS_PATH#/WEB-INF/classes/KPIHistogram.jasper', '3');
insert into report (id, name, type, report_perspective_id, sql_text, execution_hour, last_execution, project_Id, final_date, data_type, file_name, profile_view) values ('4', 'Requirement Overview', 0, '', 'select r.id, r.suggested_date, r.deadline_date, r.priority, r.reopening, rs.name as status_name, c.name as category_name, p.description, p.creation_date, pr.name as project_name from requeriment r, requeriment_status rs, category c, planning p, project pr where r.category_id=c.id and r.requeriment_status_id = rs.id and r.project_id = pr.id and r.id = p.id and r.id in (?#Requirement ID{ }(1)#)', 0, null, 0, null, 0, '#CLASS_PATH#/WEB-INF/classes/ReqOverview.jasper', '3');
insert into report (id, name, type, report_perspective_id, sql_text, execution_hour, last_execution, project_Id, final_date, data_type, file_name, profile_view) values ('7', 'My Tasks Report', 0, '', 'select u.username, t.name, u.name as fullname, p.id as project_id, p.name as project, c.name as category, sub.task_id, sub.bucket_date, sum(sub.alloc_time) as s from ( select rt.task_id, rt.resource_id, rt.project_id, rta.sequence, rta.alloc_time, rt.actual_date, ADDDATE(rt.actual_date, rta.sequence-1) as bucket_date from resource_task rt, resource_task_alloc rta where rt.task_id = rta.task_id and rt.resource_id = rta.resource_id and rt.project_id = rta.project_id and rta.alloc_time > 0 and rt.actual_date is not null ) as sub, tool_user u, task t, project p, category c where sub.resource_id = u.id and sub.task_id = t.id and sub.project_id = p.id and t.category_id = c.id and sub.bucket_date >= ?#Initial Date{}(2)# and sub.bucket_date <= ?#Final Date{}(2)# and u.id=?#USER_ID# group by p.name, u.username, p.id , u.name, sub.task_id, t.name, c.name, sub.bucket_date order by u.username, sub.bucket_date, p.name, c.name', 0, null, 0, null, 0, '#CLASS_PATH#/WEB-INF/classes/MyTaskReport.jasper', '3');
insert into report (id, name, type, report_perspective_id, sql_text, execution_hour, last_execution, project_Id, final_date, data_type, file_name, profile_view) values ('8', 'Survey Report', 0, '', 'select s.id, s.name, s.description, s.is_anonymous, s.project_id, s.creation_date, s.final_date, s.date_publishing, p.name as project_name, q.content, q.is_mandatory, q.type, q.id as question_id from survey s, project p, survey_question q where s.project_id=p.id and q.survey_id = s.id and s.id = ?#Survey{!select id, name from survey where project_id=?#PROJECT_ID#!}(1)# order by s.id, q.position, q.sub_title', 0, null, 0, null, 0, '#CLASS_PATH#/WEB-INF/classes/SurveyReport.jasper', '2');
insert into report (id, name, type, report_perspective_id, sql_text, execution_hour, last_execution, project_Id, final_date, data_type, file_name, profile_view) values ('9', 'Expense Report', 0, '', 'select e.id, t.name, pr.name as PROJECT_NAME, p.description, p.creation_date, c.id as COST_ID, c.name as COST_NAME, g.name as CATEGORY, c.account_code, ci.due_date, ci.value, at.username as approver, cs.name as STATUS, cs.state_machine_order from expense e, tool_user t, project pr, planning p, cost c, category g, cost_status cs, cost_installment ci LEFT OUTER JOIN tool_user at on (at.id = ci.approver) where e.user_id = t.id and e.project_id = pr.id and e.id = p.id and c.category_id = g.id and c.expense_id = e.id and c.id = ci.cost_id and ci.installment_num=1 and ci.cost_status_id = cs.id and e.id=?#Expense{!select id, id as lbl from expense where user_id in (select id from resource where project_id in (?#PROJECT_DESCENDANT#)) or user_id=?#USER_ID#!}(1)# order by e.id', 0, null, 0, null, 0, '#CLASS_PATH#/WEB-INF/classes/ExpenseReport.jasper', '3');
insert into report (id, name, type, report_perspective_id, sql_text, execution_hour, last_execution, project_Id, final_date, data_type, file_name, profile_view) values ('10', 'Accountability Report', 0, '', 'select p.id as project_id, p.name as project_name, sub.id, sub.name, sub.due_date, sub.item_name, sub.value, sub.is_inv from ( select i.project_id, i.id, i.name, i.due_date, ii.name as item_name, (ii.amount * ii.price) as value, (ii.type in (1, 2)) as is_inv from invoice i, invoice_item ii, invoice_status s where ii.invoice_id = i.id and invoice_status_id = s.id and s.state_machine_order=100 union select c.project_id, c.id, cat.name, i.due_date, c.name, i.value, 0  as is_inv from cost c, cost_installment i, category cat where cat.id = c.category_id and c.id = i.cost_id ) as sub, project p where sub.project_id = p.id and p.id in (?#PROJECT_DESCENDANT#) order by p.id, sub.due_date, sub.is_inv', 0, null, 0, null, 0, '#CLASS_PATH#/WEB-INF/classes/AccountabilityReport.jasper', '2');

insert into project_report (report_id, project_id) values ('2' ,'0');
insert into project_report (report_id, project_id) values ('4' ,'0');
insert into project_report (report_id, project_id) values ('7' ,'0');
insert into project_report (report_id, project_id) values ('8' ,'0');
insert into project_report (report_id, project_id) values ('9' ,'0');
insert into project_report (report_id, project_id) values ('10','0');

/*
insert into resource_capacity
select distinct r.id, r.project_id, EXTRACT(YEAR FROM p.creation_date), 
      EXTRACT(MONTH FROM p.creation_date), EXTRACT(DAY FROM p.creation_date),
      r.capacity_per_day, (r.cost_per_hour * 100)
from resource as r, customer as c, planning p
where r.id = c.id and r.project_id = c.project_id
and c.project_id = p.id
and (c.is_disable is null or c.is_disable=0) 
and r.capacity_per_day is not null;
*/