# Banking Customer & Transaction Analysis (SQL)

## 📌 Project Overview
This project analyzes retail banking operations across multiple branches, customers, and transactions using relational SQL. The goal is to clean raw transactional records and uncover insights into customer transaction behavior, branch profitability, and regional revenue versus expenses.

## 🗄️ Database Schema
The relational database consists of 3 normalized tables:
1. **`branch`**: `branch_id` (PK), `branch_name`, `city`, `region`, `operating_expense`
2. **`customer`**: `customer_id` (PK), `customer_name`, `gender`, `age`, `account_type`, `branch_id` (FK)
3. **`transaction`**: `transaction_id` (PK), `customer_id` (FK), `transaction_date`, `transaction_type` (Credit/Debit), `amount`, `status`

## 🧹 Data Cleaning & Preparation
- **Duplicate Audits**: Identified and removed duplicate transaction entries using `ROW_NUMBER()` partitioned by transaction attributes.
- **Null Handling**: Performed null audits across customer demographics and transaction amounts; standardized missing records using correlated subquery updates.
- **Referential Integrity**: Enforced Primary and Foreign Key constraints across `branch`, `customer`, and `transaction`.

## 📊 Key Business Questions Solved
1. **Customer Transaction Volume**: Calculated total deposits, withdrawals, and net balance per customer using `GROUP BY` and conditional aggregation (`CASE WHEN`).
2. **Branch Profitability**: Joined `branch`, `customer`, and `transaction` tables to compare branch revenue against operating expenses.
3. **Top Customers per Branch**: Used Common Table Expressions (`CTEs`) and window functions (`RANK() OVER (PARTITION BY branch_id ORDER BY total_volume DESC)`) to identify high-value clients.
4. **Regional Performance**: Aggregated revenue vs. expense ratios across regions to highlight underperforming branches.

## 🛠️ Tools & SQL Concepts Used
- **Database**: MySQL / SQLite
- **Concepts**: DDL/DML, Primary & Foreign Keys, Inner/Left Joins, Correlated Subqueries, CTEs (`WITH`), Window Functions (`RANK`, `ROW_NUMBER`, `PARTITION BY`), Conditional Aggregation.
