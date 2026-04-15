CREATE SCHEMA IF NOT EXISTS abc;

SELECT CURRENT_USER;

CREATE TABLE abc.site
(
	site_id int NOT NULL,
	site_code char(3) NOT NULL,
	site_name varchar(255) NOT NULL,
	site_description varchar(5000) NOT NULL,
	is_active_flag char(1) NOT NULL CONSTRAINT df_site_is_active_flag DEFAULT 'Y',
	created_by varchar(255) NOT NULL CONSTRAINT df_site_created_by DEFAULT CURRENT_USER,
	created_datetime timestamp(6) NOT NULL CONSTRAINT df_site_created_datetime DEFAULT CURRENT_TIMESTAMP,
	updated_by varchar(255) NOT NULL CONSTRAINT df_site_updated_by DEFAULT CURRENT_USER,
	updated_datetime timestamp(6) NOT NULL CONSTRAINT df_site_updated_datetime DEFAULT CURRENT_TIMESTAMP,
	CONSTRAINT pk_site PRIMARY KEY (site_id)
);

CREATE TABLE abc.manifest
(
	file_name varchar(500) NOT NULL,
	file_hash varchar(50) NOT NULL,
	created_by varchar(255) NOT NULL CONSTRAINT df_manifest_created_by DEFAULT CURRENT_USER,
	created_datetime timestamp(6) NOT NULL CONSTRAINT df_manifest_created_datetime DEFAULT CURRENT_TIMESTAMP,
	updated_by varchar(255) NOT NULL CONSTRAINT df_manifest_updated_by DEFAULT CURRENT_USER,
	updated_datetime timestamp(6) NOT NULL CONSTRAINT df_manifest_updated_datetime DEFAULT CURRENT_TIMESTAMP,
	CONSTRAINT pk_manifest PRIMARY KEY (file_name)
);

CREATE TABLE abc.job_dependency
(
	job_dependency_id int NOT NULL,
	parent_job_id int NOT NULL,
	child_job_id int NOT NULL,
	created_by varchar(255) NOT NULL CONSTRAINT df_job_dependency_created_by DEFAULT CURRENT_USER,
	created_datetime timestamp(6) NOT NULL CONSTRAINT df_job_dependency_created_datetime DEFAULT CURRENT_TIMESTAMP,
	updated_by varchar(255) NOT NULL CONSTRAINT df_job_dependency_updated_by DEFAULT CURRENT_USER,
	updated_datetime timestamp(6) NOT NULL CONSTRAINT df_job_dependency_updated_datetime DEFAULT CURRENT_TIMESTAMP,
	CONSTRAINT pk_job_dependency PRIMARY KEY (job_dependency_id)
);

CREATE TABLE abc.execution_status
(
	execution_status_id int NOT NULL,
	execution_status_name varchar(100) NOT NULL,
	is_final_flag char(1) NOT NULL,
	is_success_flag char(1) NOT NULL,
	is_active_flag char(1) NOT NULL CONSTRAINT df_execution_status_is_active_flag DEFAULT 'Y',
	created_by varchar(255) NOT NULL CONSTRAINT df_execution_status_created_by DEFAULT CURRENT_USER,
	created_datetime timestamp(6) NOT NULL CONSTRAINT df_execution_status_created_datetime DEFAULT CURRENT_TIMESTAMP,
	updated_by varchar(255) NOT NULL CONSTRAINT df_execution_status_updated_by DEFAULT CURRENT_USER,
	updated_datetime timestamp(6) NOT NULL CONSTRAINT df_execution_status_updated_datetime DEFAULT CURRENT_TIMESTAMP,
	CONSTRAINT pk_execution_status PRIMARY KEY (execution_status_id)
);

