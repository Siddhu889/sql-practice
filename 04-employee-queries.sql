-- MySQL 8.0.16+ | 04 employee queries
USE siddhesh_sql_practice;

-- 01  Name columns with aliases
SELECT
  first_name AS `first name`,
  last_name AS `last name`
FROM employees;

-- 02  Departments represented in the employee table
SELECT DISTINCT
  department_id
FROM employees;

-- 03  Sort by first name in reverse order
SELECT
  *
FROM employees
ORDER BY
  first_name DESC;

-- 04  Calculate a 15% provident fund contribution
SELECT
  first_name,
  last_name,
  salary,
  (
    salary * 0.15
  ) AS pf
FROM employees;

-- 05  Order employees by salary
SELECT
  employee_id,
  first_name,
  last_name,
  salary
FROM employees
ORDER BY
  salary,
  employee_id;

-- 06  Total payroll
SELECT
  SUM(salary) AS `total salaries payable`
FROM employees;

-- 07  Salary range
SELECT
  MAX(salary) AS `maximum salary`,
  MIN(salary) AS `minimum salary`
FROM employees;

-- 08  Average salary and staff count
SELECT
  AVG(salary) AS `average salary`,
  COUNT(*) AS `total employees`
FROM employees;

-- 09  Number of employees
SELECT
  COUNT(*) AS `total employees`
FROM employees;

-- 10  Distinct jobs held by employees
SELECT
  COUNT(DISTINCT job_id) AS `total no. of jobs`
FROM employees;

-- 11  First ten employees by ID
SELECT
  *
FROM employees
ORDER BY
  employee_id
LIMIT 10;

-- 12  Salaries outside the specified range
SELECT
  first_name,
  last_name,
  salary
FROM employees
WHERE
  salary NOT BETWEEN 10000 AND 15000;

-- 13  Employees in departments 30 or 100
SELECT
  first_name,
  last_name,
  department_id
FROM employees
WHERE
  department_id IN (30, 100)
ORDER BY
  department_id;

-- 14  Combine department and salary filters
SELECT
  first_name,
  last_name,
  salary
FROM employees
WHERE
  (
    salary NOT BETWEEN 10000 AND 15000
  ) AND (
    department_id IN (30, 100)
  );

-- 15  Employees hired in 1987
SELECT
  first_name,
  last_name,
  hire_date
FROM employees
WHERE
  YEAR(hire_date) = 1987;

-- 16  First names containing both b and c
SELECT
  first_name
FROM employees
WHERE
  (
    first_name LIKE '%b%'
  ) AND (
    first_name LIKE '%c%'
  );

-- 17  Filter by job and exclude specified salaries
SELECT
  last_name,
  job_id,
  salary
FROM employees
WHERE
  (
    job_id IN ('IT_PROG', 'SH_CLERK')
  ) AND (
    salary NOT IN (4500, 10000, 15000)
  );

-- 18  Six-character surnames
SELECT
  last_name
FROM employees
WHERE
  CHAR_LENGTH(last_name) = 6;

-- 19  Surnames with e in the third position
SELECT
  last_name
FROM employees
WHERE
  last_name LIKE '__e%';

-- 20  List distinct job codes
SELECT DISTINCT
  job_id
FROM employees;

-- 21  Find employees by surname
SELECT
  *
FROM employees
WHERE
  last_name IN ('BLAKE', 'SCOTT', 'KING', 'FORD');
