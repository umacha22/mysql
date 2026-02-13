-- Database actions
CREATE DATABASE myDB;
DROP DATABASE myDB;
USE myDB;
ALTER DATABASE myDB READ ONLY = 1;
-- Creating tables/rows
CREATE TABLE employees (
    id INT,
    first_name VARCHAR(15),
    last_name VARCHAR(15),
    joy_score DECIMAL(5, 2)
);
SELECT * from employees;
RENAME TABLE employees TO staff;
DROP TABLE employees;
ALTER TABLE employees ADD COLUMN department VARCHAR(20);
AlTER TABLE employees RENAME COLUMN joy_score TO happiness_score;
ALTER TABLE employees MODIFY COLUMN happiness_score DECIMAL(6, 2);
-- reorder columns
ALTER TABLE employees MODIFY COLUMN department VARCHAR(20) AFTER last_name;
ALTER TABLE employees MODIFY COLUMN department VARCHAR(20) FIRST;

ALTER TABLE employees DROP COLUMN department;

INSERT INTO employees VALUES (1, 'John', 'Doe', 8.5);
INSERT INTO employees VALUES 
(1, 'John', 'Doe', 8.5), 
(2, 'Jane', 'Smith', 9.0),
 (3, 'Emily', 'Johnson', 7.5);

 INSERT INTO employees (id, happiness_score) VALUES (4, 6.0);



SELECT first_name, last_name FROM employees WHERE happiness_score > 8.0;

SELECT * from employees WHERE last_name IS NULL;
SELECT * from employees WHERE last_name IS NOT NULL;

-- updating table
UPDATE employees SET happiness_score = 9.5 WHERE id = 1;
UPDATE employees SET happiness_score = 9.0, first_name = 'Janet' WHERE id = 2;

-- to target all roads
UPDATE employees SET happiness_score = 10.0;

DELETE FROM employees WHERE id = 3;
-- deletes all rows
DELETE FROM employees;

SET AUTOCOMMIT = OFF;
-- create save point
COMMIT

-- queries later
ROLLBACK; 

INSERT INTO test VALUES (CURRENT_DATE(), CURRENT_TIME(), NOW());

CREATE TABLE products (
    id INT,
    product_name VARCHAR(30) UNIQUE, -- unique constraint
    price DECIMAL(4, 2)
)

ALTER TABLE products ADD CONSTRAINT price_check CHECK (price > 0); -- check constraint
ALTER TABLE products ADD CONSTRAINT UNIQUE(id); -- check constraint

ALTER TABLE products ADD COLUMN category VARCHAR(20) NOT NULL;
ALTER TABLE products MODIFY COLUMN category VARCHAR(20) NOT NULL;

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    product_id INT,
    quantity INT CONSTRAINT quantity_check CHECK (quantity > 0),
    price DECIMAL(6, 2),
);

ALTER TABLE orders ADD CONSTRAINT check_price CHECK (price > 0);

ALTER TABLE orders DROP CHECK check_price;

CREATE TABLE customers (
    customer_id INT,
    name VARCHAR(50),
    price DECIMAL(6, 2) DEFAULT 0.00
)

ALTER TABLE customers ALTER price SET DEFAULT 10.00;

CREATE TABLE users (
    id INT PRIMARY KEY,
)

ALTER TABLE users ADD CONSTRAINT PRIMARY KEY (id);

CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50)
)

INSERT INTO users (name) VALUES ('Bob');

CREATE TABLE projects (
    project_id INT PRIMARY KEY AUTO_INCREMENT,
    project_name VARCHAR(50) NOT NULL,
    projectLeadId INT,
    FOREIGN KEY (projectLeadId) REFERENCES employees(id)
)


ALTER TABLE projects ADD CONSTRAINT fk_project_lead FOREIGN KEY (projectLeadId) REFERENCES employees(id);

ALTER TABLE projects DROP FOREIGN KEY fk_project_lead;

-- joins will combine rows with columns from two or more tables based on a related column between them
SELECT * FROM transactions INNER_JOIN customers ON transactions.customer_id = customers.customer_id;
-- left join will pull in all data on the left table which is transactions and only matching data from customers
SELECT * FROM transactions LEFT JOIN customers ON transactions.customer_id = customers.customer_id;
-- right join will pull in all data on the right table which is customers and only matching data from transactions
SELECT * FROM transactions RIGHT JOIN customers ON transactions.customer_id = customers.customer_id;

SELECT COUNT(amount) AS count from transactions
SELECT COUNT(amount) AS "todays count" from transactions

