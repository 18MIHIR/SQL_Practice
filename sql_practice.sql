-- =====================================================
-- SQL Practice: Company Database (MySQL)
-- Topics: DDL, DML, JOINs, GROUP BY/HAVING, subqueries,
--         CTEs, window functions, views, indexes
-- =====================================================

DROP DATABASE IF EXISTS company_practice;
CREATE DATABASE company_practice;
USE company_practice;

-- ---------- 1. SCHEMA (DDL) ----------
CREATE TABLE departments (
    dept_id   INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL UNIQUE,
    location  VARCHAR(50)
);

CREATE TABLE employees (
    emp_id    INT PRIMARY KEY,
    emp_name  VARCHAR(60) NOT NULL,
    dept_id   INT,
    manager_id INT,
    salary    DECIMAL(10,2) CHECK (salary > 0),
    hire_date DATE NOT NULL,
    FOREIGN KEY (dept_id)    REFERENCES departments(dept_id),
    FOREIGN KEY (manager_id) REFERENCES employees(emp_id)
);

CREATE TABLE projects (
    project_id   INT PRIMARY KEY,
    project_name VARCHAR(80) NOT NULL,
    dept_id      INT,
    status       VARCHAR(20) DEFAULT 'Ongoing',
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

CREATE TABLE assignments (
    emp_id     INT,
    project_id INT,
    hours      INT,
    PRIMARY KEY (emp_id, project_id),
    FOREIGN KEY (emp_id)     REFERENCES employees(emp_id),
    FOREIGN KEY (project_id) REFERENCES projects(project_id)
);

-- ---------- 2. SAMPLE DATA (DML) ----------
INSERT INTO departments VALUES
(1,'Engineering','Bhopal'),(2,'HR','Indore'),
(3,'Finance','Pune'),(4,'Support','Bhopal');

INSERT INTO employees VALUES
(101,'Aarav Sharma',1,NULL,95000,'2019-03-15'),
(102,'Riya Verma',1,101,72000,'2021-07-01'),
(103,'Kunal Patel',1,101,68000,'2022-01-10'),
(104,'Neha Singh',2,NULL,60000,'2020-05-20'),
(105,'Rahul Jain',2,104,45000,'2023-02-14'),
(106,'Pooja Mehta',3,NULL,80000,'2018-11-30'),
(107,'Sameer Khan',3,106,52000,'2022-09-05'),
(108,'Isha Gupta',1,102,55000,'2024-06-18'),
(109,'Vikram Rao',NULL,NULL,40000,'2024-08-01');

INSERT INTO projects VALUES
(1,'Website Revamp',1,'Ongoing'),
(2,'Payroll Automation',3,'Completed'),
(3,'Hiring Portal',2,'Ongoing'),
(4,'Mobile App',1,'Planned');

INSERT INTO assignments VALUES
(101,1,120),(102,1,200),(103,1,150),(108,1,80),
(102,4,60),(106,2,90),(107,2,140),(104,3,70),(105,3,110);

-- ---------- 3. BASIC QUERIES ----------
-- Q1: Employees earning more than 60000, highest first
SELECT emp_name, salary
FROM employees
WHERE salary > 60000
ORDER BY salary DESC;

-- Q2: Employees hired after 1 Jan 2022
SELECT emp_name, hire_date
FROM employees
WHERE hire_date > '2022-01-01'
ORDER BY hire_date;

-- ---------- 4. JOINS ----------
-- Q3: Employee with department name (INNER JOIN)
SELECT e.emp_name, d.dept_name
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id;

-- Q4: All employees, including those with no department (LEFT JOIN)
SELECT e.emp_name, COALESCE(d.dept_name, 'Unassigned') AS department
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id;

-- Q5: Departments with no employees (anti-join)
SELECT d.dept_name
FROM departments d
LEFT JOIN employees e ON e.dept_id = d.dept_id
WHERE e.emp_id IS NULL;

-- Q6: Employee and their manager (self join)
SELECT e.emp_name AS employee, m.emp_name AS manager
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.emp_id;

-- ---------- 5. AGGREGATION ----------
-- Q7: Headcount and average salary per department
SELECT d.dept_name,
       COUNT(e.emp_id)         AS headcount,
       ROUND(AVG(e.salary), 2) AS avg_salary
FROM departments d
LEFT JOIN employees e ON e.dept_id = d.dept_id
GROUP BY d.dept_name;

-- Q8: Departments whose average salary is above 60000 (HAVING)
SELECT d.dept_name, ROUND(AVG(e.salary), 2) AS avg_salary
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
GROUP BY d.dept_name
HAVING AVG(e.salary) > 60000;

-- Q9: Total hours worked per project
SELECT p.project_name, SUM(a.hours) AS total_hours
FROM projects p
JOIN assignments a ON a.project_id = p.project_id
GROUP BY p.project_name
ORDER BY total_hours DESC;

-- ---------- 6. SUBQUERIES ----------
-- Q10: Employees earning above the company average
SELECT emp_name, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);

-- Q11: Second highest salary
SELECT MAX(salary) AS second_highest
FROM employees
WHERE salary < (SELECT MAX(salary) FROM employees);

-- Q12: Employees not assigned to any project
SELECT emp_name
FROM employees
WHERE emp_id NOT IN (SELECT emp_id FROM assignments);

-- ---------- 7. CTE + WINDOW FUNCTIONS ----------
-- Q13: Top earner in each department
WITH ranked AS (
    SELECT e.emp_name, d.dept_name, e.salary,
           RANK() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC) AS rnk
    FROM employees e
    JOIN departments d ON e.dept_id = d.dept_id
)
SELECT dept_name, emp_name, salary
FROM ranked
WHERE rnk = 1;

-- Q14: Running total of salary by hire date
SELECT emp_name, hire_date, salary,
       SUM(salary) OVER (ORDER BY hire_date) AS running_total
FROM employees;

-- ---------- 8. CASE ----------
-- Q15: Salary bands
SELECT emp_name, salary,
       CASE
           WHEN salary >= 80000 THEN 'High'
           WHEN salary >= 55000 THEN 'Medium'
           ELSE 'Low'
       END AS salary_band
FROM employees;

-- ---------- 9. VIEW + INDEX ----------
CREATE VIEW project_workload AS
SELECT e.emp_name, p.project_name, a.hours
FROM assignments a
JOIN employees e ON e.emp_id = a.emp_id
JOIN projects  p ON p.project_id = a.project_id;

SELECT * FROM project_workload WHERE hours > 100;

CREATE INDEX idx_emp_dept ON employees(dept_id);

-- ---------- 10. UPDATE / DELETE ----------
-- Q16: 10% raise for Engineering
UPDATE employees
SET salary = salary * 1.10
WHERE dept_id = (SELECT dept_id FROM departments WHERE dept_name = 'Engineering');

-- Q17: Remove employees with no department
DELETE FROM employees WHERE dept_id IS NULL;
