-- MySQL 8.0.16+ | 01 schema basics
-- Run once on a local practice server. Stop if this database already exists.
CREATE DATABASE siddhesh_sql_practice CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE siddhesh_sql_practice;
SHOW DATABASES;

CREATE TABLE countries (
    country_id INT,
    country_name VARCHAR(20),
    region_id INT
);
ALTER TABLE countries ADD UNIQUE (country_id);
DESCRIBE countries;

-- Keep the two job definitions separate so both can be inspected.
CREATE TABLE jobs_checked (
    job_id INT PRIMARY KEY,
    job_title VARCHAR(20) NOT NULL,
    min_salary DECIMAL(8,2),
    max_salary DECIMAL(8,2) CHECK (max_salary <= 25000)
);
DESCRIBE jobs_checked;

CREATE TABLE job_history (
    employee_id INT, start_date DATE, end_date DATE,
    job_id INT, department_id INT
);
DESCRIBE job_history;

CREATE TABLE jobs_defaults (
    job_id INT, job_title VARCHAR(20) DEFAULT '',
    min_salary DECIMAL(8,2) DEFAULT 8000, max_salary DECIMAL(8,2) DEFAULT NULL
);
INSERT INTO jobs_defaults (job_id) VALUES (1);
SELECT * FROM jobs_defaults;

-- The pair of IDs identifies a department and its manager.
CREATE TABLE department_demo (
    department_id INT DEFAULT 0,
    department_name VARCHAR(30) NOT NULL,
    manager_id INT DEFAULT 0,
    location_id INT,
    PRIMARY KEY (department_id, manager_id)
);
CREATE TABLE employee_demo (
    employee_id INT PRIMARY KEY,
    first_name VARCHAR(20), last_name VARCHAR(20), email VARCHAR(30),
    phone_number VARCHAR(20), hire_date DATE, job_id INT,
    salary DECIMAL(8,2), commission DECIMAL(5,2),
    manager_id INT, department_id INT,
    FOREIGN KEY (department_id, manager_id)
        REFERENCES department_demo (department_id, manager_id)
);
DESCRIBE department_demo;
DESCRIBE employee_demo;