select MAX(price) AS max_price from products;

SELECT CONCAT(first_name, ' ', last_name) AS full_name FROM employees;


SELECT * FROM employees WHERE first_name LIKE 'a%' OR last_name LIKE 'a%'; 

SELECT * FROM employees WHERE NOT LENGTH(first_name) > 5; -- length of first name greater than 5

SELECT * FROM employees WHERE hire_date between '2020-01-01' AND '2020-12-31';

SELECT * FROM employees WHERE first_name IN ('John', 'Jane', 'Emily');

SELECT * FROM employees WHERE first_name LIKE "s%"; -- first name starts with s
SELECT * FROM employees WHERE first_name LIKE "%s"; -- first name ends with s

SELECT * FROM employees WHERE first_name LIKE "_ob"; -- one random character
SELECT * FROM employees WHERE first_name LIKE "b__"; -- first name starts with b and has 3 characters

SELECT * FROM employees ORDER_BY last_name ASC; -- order by last name in ascending order
SELECT * FROM employees ORDER_BY last_name DESC; -- order by last name in descending order

SELECT * FROM employees ORDER_BY last_name DESC, id DESC; -- order by last name in descending order

SELECT * FROM customers LIMIT 4;
SELECT * FROM customers ORDER_BY first_name LIMIT 4;

-- so if we have two rows this will return the second row
SELECT * FROM customers ORDER_BY first_name LIMIT 1, 1; -- offset of 1 and limit of 1 will return the second row in the result set
SELECT * FROM customers ORDER_BY first_name LIMIT 5, 1; -- offset of 5 and limit of 1 will return the second row in the result set

-- union combines the resylts of two or more SELECT statements into a single result set. 
-- The columns must be in the same order and have compatible data types. needs same # of columns
-- The UNION operator removes duplicate rows from the result set. If you want to include duplicates,
--  you can use UNION ALL instead.
SELECT first_name, last_name FROM employees
UNION
SELECT first_name, last_name FROM customers;

-- views are virtual tables
-- views are up to date with the underlying tables, so if you update the employees table the employee_view will reflect those changes
CREATE VIEW employee_view AS
SELECT first_name, last_name, happiness_score FROM employees;

-- indexes are used to find the values within a specific column more quickly
-- the longer the column the more expensive itis, updates take more time, select takes less time

SHOW INDEXES FROM employees;

CREATE INDEX idx_last_name ON employees(last_name);
-- multi-column index
CREATE INDEX idx_last_name_first_name ON employees(last_name, first_name);

ALTER TABLE employees ADD INDEX idx_happiness_score (happiness_score);
ALTER TABLE employees DROP INDEX idx_happiness_score;

-- subqueries to perform operations on the results of another query
SELECT first_name, last_name, (SELECT AVG(happiness_score) FROM employees) AS avg_happiness_score FROM employees;

SELECT first_name FROM employees where id NOT IN (SELECT id FROM employees WHERE happiness_score < 8.0);
-- aggregate all rows by a specific column often used for aggregate functions like SUM, COUNT, AVG, MAX, MIN
SELECT SUM(amount), order_date FROM transactions GROUP BY order_date;

-- to group by with a condition we can use HAVING
SELECT order_date, SUM(amount) AS total_amount FROM transactions GROUP BY order_date HAVING total_amount > 1000;

-- look into rollup

ON DELETE CASCADE; -- if we delete an employee that is a project lead, we want to delete the project as well
ON DELETE SET NULL; -- if we delete an employee that is a project lead, we want to set the project lead id to null

CREATE TABLE departments (
    department_id INT PRIMARY KEY AUTO_INCREMENT,
    department_name VARCHAR(50) NOT NULL,
    leadId INT,
    FOREIGN KEY (leadId) REFERENCES employees(id) ON DELETE SET NULL
);

-- procedures are like functions of sql code

DELIMITER $$
CREATE PROCEDURE get_count()
BEGIN
    SELECT COUNT(*) AS employee_count FROM employees;
END $$
DELIMITER ;

CALL get_count();
DROP PROCEDURE get_count;

DELIMITER $$
CREATE PROCEDURE get_employee_by_id(IN emp_id INT)
BEGIN
    SELECT * FROM employees WHERE id = emp_id;
END $$
DELIMITER ;

CALL get_employee_by_id(1);

-- trigger when an event occurs on a table, we can execute some sql code

CREATE TRIGGER update_happiness_score BEFORE UPDATE ON employees
FOR EACH ROW
SET NEW.salary = NEW.salary + (NEW.happiness_score * 100);