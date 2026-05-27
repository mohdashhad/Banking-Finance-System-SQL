// ============================================================
//  BANKING SYSTEM - Node.js Backend (Express + MySQL2)
//  Run: npm install && node server.js
//  API runs on: http://localhost:3000
// ============================================================

const express = require('express');
const mysql   = require('mysql2/promise');
const cors    = require('cors');

const app  = express();
app.use(cors());
app.use(express.json());
app.use(express.static('frontend'));   // serves index.html automatically

// ── DB CONFIG ─────────────────────────────────────────────
const dbConfig = {
    host     : 'localhost',
    user     : 'root',          // apna MySQL username
    password : '',              // apna MySQL password
    database : 'banking_system'
};

async function getDB() {
    return await mysql.createConnection(dbConfig);
}

// ── ROUTES ────────────────────────────────────────────────

// GET /api/dashboard  — bank summary
app.get('/api/dashboard', async (req, res) => {
    const db = await getDB();
    try {
        const [rows] = await db.execute('SELECT * FROM bank_dashboard');
        res.json(rows[0]);
    } catch (e) {
        res.status(500).json({ error: e.message });
    } finally { db.end(); }
});

// GET /api/customers  — all customers
app.get('/api/customers', async (req, res) => {
    const db = await getDB();
    try {
        const [rows] = await db.execute('SELECT * FROM customers ORDER BY customer_id');
        res.json(rows);
    } catch (e) {
        res.status(500).json({ error: e.message });
    } finally { db.end(); }
});

// GET /api/accounts  — all accounts with customer name
app.get('/api/accounts', async (req, res) => {
    const db = await getDB();
    try {
        const [rows] = await db.execute(`
            SELECT a.*, c.full_name, c.email, c.phone
            FROM accounts a
            JOIN customers c ON a.customer_id = c.customer_id
            ORDER BY a.account_id
        `);
        res.json(rows);
    } catch (e) {
        res.status(500).json({ error: e.message });
    } finally { db.end(); }
});

// GET /api/transactions  — all transactions (with optional filters)
app.get('/api/transactions', async (req, res) => {
    const db = await getDB();
    try {
        const { account_id, type } = req.query;
        let sql = `
            SELECT t.*, a.account_number, c.full_name
            FROM transactions t
            JOIN accounts a ON t.account_id = a.account_id
            JOIN customers c ON a.customer_id = c.customer_id
            WHERE 1=1
        `;
        const params = [];
        if (account_id) { sql += ' AND t.account_id = ?'; params.push(account_id); }
        if (type)       { sql += ' AND t.transaction_type = ?'; params.push(type); }
        sql += ' ORDER BY t.transaction_date DESC LIMIT 100';
        const [rows] = await db.execute(sql, params);
        res.json(rows);
    } catch (e) {
        res.status(500).json({ error: e.message });
    } finally { db.end(); }
});

// POST /api/transfer  — fund transfer via stored procedure
app.post('/api/transfer', async (req, res) => {
    const db = await getDB();
    try {
        const { from_account, to_account, amount } = req.body;
        await db.execute(
            'CALL transfer_funds(?, ?, ?, @status)',
            [from_account, to_account, amount]
        );
        const [[result]] = await db.execute('SELECT @status AS status');
        res.json({ status: result.status });
    } catch (e) {
        res.status(500).json({ error: e.message });
    } finally { db.end(); }
});

// POST /api/deposit  — deposit via stored procedure
app.post('/api/deposit', async (req, res) => {
    const db = await getDB();
    try {
        const { account_id, amount } = req.body;
        await db.execute('CALL deposit_amount(?, ?, @status)', [account_id, amount]);
        const [[result]] = await db.execute('SELECT @status AS status');
        res.json({ status: result.status });
    } catch (e) {
        res.status(500).json({ error: e.message });
    } finally { db.end(); }
});

// POST /api/withdraw  — withdraw via stored procedure
app.post('/api/withdraw', async (req, res) => {
    const db = await getDB();
    try {
        const { account_id, amount } = req.body;
        await db.execute('CALL withdraw_amount(?, ?, @status)', [account_id, amount]);
        const [[result]] = await db.execute('SELECT @status AS status');
        res.json({ status: result.status });
    } catch (e) {
        res.status(500).json({ error: e.message });
    } finally { db.end(); }
});

// GET /api/audit-log  — audit trail
app.get('/api/audit-log', async (req, res) => {
    const db = await getDB();
    try {
        const [rows] = await db.execute(
            'SELECT * FROM audit_log ORDER BY created_at DESC LIMIT 50'
        );
        res.json(rows);
    } catch (e) {
        res.status(500).json({ error: e.message });
    } finally { db.end(); }
});

// GET /api/reports/customer-summary  — customer wealth report
app.get('/api/reports/customer-summary', async (req, res) => {
    const db = await getDB();
    try {
        const [rows] = await db.execute(`
            SELECT
                c.full_name, c.phone,
                COUNT(DISTINCT a.account_id)  AS total_accounts,
                SUM(a.balance)                AS total_balance,
                COUNT(t.transaction_id)       AS total_transactions,
                SUM(CASE WHEN t.transaction_type = 'CREDIT' THEN t.amount ELSE 0 END) AS total_credited,
                SUM(CASE WHEN t.transaction_type = 'DEBIT'  THEN t.amount ELSE 0 END) AS total_debited
            FROM customers c
            JOIN accounts a ON c.customer_id = a.customer_id
            LEFT JOIN transactions t ON a.account_id = t.account_id
            GROUP BY c.customer_id, c.full_name, c.phone
            ORDER BY total_balance DESC
        `);
        res.json(rows);
    } catch (e) {
        res.status(500).json({ error: e.message });
    } finally { db.end(); }
});

// ── START SERVER ──────────────────────────────────────────
const PORT = 3000;
app.listen(PORT, () => {
    console.log(`Banking System API running at http://localhost:${PORT}`);
    console.log('Frontend:  http://localhost:3000');
    console.log('API Base:  http://localhost:3000/api');
});
