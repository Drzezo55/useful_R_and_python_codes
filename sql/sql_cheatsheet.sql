-- =============================================================================
-- SQL cheat sheet - the queries I use most for data analysis
-- Written in standard SQL; works in PostgreSQL, SQLite, MySQL and DuckDB
-- unless a note says otherwise.
-- =============================================================================
--
-- Order you WRITE a query:      Order the database RUNS it:
--   SELECT                        1. FROM / JOIN
--   FROM                          2. WHERE
--   JOIN ... ON                   3. GROUP BY
--   WHERE                         4. HAVING
--   GROUP BY                      5. SELECT  (aliases are created here)
--   HAVING                        6. ORDER BY
--   ORDER BY                      7. LIMIT
--   LIMIT
-- => that's why you can't use a SELECT alias inside WHERE, but you can in ORDER BY.
--
-- dplyr / pandas equivalents:
--   WHERE     ~ filter()     / df[df.x > 1]
--   SELECT    ~ select()     / df[["a", "b"]]
--   ORDER BY  ~ arrange()    / df.sort_values()
--   GROUP BY  ~ group_by()   / df.groupby()
--   JOIN      ~ left_join()  / pd.merge()


-- -----------------------------------------------------------------------------
-- 1. Create tables and insert data (example tables used below)
-- -----------------------------------------------------------------------------
CREATE TABLE customers (
    customer_id  INTEGER PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    city         VARCHAR(50),
    signup_date  DATE
);

CREATE TABLE orders (
    order_id     INTEGER PRIMARY KEY,
    customer_id  INTEGER REFERENCES customers(customer_id),  -- foreign key
    order_date   DATE,
    amount       DECIMAL(10, 2)
);

INSERT INTO customers (customer_id, name, city, signup_date) VALUES
    (1, 'Ali',    'Cairo',      '2024-01-15'),
    (2, 'Sara',   'Alexandria', '2024-02-20'),
    (3, 'Omar',   'Cairo',      '2024-03-05'),
    (4, 'Mona',   NULL,         '2024-04-10');

INSERT INTO orders (order_id, customer_id, order_date, amount) VALUES
    (101, 1, '2024-02-01', 250.00),
    (102, 1, '2024-03-15', 100.00),
    (103, 2, '2024-03-20', 400.00),
    (104, 3, '2024-04-01',  75.50);


-- -----------------------------------------------------------------------------
-- 2. SELECT basics
-- -----------------------------------------------------------------------------
SELECT * FROM customers;                         -- all columns (avoid in production)
SELECT name, city FROM customers;                -- chosen columns
SELECT DISTINCT city FROM customers;             -- unique values
SELECT name AS customer_name FROM customers;     -- column alias
SELECT * FROM orders ORDER BY amount DESC;       -- sort (ASC is the default)
SELECT * FROM orders ORDER BY amount DESC LIMIT 3;   -- top 3
-- SQL Server uses: SELECT TOP 3 * FROM orders ...


-- -----------------------------------------------------------------------------
-- 3. WHERE - filter rows
-- -----------------------------------------------------------------------------
SELECT * FROM orders WHERE amount > 100;
SELECT * FROM orders WHERE amount BETWEEN 100 AND 300;           -- inclusive
SELECT * FROM customers WHERE city IN ('Cairo', 'Giza');
SELECT * FROM customers WHERE name LIKE 'S%';     -- % = any characters, _ = one character
SELECT * FROM customers WHERE city IS NULL;       -- NEVER "= NULL" (it is always unknown)
SELECT * FROM customers WHERE city IS NOT NULL;
SELECT * FROM orders
WHERE amount > 50 AND (customer_id = 1 OR customer_id = 2);      -- use brackets with OR


-- -----------------------------------------------------------------------------
-- 4. Aggregates, GROUP BY and HAVING
-- -----------------------------------------------------------------------------
SELECT COUNT(*)            AS n_orders,      -- counts rows
       COUNT(DISTINCT customer_id) AS n_customers,
       SUM(amount)         AS total,
       AVG(amount)         AS average,
       MIN(amount)         AS smallest,
       MAX(amount)         AS largest
FROM orders;
-- NOTE: COUNT(column) skips NULLs, COUNT(*) does not.

-- One row per customer
SELECT customer_id, COUNT(*) AS n_orders, SUM(amount) AS total
FROM orders
GROUP BY customer_id;

-- HAVING filters AFTER grouping (WHERE filters BEFORE)
SELECT customer_id, SUM(amount) AS total
FROM orders
GROUP BY customer_id
HAVING SUM(amount) > 200;


-- -----------------------------------------------------------------------------
-- 5. JOINs
-- -----------------------------------------------------------------------------
-- INNER JOIN: only rows with a match in both tables
SELECT c.name, o.order_id, o.amount
FROM customers AS c
INNER JOIN orders AS o ON c.customer_id = o.customer_id;

-- LEFT JOIN: all customers, even those without orders (their order columns are NULL)
SELECT c.name, o.order_id, o.amount
FROM customers AS c
LEFT JOIN orders AS o ON c.customer_id = o.customer_id;

-- Customers who have NEVER ordered (anti-join)
SELECT c.name
FROM customers AS c
LEFT JOIN orders AS o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- Total spent per customer, including 0 for no orders
SELECT c.name, COALESCE(SUM(o.amount), 0) AS total_spent
FROM customers AS c
LEFT JOIN orders AS o ON c.customer_id = o.customer_id
GROUP BY c.name
ORDER BY total_spent DESC;

