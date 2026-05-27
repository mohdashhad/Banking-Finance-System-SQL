# 🏦 Banking System — MySQL Advanced Project

A complete industry-level banking system built with **MySQL**, **Node.js**, and **vanilla HTML/CSS/JS**.  
This project covers advanced MySQL concepts including Stored Procedures, Triggers, Transactions, Window Functions, CTEs, Views, and Query Optimization.

---

## 📁 Project Structure

```
banking-system/
│
├── sql/
│   └── banking_system.sql      # Complete MySQL schema + data + procedures
│
├── frontend/
│   └── index.html              # Full UI dashboard (HTML + CSS + JS)
│
├── server.js                   # Node.js + Express REST API backend
├── package.json                # Node.js dependencies
└── README.md                   # This file
```

---

## ⚙️ Tech Stack

| Layer     | Technology          |
|-----------|---------------------|
| Database  | MySQL 8.x           |
| Backend   | Node.js + Express   |
| Frontend  | HTML, CSS, JS       |
| DB Driver | mysql2              |

---

## 🗄️ Database Schema

### Tables

| Table          | Purpose                              |
|----------------|--------------------------------------|
| `customers`    | Bank customer information            |
| `accounts`     | Bank accounts (savings/current/fixed)|
| `transactions` | All credit/debit/transfer records    |
| `audit_log`    | Auto-generated security audit trail  |

### Views

| View                       | Purpose                        |
|----------------------------|--------------------------------|
| `customer_account_summary` | Customer + account joined view |
| `bank_dashboard`           | Overall bank statistics        |

---

## 🔧 MySQL Concepts Used

### Part 1 — Schema Design
- `CREATE TABLE` with constraints
- `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `NOT NULL`
- `ENUM`, `DECIMAL`, `AUTO_INCREMENT`
- `DEFAULT CURRENT_TIMESTAMP`

### Part 2 — Data & Queries
- `INSERT INTO`, `SELECT`, `JOIN`
- `ORDER BY`, `GROUP BY`, `HAVING`
- `LIMIT`, `WHERE`, `BETWEEN`

### Part 3 — Transactions & ACID
- `START TRANSACTION`, `COMMIT`, `ROLLBACK`
- ACID properties (Atomicity, Consistency, Isolation, Durability)
- `FOR UPDATE` (row-level locking)

### Part 4 — Triggers
- `AFTER INSERT` trigger — auto audit logging
- `BEFORE INSERT` trigger — balance validation
- `BEFORE INSERT` trigger — blocked account check
- `SIGNAL SQLSTATE` — custom error throwing
- `NEW` keyword for accessing inserted row values

### Part 5 — Stored Procedures
- `CREATE PROCEDURE` with `IN` and `OUT` parameters
- `DECLARE` variables
- `IF / ELSEIF / ELSE / END IF` logic
- `EXIT HANDLER FOR SQLEXCEPTION` — error handling
- `CALL` to execute procedures

### Part 6 — Advanced Queries
- **Window Functions**: `RANK()`, `ROW_NUMBER()`, `LAG()`, `LEAD()`
- `PARTITION BY`, `ORDER BY` inside `OVER()`
- **CTEs**: `WITH ... AS` common table expressions
- Multiple chained CTEs
- `CASE WHEN THEN ELSE END` — conditional logic
- `DATE_FORMAT()`, `DATE_SUB()`, `CURDATE()`
- `CONCAT()`, `ROUND()`, `AVG()`, `SUM()`, `COUNT()`
- `CREATE VIEW` for reusable queries

### Part 7 — Optimization & Indexes
- `CREATE INDEX` — single column indexes
- Composite indexes (multi-column)
- `FULLTEXT INDEX` for text search
- `EXPLAIN` / `EXPLAIN ANALYZE` for query planning
- Left prefix rule for composite indexes
- Optimization tricks:
  - Avoid `SELECT *`
  - Use `LIMIT`
  - Prefer `JOIN` over subqueries
  - Avoid functions on indexed columns
  - Use `UNION ALL` instead of `OR`

---

## 🚀 How to Run

### Step 1 — Import MySQL Database

```bash
mysql -u root -p < sql/banking_system.sql
```

Or open MySQL Workbench and run `sql/banking_system.sql`.

### Step 2 — Configure Database

Open `server.js` and update your MySQL credentials:

```js
const dbConfig = {
    host     : 'localhost',
    user     : 'root',       // your MySQL username
    password : '',           // your MySQL password
    database : 'banking_system'
};
```

### Step 3 — Install Dependencies

```bash
npm install
```

### Step 4 — Start the Server

```bash
node server.js
```

### Step 5 — Open the Dashboard

Visit in your browser:
```
http://localhost:3000
```

---

## 🌐 API Endpoints

| Method | Endpoint                      | Description                  |
|--------|-------------------------------|------------------------------|
| GET    | `/api/dashboard`              | Bank summary statistics      |
| GET    | `/api/customers`              | All customers                |
| GET    | `/api/accounts`               | All accounts with owner info |
| GET    | `/api/transactions`           | Transactions (filterable)    |
| POST   | `/api/transfer`               | Fund transfer                |
| POST   | `/api/deposit`                | Deposit to account           |
| POST   | `/api/withdraw`               | Withdraw from account        |
| GET    | `/api/audit-log`              | Security audit trail         |
| GET    | `/api/reports/customer-summary` | Customer wealth report     |

### Transfer Request Body Example
```json
{
  "from_account": 1,
  "to_account": 3,
  "amount": 5000
}
```

---

## 💡 UI Dashboard Features

| Tab           | Features                                              |
|---------------|-------------------------------------------------------|
| Dashboard     | Total customers, balance, recent transactions, charts |
| Accounts      | All accounts with type, balance, status badges        |
| Transactions  | Filter by account and type                            |
| Transfer      | Fund transfer + deposit + withdraw with validation    |
| Reports       | Customer wealth bars + summary table                  |
| Audit Log     | Auto-generated logs from triggers                     |

---

## 📊 Sample Data

- **5 customers** — Rahul, Priya, Amit, Sneha, Vikram
- **9 accounts** — mix of Savings, Current, Fixed; one BLOCKED
- **11 transactions** — mix of credit, debit across accounts

---

## 🔐 Security Features

- Balance check before every debit (trigger)
- Blocked account protection (trigger)
- Full audit trail (auto-logged on every transaction)
- Row-level locking during transfers (`FOR UPDATE`)
- ROLLBACK on any transfer error

---

## 📌 Key SQL Commands Reference

```sql
-- Check all tables
SHOW TABLES;

-- Check all triggers
SHOW TRIGGERS;

-- Check all procedures
SHOW PROCEDURE STATUS WHERE Db = 'banking_system';

-- Check all indexes
SHOW INDEX FROM transactions;

-- Use a stored procedure
CALL transfer_funds(1, 3, 5000, @status);
SELECT @status;

-- Check query performance
EXPLAIN SELECT * FROM transactions WHERE account_id = 1;

-- View bank dashboard
SELECT * FROM bank_dashboard;

-- View customer summary
SELECT * FROM customer_account_summary;
```

---

## 🎯 Next Projects

- [ ] E-Commerce Platform (Full-Text Search, JSON Columns)
- [ ] Hospital Management System (Complex JOINs, Events)
- [ ] Data Warehouse (Star Schema, OLAP Queries)
- [ ] Ride-Sharing App (Spatial Indexes, GIS)
- [ ] Social Media Platform (Recursive CTEs)

---

## 👨‍💻 Author

**Your Name**  
MySQL Advanced Projects Series  
2024
