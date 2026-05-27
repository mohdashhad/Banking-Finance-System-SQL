-- ============================================================
--  BANKING SYSTEM - Complete MySQL Project
--  Author   : Your Name
--  Date     : 2024
--  Parts    : Schema, Data, Transactions, Triggers,
--             Stored Procedures, Views, Indexes
-- ============================================================


-- ============================================================
-- PART 1 : DATABASE & SCHEMA
-- ============================================================

CREATE DATABASE IF NOT EXISTS banking_system;
USE banking_system;

-- Table 1: customers
CREATE TABLE customers (
    customer_id   INT AUTO_INCREMENT PRIMARY KEY,
    full_name     VARCHAR(100) NOT NULL,
    email         VARCHAR(100) UNIQUE NOT NULL,
    phone         VARCHAR(15)  UNIQUE NOT NULL,
    address       TEXT,
    date_of_birth DATE,
    created_at    DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Table 2: accounts
CREATE TABLE accounts (
    account_id     INT AUTO_INCREMENT PRIMARY KEY,
    customer_id    INT NOT NULL,
    account_number VARCHAR(20) UNIQUE NOT NULL,
    account_type   ENUM('SAVINGS','CURRENT','FIXED') DEFAULT 'SAVINGS',
    balance        DECIMAL(15,2) DEFAULT 0.00,
    status         ENUM('ACTIVE','INACTIVE','BLOCKED') DEFAULT 'ACTIVE',
    created_at     DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- Table 3: transactions
CREATE TABLE transactions (
    transaction_id   INT AUTO_INCREMENT PRIMARY KEY,
    account_id       INT NOT NULL,
    transaction_type ENUM('CREDIT','DEBIT','TRANSFER') NOT NULL,
    amount           DECIMAL(15,2) NOT NULL,
    balance_after    DECIMAL(15,2) NOT NULL,
    description      VARCHAR(255),
    transaction_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);

-- Table 4: audit_log
CREATE TABLE audit_log (
    log_id      INT AUTO_INCREMENT PRIMARY KEY,
    table_name  VARCHAR(50),
    action      ENUM('INSERT','UPDATE','DELETE'),
    description TEXT,
    created_at  DATETIME DEFAULT CURRENT_TIMESTAMP
);


-- ============================================================
-- PART 2 : SAMPLE DATA
-- ============================================================

INSERT INTO customers (full_name, email, phone, address, date_of_birth) VALUES
('Rahul Sharma',  'rahul.sharma@email.com',  '9876543210', 'Delhi, India',     '1990-05-15'),
('Priya Singh',   'priya.singh@email.com',   '9876543211', 'Mumbai, India',    '1985-08-22'),
('Amit Verma',    'amit.verma@email.com',    '9876543212', 'Bangalore, India', '1992-03-10'),
('Sneha Patel',   'sneha.patel@email.com',   '9876543213', 'Ahmedabad, India', '1988-11-30'),
('Vikram Yadav',  'vikram.yadav@email.com',  '9876543214', 'Lucknow, India',   '1995-07-25');

INSERT INTO accounts (customer_id, account_number, account_type, balance, status) VALUES
(1, 'ACC0001001', 'SAVINGS',  50000.00,  'ACTIVE'),
(1, 'ACC0001002', 'CURRENT',  150000.00, 'ACTIVE'),
(2, 'ACC0002001', 'SAVINGS',  75000.00,  'ACTIVE'),
(2, 'ACC0002002', 'FIXED',    200000.00, 'ACTIVE'),
(3, 'ACC0003001', 'SAVINGS',  30000.00,  'ACTIVE'),
(3, 'ACC0003002', 'CURRENT',  90000.00,  'ACTIVE'),
(4, 'ACC0004001', 'SAVINGS',  120000.00, 'ACTIVE'),
(5, 'ACC0005001', 'SAVINGS',  45000.00,  'ACTIVE'),
(5, 'ACC0005002', 'CURRENT',  60000.00,  'BLOCKED');

INSERT INTO transactions (account_id, transaction_type, amount, balance_after, description) VALUES
(1, 'CREDIT',   50000.00,  50000.00,  'Account Opening Amount'),
(1, 'DEBIT',    5000.00,   45000.00,  'ATM Withdrawal'),
(1, 'CREDIT',   10000.00,  55000.00,  'Salary Credit'),
(1, 'DEBIT',    5000.00,   50000.00,  'Online Shopping'),
(2, 'CREDIT',   150000.00, 150000.00, 'Initial Deposit'),
(3, 'CREDIT',   75000.00,  75000.00,  'Account Opening Amount'),
(3, 'DEBIT',    10000.00,  65000.00,  'Bill Payment'),
(3, 'CREDIT',   20000.00,  85000.00,  'Transfer Received'),
(3, 'DEBIT',    10000.00,  75000.00,  'UPI Payment'),
(5, 'CREDIT',   30000.00,  30000.00,  'Account Opening Amount'),
(5, 'DEBIT',    5000.00,   25000.00,  'Electricity Bill');


-- ============================================================
-- PART 3 : TRANSACTIONS (ACID)
-- ============================================================

-- Example: Fund transfer using START TRANSACTION
-- START TRANSACTION;
--   UPDATE accounts SET balance = balance - 10000 WHERE account_id = 1;
--   UPDATE accounts SET balance = balance + 10000 WHERE account_id = 3;
--   INSERT INTO transactions (account_id, transaction_type, amount, balance_after, description)
--     VALUES (1, 'DEBIT',  10000, 40000, 'Transfer to Priya Singh');
--   INSERT INTO transactions (account_id, transaction_type, amount, balance_after, description)
--     VALUES (3, 'CREDIT', 10000, 85000, 'Transfer from Rahul Sharma');
-- COMMIT;


-- ============================================================
-- PART 4 : TRIGGERS
-- ============================================================

DELIMITER $$

-- Trigger 1: Auto audit log on every new transaction
CREATE TRIGGER after_transaction_insert
AFTER INSERT ON transactions
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, action, description)
    VALUES (
        'transactions',
        'INSERT',
        CONCAT(
            'Transaction ID: ', NEW.transaction_id,
            ' | Account ID: ', NEW.account_id,
            ' | Type: ', NEW.transaction_type,
            ' | Amount: ', NEW.amount,
            ' | Balance After: ', NEW.balance_after
        )
    );
END$$

-- Trigger 2: Block transaction if balance is insufficient
CREATE TRIGGER before_transaction_insert
BEFORE INSERT ON transactions
FOR EACH ROW
BEGIN
    DECLARE current_bal DECIMAL(15,2);
    SELECT balance INTO current_bal
    FROM accounts WHERE account_id = NEW.account_id;
    IF NEW.transaction_type = 'DEBIT' AND current_bal < NEW.amount THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: Insufficient Balance! Transaction Rejected.';
    END IF;
END$$

-- Trigger 3: Block transaction if account is BLOCKED
CREATE TRIGGER before_blocked_account_transaction
BEFORE INSERT ON transactions
FOR EACH ROW
BEGIN
    DECLARE acc_status VARCHAR(20);
    SELECT status INTO acc_status
    FROM accounts WHERE account_id = NEW.account_id;
    IF acc_status = 'BLOCKED' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: Account is Blocked! Contact your bank.';
    END IF;
END$$

DELIMITER ;


-- ============================================================
-- PART 5 : STORED PROCEDURES
-- ============================================================

DELIMITER $$

-- Procedure 1: Get account balance
CREATE PROCEDURE get_account_balance(IN p_account_id INT)
BEGIN
    SELECT
        c.full_name        AS customer_name,
        a.account_number,
        a.account_type,
        a.balance          AS current_balance,
        a.status
    FROM accounts a
    JOIN customers c ON a.customer_id = c.customer_id
    WHERE a.account_id = p_account_id;
END$$

-- Procedure 2: Get account statement by date range
CREATE PROCEDURE get_account_statement(
    IN p_account_id INT,
    IN p_from_date  DATE,
    IN p_to_date    DATE
)
BEGIN
    SELECT c.full_name, a.account_number, a.account_type, a.balance AS current_balance
    FROM accounts a
    JOIN customers c ON a.customer_id = c.customer_id
    WHERE a.account_id = p_account_id;

    SELECT transaction_id, transaction_type, amount, balance_after, description, transaction_date
    FROM transactions
    WHERE account_id = p_account_id
      AND DATE(transaction_date) BETWEEN p_from_date AND p_to_date
    ORDER BY transaction_date;
END$$

-- Procedure 3: Full fund transfer with all validations
CREATE PROCEDURE transfer_funds(
    IN  p_from_account INT,
    IN  p_to_account   INT,
    IN  p_amount       DECIMAL(15,2),
    OUT p_status       VARCHAR(100)
)
BEGIN
    DECLARE v_from_balance DECIMAL(15,2);
    DECLARE v_from_status  VARCHAR(20);
    DECLARE v_to_status    VARCHAR(20);
    DECLARE v_new_from_bal DECIMAL(15,2);
    DECLARE v_new_to_bal   DECIMAL(15,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_status = 'FAILED: Something went wrong! Transfer cancelled.';
    END;

    START TRANSACTION;

    SELECT balance, status INTO v_from_balance, v_from_status
    FROM accounts WHERE account_id = p_from_account FOR UPDATE;

    SELECT status INTO v_to_status
    FROM accounts WHERE account_id = p_to_account FOR UPDATE;

    IF v_from_status = 'BLOCKED' THEN
        ROLLBACK;
        SET p_status = 'FAILED: Your account is blocked!';
    ELSEIF v_to_status = 'BLOCKED' THEN
        ROLLBACK;
        SET p_status = 'FAILED: Receiver account is blocked!';
    ELSEIF v_from_balance < p_amount THEN
        ROLLBACK;
        SET p_status = 'FAILED: Insufficient balance!';
    ELSEIF p_amount <= 0 THEN
        ROLLBACK;
        SET p_status = 'FAILED: Amount must be greater than 0!';
    ELSE
        SET v_new_from_bal = v_from_balance - p_amount;
        SET v_new_to_bal   = (SELECT balance FROM accounts WHERE account_id = p_to_account) + p_amount;

        UPDATE accounts SET balance = v_new_from_bal WHERE account_id = p_from_account;
        UPDATE accounts SET balance = v_new_to_bal   WHERE account_id = p_to_account;

        INSERT INTO transactions (account_id, transaction_type, amount, balance_after, description)
        VALUES (p_from_account, 'TRANSFER', p_amount, v_new_from_bal, CONCAT('Transfer to Account ID: ', p_to_account));

        INSERT INTO transactions (account_id, transaction_type, amount, balance_after, description)
        VALUES (p_to_account, 'CREDIT', p_amount, v_new_to_bal, CONCAT('Transfer from Account ID: ', p_from_account));

        COMMIT;
        SET p_status = CONCAT('SUCCESS: ', p_amount, ' transferred successfully!');
    END IF;
END$$

-- Procedure 4: Deposit amount
CREATE PROCEDURE deposit_amount(
    IN  p_account_id INT,
    IN  p_amount     DECIMAL(15,2),
    OUT p_status     VARCHAR(100)
)
BEGIN
    DECLARE v_new_balance DECIMAL(15,2);
    IF p_amount <= 0 THEN
        SET p_status = 'FAILED: Amount must be greater than 0!';
    ELSE
        UPDATE accounts SET balance = balance + p_amount WHERE account_id = p_account_id;
        SELECT balance INTO v_new_balance FROM accounts WHERE account_id = p_account_id;
        INSERT INTO transactions (account_id, transaction_type, amount, balance_after, description)
        VALUES (p_account_id, 'CREDIT', p_amount, v_new_balance, 'Cash Deposit');
        SET p_status = CONCAT('SUCCESS: ', p_amount, ' deposited! New Balance: ', v_new_balance);
    END IF;
END$$

-- Procedure 5: Withdraw amount
CREATE PROCEDURE withdraw_amount(
    IN  p_account_id INT,
    IN  p_amount     DECIMAL(15,2),
    OUT p_status     VARCHAR(100)
)
BEGIN
    DECLARE v_balance     DECIMAL(15,2);
    DECLARE v_new_balance DECIMAL(15,2);
    SELECT balance INTO v_balance FROM accounts WHERE account_id = p_account_id;
    IF p_amount <= 0 THEN
        SET p_status = 'FAILED: Amount must be greater than 0!';
    ELSEIF v_balance < p_amount THEN
        SET p_status = 'FAILED: Insufficient balance!';
    ELSE
        SET v_new_balance = v_balance - p_amount;
        UPDATE accounts SET balance = v_new_balance WHERE account_id = p_account_id;
        INSERT INTO transactions (account_id, transaction_type, amount, balance_after, description)
        VALUES (p_account_id, 'DEBIT', p_amount, v_new_balance, 'Cash Withdrawal');
        SET p_status = CONCAT('SUCCESS: ', p_amount, ' withdrawn! New Balance: ', v_new_balance);
    END IF;
END$$

DELIMITER ;


-- ============================================================
-- PART 6 : ADVANCED QUERIES & VIEWS
-- ============================================================

-- View 1: Customer account summary
CREATE VIEW customer_account_summary AS
SELECT
    c.customer_id,
    c.full_name,
    c.email,
    c.phone,
    a.account_id,
    a.account_number,
    a.account_type,
    a.balance,
    a.status,
    COUNT(t.transaction_id) AS total_transactions
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
LEFT JOIN transactions t ON a.account_id = t.account_id
GROUP BY c.customer_id, c.full_name, c.email, c.phone,
         a.account_id, a.account_number, a.account_type, a.balance, a.status;

-- View 2: Bank dashboard summary
CREATE VIEW bank_dashboard AS
SELECT
    COUNT(DISTINCT c.customer_id)  AS total_customers,
    COUNT(DISTINCT a.account_id)   AS total_accounts,
    SUM(a.balance)                 AS total_deposits,
    COUNT(DISTINCT CASE WHEN a.status = 'ACTIVE'  THEN a.account_id END) AS active_accounts,
    COUNT(DISTINCT CASE WHEN a.status = 'BLOCKED' THEN a.account_id END) AS blocked_accounts,
    COUNT(t.transaction_id)        AS total_transactions,
    ROUND(AVG(a.balance), 2)       AS avg_account_balance
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
LEFT JOIN transactions t ON a.account_id = t.account_id;

-- Query: Running balance (passbook style)
-- SELECT
--     a.account_number, c.full_name,
--     t.transaction_type, t.amount, t.description, t.transaction_date,
--     SUM(CASE WHEN t.transaction_type = 'CREDIT' THEN t.amount ELSE -t.amount END)
--         OVER (PARTITION BY t.account_id ORDER BY t.transaction_date) AS running_balance
-- FROM transactions t
-- JOIN accounts a ON t.account_id = a.account_id
-- JOIN customers c ON a.customer_id = c.customer_id
-- ORDER BY t.account_id, t.transaction_date;

-- Query: High value customers (CTE)
-- WITH high_value_customers AS (
--     SELECT c.customer_id, c.full_name, c.email, SUM(a.balance) AS total_balance
--     FROM customers c JOIN accounts a ON c.customer_id = a.customer_id
--     WHERE a.status = 'ACTIVE'
--     GROUP BY c.customer_id, c.full_name, c.email
--     HAVING SUM(a.balance) > 100000
-- )
-- SELECT *, CASE
--     WHEN total_balance > 500000 THEN 'Platinum'
--     WHEN total_balance > 200000 THEN 'Gold'
--     ELSE 'Silver' END AS category
-- FROM high_value_customers ORDER BY total_balance DESC;


-- ============================================================
-- PART 7 : INDEXES & OPTIMIZATION
-- ============================================================

CREATE INDEX idx_customer_email       ON customers(email);
CREATE INDEX idx_customer_phone       ON customers(phone);
CREATE INDEX idx_account_number       ON accounts(account_number);
CREATE INDEX idx_account_status       ON accounts(status);
CREATE INDEX idx_account_customer     ON accounts(customer_id);
CREATE INDEX idx_transaction_date     ON transactions(transaction_date);
CREATE INDEX idx_transaction_type     ON transactions(transaction_type);
CREATE INDEX idx_account_date         ON transactions(account_id, transaction_date);
CREATE INDEX idx_customer_actype      ON accounts(customer_id, account_type);
ALTER TABLE transactions ADD FULLTEXT INDEX idx_transaction_desc(description);

-- ============================================================
-- END OF FILE
-- ============================================================