CREATE TABLE abc.domain
(
	domain_id int NOT NULL,
	domain_name varchar(100) NOT NULL,
	domain_description varchar(5000) NOT NULL,
	is_active_flag char(1) NOT NULL CONSTRAINT df_domain_is_active_flag DEFAULT 'Y',
	created_by varchar(255) NOT NULL CONSTRAINT df_domain_created_by DEFAULT CURRENT_USER,
	created_datetime timestamp(6) NOT NULL CONSTRAINT df_domain__created_datetime DEFAULT CURRENT_TIMESTAMP,
	updated_by varchar(255) NOT NULL CONSTRAINT df_domain__updated_by DEFAULT CURRENT_USER,
	updated_datetime timestamp(6) NOT NULL CONSTRAINT df_domain_updated_datetime DEFAULT CURRENT_TIMESTAMP,
	CONSTRAINT pk_domain PRIMARY KEY (domain_id)
);

CREATE TABLE abc.source_system
(
	source_system_id int NOT NULL,
	source_system_name varchar(100) NOT NULL,
	source_system_description varchar(5000) NOT NULL,
	domain_id int NOT NULL,
	site_id int NOT NULL,
	is_active_flag char(1) NOT NULL CONSTRAINT df_source_system_is_active_flag DEFAULT 'Y',
	created_by varchar(255) NOT NULL CONSTRAINT df_source_system_created_by DEFAULT CURRENT_USER,
	created_datetime timestamp(6) NOT NULL CONSTRAINT df_source_system_created_datetime DEFAULT CURRENT_TIMESTAMP,
	updated_by varchar(255) NOT NULL CONSTRAINT df_source_system_updated_by DEFAULT CURRENT_USER,
	updated_datetime timestamp(6) NOT NULL CONSTRAINT df_source_system_updated_datetime DEFAULT CURRENT_TIMESTAMP,
	CONSTRAINT pk_source_system PRIMARY KEY (source_system_id)
);

CREATE TABLE abc.job
(
	job_id int NOT NULL,
	job_name varchar(255) NOT NULL,
	job_description varchar(5000) NOT NULL,
	tags text NOT NULL CONSTRAINT df_job_tags_empty DEFAULT '[]',
	job_type varchar(100) NOT NULL CONSTRAINT df_job_job_type DEFAULT 'BATCH',
	allow_force_run char(1) NOT NULL CONSTRAINT df_job_allow_force_run DEFAULT 'N',
	max_runs_per_day int NOT NULL CONSTRAINT df_job_max_runs_per_day DEFAULT 1,
	min_runs_per_day int NOT NULL CONSTRAINT df_job_min_runs_per_day DEFAULT 1,
	is_active_flag char(1) NOT NULL CONSTRAINT df_job_is_active_flag DEFAULT 'Y',
	created_by varchar(255) NOT NULL CONSTRAINT df_job_created_by DEFAULT CURRENT_USER,
	created_datetime timestamp(6) NOT NULL CONSTRAINT df_job_created_datetime DEFAULT CURRENT_TIMESTAMP,
	updated_by varchar(255) NOT NULL CONSTRAINT df_job_updated_by DEFAULT CURRENT_USER,
	updated_datetime timestamp(6) NOT NULL CONSTRAINT df_job_updated_datetime DEFAULT CURRENT_TIMESTAMP,
	CONSTRAINT pk_job PRIMARY KEY (job_id)
);

CREATE TABLE abc.edw_batch_control
(
	business_date date NOT NULL,
	execution_status_id int NOT NULL,
	created_by varchar(255) NOT NULL CONSTRAINT df_batch_created_by DEFAULT CURRENT_USER,
	created_datetime timestamp(6) NOT NULL CONSTRAINT df_batch_created_datetime DEFAULT CURRENT_TIMESTAMP,
	updated_by varchar(255) NOT NULL CONSTRAINT df_batch_updated_by DEFAULT CURRENT_USER,
	updated_datetime timestamp(6) NOT NULL CONSTRAINT df_batch_updated_datetime DEFAULT CURRENT_TIMESTAMP,
	CONSTRAINT pk_edw_batch_control PRIMARY KEY (business_date)
);

