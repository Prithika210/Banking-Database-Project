-- 1. INNER JOIN
SELECT c.first_name, a.account_number, a.balance
FROM customers c
INNER JOIN accounts a
ON c.customer_id = a.customer_id;


-- 2. LEFT JOIN
SELECT c.customer_id, a.account_number
FROM customers c
LEFT JOIN accounts a
ON c.customer_id = a.customer_id;


-- 3. RIGHT JOIN
SELECT c.first_name, a.account_number
FROM customers c
RIGHT JOIN accounts a
ON c.customer_id = a.customer_id;


-- 4. FULL OUTER JOIN
SELECT c.first_name, a.account_number
FROM customers c
FULL OUTER JOIN accounts a
ON c.customer_id = a.customer_id;


-- 5. Subquery
SELECT account_id, balance
FROM accounts
WHERE balance > (SELECT AVG(balance) FROM accounts);


-- 6. CTE
WITH account_summary AS (
    SELECT account_type, COUNT(*) AS total_accounts,
           SUM(balance) AS total_balance
    FROM accounts
    GROUP BY account_type
)
SELECT * FROM account_summary;


-- 7. Window function
SELECT account_id, balance,
       RANK() OVER (ORDER BY balance DESC) AS balance_rank
FROM accounts;


-- 8. Transaction summary
SELECT transaction_type, COUNT(*), SUM(amount)
FROM transactions
GROUP BY transaction_type;


-- 9. Audit log
SELECT * FROM audit_logs
ORDER BY log_id DESC;


-- 10. Performance testing
EXPLAIN ANALYZE
SELECT *
FROM transactions
WHERE account_id = 1;


-- 11. Verify unique transaction reference
SELECT transaction_reference, COUNT(*)
FROM transactions
GROUP BY transaction_reference
HAVING COUNT(*) > 1;


-- 12. Verify foreign keys
SELECT *
FROM information_schema.table_constraints
WHERE constraint_type = 'FOREIGN KEY'
AND table_schema = 'public';