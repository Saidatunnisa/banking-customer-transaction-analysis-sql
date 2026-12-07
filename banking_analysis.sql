-- ==========================================
-- 1. SCHEMA DESIGN (3 Relational Tables)
-- ==========================================
CREATE TABLE branch (
    branch_id INT PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    city VARCHAR(50),
    region VARCHAR(50),
    operating_expense DECIMAL(12, 2)
);

CREATE TABLE customer (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    gender VARCHAR(10),
    age INT,
    account_type VARCHAR(30),
    branch_id INT,
    FOREIGN KEY (branch_id) REFERENCES branch(branch_id)
);

CREATE TABLE `transaction` (
    transaction_id INT PRIMARY KEY,
    customer_id INT,
    transaction_date DATE,
    transaction_type VARCHAR(10), -- 'Credit' or 'Debit'
    amount DECIMAL(12, 2),
    status VARCHAR(20),
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
);

-- ==========================================
-- 2. DATA CLEANING & AUDITS
-- ==========================================

-- A. Duplicate Audit: Identify and remove duplicate transactions
DELETE t1
FROM `transaction` t1
JOIN `transaction` t2
  ON t1.customer_id = t2.customer_id
 AND t1.transaction_date = t2.transaction_date
 AND t1.transaction_type = t2.transaction_type
 AND t1.amount = t2.amount
 AND t1.transaction_id > t2.transaction_id;

-- B. Null Audit: Check missing values across key fields
SELECT COUNT(*) AS null_amount_count
FROM `transaction`
WHERE amount IS NULL;

-- C. Correlated Subquery Update: Impute missing transaction amount
-- using that specific customer's average transaction amount
UPDATE `transaction` t1
SET amount = (
    SELECT AVG(t2.amount)
    FROM (SELECT * FROM `transaction`) t2
    WHERE t2.customer_id = t1.customer_id
      AND t2.amount IS NOT NULL
)
WHERE t1.amount IS NULL;

-- ==========================================
-- 3. BUSINESS ANALYSIS QUERIES
-- ==========================================

-- Query 1: Customer Transaction Volume (Deposits vs Withdrawals)
SELECT c.customer_id,
       c.customer_name,
       SUM(CASE WHEN t.transaction_type = 'Credit' THEN t.amount ELSE 0 END) AS total_deposits,
       SUM(CASE WHEN t.transaction_type = 'Debit' THEN t.amount ELSE 0 END) AS total_withdrawals,
       COUNT(t.transaction_id) AS total_transactions
FROM customer c
JOIN `transaction` t ON c.customer_id = t.customer_id
WHERE t.status = 'Completed'
GROUP BY c.customer_id, c.customer_name;

-- Query 2: Branch Profitability (Revenue vs Operating Expense)
SELECT b.branch_id,
       b.branch_name,
       b.region,
       SUM(t.amount) AS total_transaction_volume,
       b.operating_expense,
       (SUM(t.amount) * 0.02 - b.operating_expense) AS estimated_net_profit
FROM branch b
JOIN customer c ON b.branch_id = c.branch_id
JOIN `transaction` t ON c.customer_id = t.customer_id
WHERE t.status = 'Completed'
GROUP BY b.branch_id, b.branch_name, b.region, b.operating_expense;

-- Query 3: Top 3 High-Value Customers per Branch (CTE + RANK)
WITH customer_volume AS (
    SELECT c.branch_id,
           b.branch_name,
           c.customer_id,
           c.customer_name,
           SUM(t.amount) AS total_volume
    FROM customer c
    JOIN branch b ON c.branch_id = b.branch_id
    JOIN `transaction` t ON c.customer_id = t.customer_id
    WHERE t.status = 'Completed'
    GROUP BY c.branch_id, b.branch_name, c.customer_id, c.customer_name
),
ranked_customers AS (
    SELECT *,
           RANK() OVER (PARTITION BY branch_id ORDER BY total_volume DESC) AS branch_rank
    FROM customer_volume
)
SELECT branch_name, customer_name, total_volume, branch_rank
FROM ranked_customers
WHERE branch_rank <= 3;

-- Query 4: Regional Revenue vs Expense Summary
SELECT b.region,
       COUNT(DISTINCT b.branch_id) AS total_branches,
       SUM(t.amount) AS regional_volume,
       SUM(DISTINCT b.operating_expense) AS regional_expense
FROM branch b
JOIN customer c ON b.branch_id = c.branch_id
JOIN `transaction` t ON c.customer_id = t.customer_id
WHERE t.status = 'Completed'
GROUP BY b.region
ORDER BY regional_volume DESC;