CREATE TABLE abc.task
(
	task_id int NOT NULL,
	job_id int NOT NULL,
	task_name varchar(255) NOT NULL,
	task_description varchar(5000) NOT NULL,
	task_load_type varchar(100) NOT NULL CONSTRAINT df_task_task_load_type DEFAULT 'INCREMENTAL',
	task_group int NOT NULL CONSTRAINT df_task_task_group DEFAULT -1,
	task_sequence int NOT NULL CONSTRAINT df_task_task_sequence DEFAULT -1,
	allow_force_completion char(1) NOT NULL CONSTRAINT df_task_allow_force_completion DEFAULT 'Y',
	execution_platform varchar(50) NOT NULL CONSTRAINT df_task_execution_platform DEFAULT 'NA',
	is_active_flag char(1) NOT NULL CONSTRAINT df_task_is_active_flag DEFAULT 'Y',
	created_by varchar(255) NOT NULL CONSTRAINT df_task_created_by DEFAULT CURRENT_USER,
	created_datetime timestamp(6) NOT NULL CONSTRAINT df_task_created_datetime DEFAULT CURRENT_TIMESTAMP,
	updated_by varchar(255) NOT NULL CONSTRAINT df_task_updated_by DEFAULT CURRENT_USER,
	updated_datetime timestamp(6) NOT NULL CONSTRAINT df_task_updated_datetime DEFAULT CURRENT_TIMESTAMP,
	CONSTRAINT pk_task PRIMARY KEY (task_id)
);

CREATE TABLE abc.job_source_system
(
	job_source_system_id int NOT NULL,
	job_id int NOT NULL,
	source_system_id int NOT NULL,
	created_by varchar(255) NOT NULL CONSTRAINT df_job_source_system_created_by DEFAULT CURRENT_USER,
	created_datetime timestamp(6) NOT NULL CONSTRAINT df_job_source_system_created_datetime DEFAULT CURRENT_TIMESTAMP,
	updated_by varchar(255) NOT NULL CONSTRAINT df_job_source_system_updated_by DEFAULT CURRENT_USER,
	updated_datetime timestamp(6) NOT NULL CONSTRAINT df_job_source_system_updated_datetime DEFAULT CURRENT_TIMESTAMP,
	CONSTRAINT pk_job_source_system PRIMARY KEY (job_source_system_id)
);