-- Other joins: RIGHT JOIN, FULL OUTER JOIN (not in older SQLite/MySQL), CROSS JOIN


-- -----------------------------------------------------------------------------
-- 6. CASE WHEN - if/else inside a query
-- -----------------------------------------------------------------------------
SELECT order_id,
       amount,
       CASE
           WHEN amount >= 300 THEN 'large'
           WHEN amount >= 100 THEN 'medium'
           ELSE 'small'
       END AS order_size
FROM orders;

-- Conditional counting
SELECT COUNT(CASE WHEN amount >= 100 THEN 1 END) AS big_orders,
       SUM(CASE WHEN amount <  100 THEN amount ELSE 0 END) AS small_total
FROM orders;


-- -----------------------------------------------------------------------------
-- 7. Subqueries and CTEs (WITH)
-- -----------------------------------------------------------------------------
-- Subquery: orders above the average amount
SELECT * FROM orders
WHERE amount > (SELECT AVG(amount) FROM orders);

-- Customers who placed at least one order
SELECT name FROM customers
WHERE customer_id IN (SELECT customer_id FROM orders);

-- CTE: name a temporary result -> much easier to read than nested subqueries
WITH customer_totals AS (
    SELECT customer_id, SUM(amount) AS total
    FROM orders
    GROUP BY customer_id
)
SELECT c.name, t.total
FROM customer_totals AS t
JOIN customers AS c ON c.customer_id = t.customer_id
WHERE t.total > 100;


-- -----------------------------------------------------------------------------
-- 8. Window functions - calculations across rows WITHOUT collapsing them
-- -----------------------------------------------------------------------------
-- PARTITION BY ~ group_by, but every row is kept
SELECT order_id,
       customer_id,
       amount,
       SUM(amount)  OVER (PARTITION BY customer_id)                      AS customer_total,
       ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date)  AS order_number,
       RANK()       OVER (ORDER BY amount DESC)                          AS amount_rank,
       SUM(amount)  OVER (ORDER BY order_date)                           AS running_total,
       LAG(amount)  OVER (PARTITION BY customer_id ORDER BY order_date)  AS previous_amount
FROM orders;

-- Latest order per customer (classic "top-1 per group")
WITH ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date DESC) AS rn
    FROM orders
)
SELECT * FROM ranked WHERE rn = 1;
-- ROW_NUMBER: 1,2,3,4   RANK: 1,2,2,4   DENSE_RANK: 1,2,2,3


-- -----------------------------------------------------------------------------
-- 9. Useful functions (names differ a bit between databases)
-- -----------------------------------------------------------------------------
SELECT UPPER(name), LOWER(name), LENGTH(name),
       TRIM('  text  '),
       SUBSTR(name, 1, 3),                -- SUBSTRING in SQL Server/Postgres
       name || ' from ' || city,          -- concatenate (CONCAT() in MySQL)
       COALESCE(city, 'unknown'),         -- first non-NULL value
       ROUND(3.14159, 2),
       CAST('42' AS INTEGER)
FROM customers;

-- Dates (PostgreSQL syntax)
-- SELECT CURRENT_DATE, EXTRACT(YEAR FROM order_date), DATE_TRUNC('month', order_date),
--        order_date + INTERVAL '7 days', AGE(CURRENT_DATE, order_date) FROM orders;
-- SQLite: DATE('now'), STRFTIME('%Y', order_date), DATE(order_date, '+7 days')


-- -----------------------------------------------------------------------------
-- 10. Set operations
-- -----------------------------------------------------------------------------
SELECT city FROM customers WHERE customer_id < 3
UNION                     -- removes duplicates (UNION ALL keeps them and is faster)
SELECT city FROM customers WHERE customer_id >= 3;
-- also: INTERSECT (in both), EXCEPT (in first, not in second; MINUS in Oracle)


-- -----------------------------------------------------------------------------
-- 11. Changing data
-- -----------------------------------------------------------------------------
-- ALWAYS run the SELECT with the same WHERE first to see which rows you will change!
UPDATE customers SET city = 'Giza' WHERE customer_id = 4;
DELETE FROM orders WHERE amount < 10;          -- without WHERE it deletes EVERYTHING

ALTER TABLE customers ADD COLUMN email VARCHAR(100);
ALTER TABLE customers RENAME COLUMN city TO town;      -- Postgres / SQLite 3.25+
CREATE INDEX idx_orders_customer ON orders(customer_id);   -- speeds up joins/filters

-- Transactions: group changes so they all succeed or all fail
BEGIN;
UPDATE orders SET amount = amount * 1.1 WHERE customer_id = 1;
-- check the result, then:
COMMIT;        -- or ROLLBACK; to undo

-- Views: save a query under a name
CREATE VIEW big_orders AS
SELECT * FROM orders WHERE amount > 200;

DROP VIEW  IF EXISTS big_orders;
DROP TABLE IF EXISTS orders;      -- deletes the table and its data permanently


-- -----------------------------------------------------------------------------
-- 12. Running SQL from R and Python
-- -----------------------------------------------------------------------------
-- R:
--   library(DBI)
--   con <- dbConnect(RSQLite::SQLite(), "my.db")
--   dbGetQuery(con, "SELECT * FROM orders WHERE amount > 100")
--   dbplyr lets you write dplyr code that is translated to SQL: tbl(con, "orders")
--
-- Python:
--   import sqlite3, pandas as pd
--   con = sqlite3.connect("my.db")
--   df = pd.read_sql("SELECT * FROM orders WHERE amount > ?", con, params=(100,))
--   (use ? / params instead of f-strings -> protects against SQL injection)
