-- MySQL 8.0.16+ | 03 employee setup
USE siddhesh_sql_practice;

CREATE TABLE departments (
    department_id INT PRIMARY KEY, department_name VARCHAR(30),
    manager_id INT, location_id INT
);
CREATE TABLE jobs (
    job_id VARCHAR(15) PRIMARY KEY, job_title VARCHAR(30) NOT NULL,
    min_salary INT, max_salary INT
);
CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    first_name VARCHAR(20), last_name VARCHAR(20),
    email VARCHAR(40) UNIQUE, phone_number VARCHAR(20), hire_date DATE,
    job_id VARCHAR(20), salary DECIMAL(10,2), commission_pct DECIMAL(5,2),
    manager_id INT, department_id INT,
    FOREIGN KEY (department_id) REFERENCES departments (department_id)
);
INSERT INTO departments VALUES
    (10,'Administration',200,1700),
    (20,'Marketing',201,1800),
    (30,'Purchasing',114,1700),
    (40,'Human Resources',203,2400),
    (50,'Shipping',121,1500),
    (60,'IT',103,1400),
    (70,'Public Relations',204,2700),
    (80,'Sales',145,2500);
INSERT INTO jobs VALUES
    ('AD_PRES','President',20000,40000),
    ('AD_VP','Administration Vice President',15000,30000),
    ('AD_ASST','Administration Assistant',3000,6000),
    ('FI_MGR','Finance Manager',8200,16000),
    ('FI_ACCOUNT','Accountant',4200,9000),
    ('AC_MGR','Accounting Manager',8200,16000),
    ('AC_ACCOUNT','Public Accountant',4200,9000),
    ('SA_MAN','Sales Manager',10000,20000);
-- The primary key prevents a duplicate job ID.
-- INSERT INTO jobs VALUES ('AD_PRES','President',20000,40000);

-- Use sample employee identifiers. Phone numbers are omitted.
INSERT INTO employees VALUES
    (100,'Steven','King','SKING',NULL,'1987-06-17','AD_PRES',24000,0,200,10),
    (101,'Neena','Kochhar','NKOCHHAR',NULL,'1987-06-18','AD_VP',17000,0,200,10),
    (102,'Lex','De Haan','LDEHAAN',NULL,'1987-06-19','AD_VP',17000,0,200,10),
    (103,'Alexander','Hunold','AHUNOLD',NULL,'1987-06-20','IT_PROG',9000,0,103,60),
    (104,'Bruce','Ernst','BERNST',NULL,'1987-06-21','IT_PROG',6000,0,103,60),
    (105,'David','Austin','DAUSTIN',NULL,'1987-06-22','IT_PROG',4800,0,103,60),
    (106,'Valli','Pataballa','VPATABAL',NULL,'1987-06-23','IT_PROG',4800,0,103,60),
    (107,'Diana','Lorentz','DLORENTZ',NULL,'1987-06-24','IT_PROG',4200,0,114,30),
    (108,'Nancy','Greenberg','NGREENBE',NULL,'1987-06-25','SA_MAN',12000,0,145,80),
    (109,'Daniel','Faviet','DFAVIET',NULL,'1987-06-26','SA_MAN',9000,0,145,80);

-- Apply the raise once. Each employee ID in the sample is between 100 and 109.
UPDATE employees SET salary = salary * 1.10 WHERE employee_id BETWEEN 100 AND 109;
UPDATE employees SET email = NULL
WHERE employee_id IN (108,109) AND department_id = 80 AND commission_pct < 0.20;
UPDATE employees SET email = NULL
WHERE employee_id BETWEEN 100 AND 109 AND department_id IN (
    SELECT department_id FROM departments WHERE department_name = 'Purchasing'
);
SELECT employee_id, department_id, email FROM employees WHERE email IS NULL;

-- Multiple NULLs are allowed in a unique column. Display a label when reading it.
UPDATE employees SET email = NULL, commission_pct = 0.10 WHERE employee_id BETWEEN 100 AND 109;
SELECT employee_id, COALESCE(email, 'Not Available') AS email_display, commission_pct
FROM employees ORDER BY employee_id;
