-- Customer account summary view
CREATE OR REPLACE VIEW customer_account_summary AS
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    a.account_number,
    a.account_type,
    a.balance,
    a.status
FROM customers c
JOIN accounts a
ON c.customer_id = a.customer_id;


-- Transaction summary materialized view
CREATE MATERIALIZED VIEW transaction_summary AS
SELECT
    transaction_type,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_amount,
    AVG(amount) AS average_amount
FROM transactions
GROUP BY transaction_type;


-- Create indexes
CREATE INDEX idx_transactions_account
ON transactions(account_id);

CREATE INDEX idx_transactions_date
ON transactions(transaction_date);

CREATE INDEX idx_accounts_customer
ON accounts(customer_id);