CREATE TABLE abc.job_run_log
(
	job_run_id bigint NOT NULL,
	job_id int NOT NULL,
	execution_date date NOT NULL,
	business_date date NOT NULL,
	job_run_source varchar(255) NOT NULL,
	external_run_id varchar(255) NOT NULL,
	execution_status_id int NOT NULL,
	created_by varchar(255) NOT NULL CONSTRAINT df_job_run_log_created_by DEFAULT CURRENT_USER,
	created_datetime timestamp(6) NOT NULL CONSTRAINT df_job_run_log_created_datetime DEFAULT CURRENT_TIMESTAMP,
	updated_by varchar(255) NOT NULL CONSTRAINT df_job_run_log_updated_by DEFAULT CURRENT_USER,
	updated_datetime timestamp(6) NOT NULL CONSTRAINT df_job_run_log_updated_datetime DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE abc.job_config
(
	job_config_id int NOT NULL,
	job_id int NOT NULL,
	config_key varchar(100) NOT NULL,
	config_value text NOT NULL,
	is_active_flag char(1) NOT NULL CONSTRAINT df_job_config_is_active_flag DEFAULT 'Y',
	created_by varchar(255) NOT NULL CONSTRAINT df_job_config_created_by DEFAULT CURRENT_USER,
	created_datetime timestamp(6) NOT NULL CONSTRAINT df_job_config_created_datetime DEFAULT CURRENT_TIMESTAMP,
	updated_by varchar(255) NULL CONSTRAINT df_job_config_updated_by DEFAULT CURRENT_USER,
	updated_datetime timestamp(6) NOT NULL CONSTRAINT df_job_config_updated_datetime DEFAULT CURRENT_TIMESTAMP,
	CONSTRAINT pk_job_config PRIMARY KEY (job_config_id)
);

CREATE TABLE abc.task_table_watermark
(
	task_table_watermark_id bigint NOT NULL,
	target_schema_name varchar(50) NOT NULL,
	target_table_name varchar(50) NOT NULL,
	task_id int NOT NULL,
	watermark_field_name varchar(100) NOT NULL,
	watermark_from_value varchar(255) NOT NULL,
	watermark_to_value varchar(255) NOT NULL,
	extras text NULL,
	task_run_id int NOT NULL,
	created_by varchar(255) NOT NULL CONSTRAINT df_task_table_watermark_created_by DEFAULT CURRENT_USER,
	created_datetime timestamp(6) NOT NULL CONSTRAINT df_task_table_watermark_created_datetime DEFAULT CURRENT_TIMESTAMP,
	updated_by varchar(255) NOT NULL CONSTRAINT df_task_table_watermark_updated_by DEFAULT CURRENT_USER,
	updated_datetime timestamp(6) NOT NULL CONSTRAINT df_task_table_watermark_updated_datetime DEFAULT CURRENT_TIMESTAMP,
	CONSTRAINT pk_task_table_watermark PRIMARY KEY (task_table_watermark_id)
);

CREATE TABLE abc.task_run_log
(
	task_run_id bigint NOT NULL,
	task_id int NOT NULL,
	job_id int NOT NULL,
	job_run_id int NOT NULL,
	try_number int NOT NULL,
	execution_status_id int NOT NULL,
	task_input_log text NULL,
	task_output_log text NULL,
	error_message text NULL,
	created_by varchar(255) NOT NULL CONSTRAINT df_task_run_log_created_by DEFAULT CURRENT_USER,
	created_datetime timestamp(6) NOT NULL CONSTRAINT df_task_run_log_created_datetime DEFAULT CURRENT_TIMESTAMP,
	updated_by varchar(255) NOT NULL CONSTRAINT df_task_run_log_updated_by DEFAULT CURRENT_USER,
	updated_datetime timestamp(6) NOT NULL CONSTRAINT df_task_run_log_updated_datetime DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE abc.task_config
(
	task_config_id int NOT NULL,
	task_id int NOT NULL,
	config_key varchar(100) NOT NULL,
	config_value text NOT NULL,
	is_active_flag char(1) NOT NULL CONSTRAINT df_task_config_is_active_flag DEFAULT 'Y',
	created_by varchar(255) NOT NULL CONSTRAINT df_task_config_created_by DEFAULT CURRENT_USER,
	created_datetime timestamp(6) NOT NULL CONSTRAINT df_task_config_created_datetime DEFAULT CURRENT_TIMESTAMP,
	updated_by varchar(255) NOT NULL CONSTRAINT df_task_config_updated_by DEFAULT CURRENT_USER,
	updated_datetime timestamp(6) NOT NULL CONSTRAINT df_task_config_updated_datetime DEFAULT CURRENT_TIMESTAMP,
	CONSTRAINT pk_task_config PRIMARY KEY (task_config_id)
);

DROP SEQUENCE IF EXISTS abc.seq_job_run_log;
CREATE SEQUENCE abc.seq_job_run_log AS bigint START WITH 1 INCREMENT BY 1;

DROP SEQUENCE IF EXISTS abc.seq_task_run_log;
CREATE SEQUENCE abc.seq_task_run_log AS bigint START WITH 1 INCREMENT BY 1;

DROP SEQUENCE IF EXISTS abc.seq_task_table_watermark;
CREATE SEQUENCE abc.seq_task_table_watermark AS bigint START WITH 1 INCREMENT BY 1;
