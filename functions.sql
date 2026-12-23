-- Deposit money
CREATE OR REPLACE FUNCTION deposit_money(
    p_account_id INT,
    p_amount NUMERIC
)
RETURNS BIGINT
LANGUAGE plpgsql
AS $$
DECLARE
    v_status VARCHAR;
    v_transaction_id BIGINT;
BEGIN
    IF p_amount <= 0 THEN
        RAISE EXCEPTION 'Amount must be positive';
    END IF;

    SELECT status INTO v_status
    FROM accounts
    WHERE account_id = p_account_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Account not found';
    END IF;

    IF v_status <> 'ACTIVE' THEN
        RAISE EXCEPTION 'Account is not active';
    END IF;

    UPDATE accounts
    SET balance = balance + p_amount
    WHERE account_id = p_account_id;

    INSERT INTO transactions
    (account_id, transaction_type, amount)
    VALUES (p_account_id, 'DEPOSIT', p_amount)
    RETURNING transaction_id INTO v_transaction_id;

    RETURN v_transaction_id;
END;
$$;


-- Withdraw money
CREATE OR REPLACE FUNCTION withdraw_money(
    p_account_id INT,
    p_amount NUMERIC
)
RETURNS BIGINT
LANGUAGE plpgsql
AS $$
DECLARE
    v_balance NUMERIC;
    v_status VARCHAR;
    v_transaction_id BIGINT;
BEGIN
    IF p_amount <= 0 THEN
        RAISE EXCEPTION 'Amount must be positive';
    END IF;

    SELECT balance, status
    INTO v_balance, v_status
    FROM accounts
    WHERE account_id = p_account_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Account not found';
    END IF;

    IF v_status <> 'ACTIVE' THEN
        RAISE EXCEPTION 'Account is not active';
    END IF;

    IF v_balance < p_amount THEN
        RAISE EXCEPTION 'Insufficient balance';
    END IF;

    UPDATE accounts
    SET balance = balance - p_amount
    WHERE account_id = p_account_id;

    INSERT INTO transactions
    (account_id, transaction_type, amount)
    VALUES (p_account_id, 'WITHDRAWAL', p_amount)
    RETURNING transaction_id INTO v_transaction_id;

    RETURN v_transaction_id;
END;
$$;


-- Transfer money
CREATE OR REPLACE FUNCTION transfer_money(
    p_from INT,
    p_to INT,
    p_amount NUMERIC
)
RETURNS BIGINT
LANGUAGE plpgsql
AS $$
DECLARE
    v_balance NUMERIC;
    v_from_status VARCHAR;
    v_to_status VARCHAR;
    v_transaction_id BIGINT;
BEGIN
    IF p_from = p_to OR p_amount <= 0 THEN
        RAISE EXCEPTION 'Invalid transfer details';
    END IF;

    PERFORM account_id
    FROM accounts
    WHERE account_id IN (p_from, p_to)
    ORDER BY account_id
    FOR UPDATE;

    IF (SELECT COUNT(*) FROM accounts
        WHERE account_id IN (p_from, p_to)) <> 2 THEN
        RAISE EXCEPTION 'Account not found';
    END IF;

    SELECT balance, status
    INTO v_balance, v_from_status
    FROM accounts
    WHERE account_id = p_from;

    SELECT status INTO v_to_status
    FROM accounts
    WHERE account_id = p_to;

    IF v_from_status <> 'ACTIVE'
       OR v_to_status <> 'ACTIVE' THEN
        RAISE EXCEPTION 'Account is not active';
    END IF;

    IF v_balance < p_amount THEN
        RAISE EXCEPTION 'Insufficient balance';
    END IF;

    UPDATE accounts
    SET balance = balance - p_amount
    WHERE account_id = p_from;

    UPDATE accounts
    SET balance = balance + p_amount
    WHERE account_id = p_to;

    INSERT INTO transactions
    (account_id, transaction_type, amount, related_account_id)
    VALUES (p_from, 'TRANSFER', p_amount, p_to)
    RETURNING transaction_id INTO v_transaction_id;

    INSERT INTO transactions
    (account_id, transaction_type, amount, related_account_id)
    VALUES (p_to, 'TRANSFER', p_amount, p_from);

    RETURN v_transaction_id;
END;
$$;


-- Update account status procedure
CREATE OR REPLACE PROCEDURE update_account_status(
    p_account_id INT,
    p_status VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_status NOT IN ('ACTIVE', 'INACTIVE', 'BLOCKED') THEN
        RAISE EXCEPTION 'Invalid account status';
    END IF;

    UPDATE accounts
    SET status = p_status
    WHERE account_id = p_account_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Account not found';
    END IF;
END;
$$;
