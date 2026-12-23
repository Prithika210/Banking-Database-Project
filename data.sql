
-- 1. Insert 5 branches
INSERT INTO branches (branch_name, branch_code, city)
VALUES
('Chennai Main', 'BR001', 'Chennai'),
('Coimbatore', 'BR002', 'Coimbatore'),
('Madurai', 'BR003', 'Madurai'),
('Trichy', 'BR004', 'Trichy'),
('Salem', 'BR005', 'Salem');


-- 2. Insert 1000 customers
INSERT INTO customers
(first_name, last_name, email, phone)
SELECT
    'Customer' || i,
    'User',
    'customer' || i || '@gmail.com',
    '90000' || LPAD(i::TEXT, 5, '0')
FROM generate_series(1, 1000) AS i;


-- 3. Insert 1000 accounts
INSERT INTO accounts
(customer_id, branch_id, account_number, account_type, balance)
SELECT
    i,
    ((i - 1) % 5) + 1,
    'BANK' || LPAD(i::TEXT, 8, '0'),
    CASE
        WHEN i % 2 = 0 THEN 'SAVINGS'
        ELSE 'CURRENT'
    END,
    10000
FROM generate_series(1, 1000) AS i;


-- 4. Insert 10000 sample transactions
INSERT INTO transactions
(account_id, transaction_type, amount, status)
SELECT
    ((i - 1) % 1000) + 1,
    CASE
        WHEN i % 2 = 0 THEN 'DEPOSIT'
        ELSE 'WITHDRAWAL'
    END,
    100 + (i % 9000),
    'SUCCESS'
FROM generate_series(1, 10000) AS i;
