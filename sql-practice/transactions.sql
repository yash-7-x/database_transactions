
-- =====================================================
-- DAY 11: DATABASE TRANSACTIONS
-- PROJECT: BANK TRANSACTION SIMULATOR
-- DATABASE: ecommerce_db
-- TECHNOLOGY: POSTGRESQL
-- =====================================================


-- =====================================================
-- SECTION 1: CREATE BANK ACCOUNTS TABLE
-- =====================================================

DROP TABLE IF EXISTS bank_accounts;

CREATE TABLE bank_accounts (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    account_holder VARCHAR(100) NOT NULL,
    balance NUMERIC(12,2) NOT NULL
        CHECK (balance >= 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- =====================================================
-- SECTION 2: INSERT SAMPLE ACCOUNTS
-- =====================================================

INSERT INTO bank_accounts (account_holder, balance)
VALUES
    ('Rahul', 10000.00),
    ('Aman', 5000.00),
    ('Priya', 8000.00);


-- Display all accounts

SELECT * FROM bank_accounts
ORDER BY id;


-- =====================================================
-- SECTION 3: SUCCESSFUL TRANSACTION
-- Transfer 3000 from Rahul to Aman
-- =====================================================

BEGIN;

-- Deduct 3000 from Rahul only if sufficient balance exists

UPDATE bank_accounts
SET balance = balance - 3000
WHERE id = 1
AND balance >= 3000;

-- Credit 3000 to Aman

UPDATE bank_accounts
SET balance = balance + 3000
WHERE id = 2;

-- Commit both operations

COMMIT;


-- Verify transaction

SELECT * FROM bank_accounts
ORDER BY id;


-- Expected balances:
-- Rahul: 7000
-- Aman: 8000
-- Priya: 8000


-- =====================================================
-- SECTION 4: ROLLBACK DEMONSTRATION
-- =====================================================

BEGIN;

-- Deduct 2000 from Rahul

UPDATE bank_accounts
SET balance = balance - 2000
WHERE id = 1;

-- Simulate an error or failure.

-- Cancel the entire transaction.

ROLLBACK;


-- Verify that Rahul's balance is unchanged

SELECT * FROM bank_accounts
WHERE id = 1;


-- =====================================================
-- SECTION 5: CONSTRAINT VALIDATION
-- =====================================================

-- The following statement should fail because
-- balance cannot be negative.

-- Run separately to observe the CHECK constraint error.

-- UPDATE bank_accounts
-- SET balance = -500
-- WHERE id = 1;


-- Verify account balances

SELECT
    account_holder,
    balance
FROM bank_accounts
ORDER BY id;


-- =====================================================
-- SECTION 6: SAFE MONEY TRANSFER
-- Checks that both accounts exist and source
-- account has enough money before committing.
-- =====================================================

DO $$
DECLARE
    source_rows INTEGER;
    destination_rows INTEGER;
    transfer_amount NUMERIC(12,2) := 1000.00;
BEGIN

    -- Deduct money from source account

    UPDATE bank_accounts
    SET balance = balance - transfer_amount
    WHERE id = 1
    AND balance >= transfer_amount;

    GET DIAGNOSTICS source_rows = ROW_COUNT;

    IF source_rows <> 1 THEN
        RAISE EXCEPTION
            'Transfer failed: source account missing or insufficient balance';
    END IF;


    -- Add money to destination account

    UPDATE bank_accounts
    SET balance = balance + transfer_amount
    WHERE id = 2;

    GET DIAGNOSTICS destination_rows = ROW_COUNT;

    IF destination_rows <> 1 THEN
        RAISE EXCEPTION
            'Transfer failed: destination account does not exist';
    END IF;

    RAISE NOTICE 'Transfer completed successfully';

END $$;


-- Verify balances after safe transfer

SELECT * FROM bank_accounts
ORDER BY id;


-- =====================================================
-- SECTION 7: READ COMMITTED ISOLATION
-- =====================================================

BEGIN;

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

SELECT
    account_holder,
    balance
FROM bank_accounts
WHERE id = 1;

-- Run another SELECT after committing an update
-- from a second Query Tool session.

SELECT
    account_holder,
    balance
FROM bank_accounts
WHERE id = 1;

COMMIT;


-- =====================================================
-- SECTION 8: REPEATABLE READ ISOLATION
-- =====================================================

BEGIN;

SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;

SELECT
    account_holder,
    balance
FROM bank_accounts
WHERE id = 1;

-- In another Query Tool session:
-- Update Rahul's balance and COMMIT.
--
-- Run the following SELECT again in this session.
-- It should continue showing the original snapshot.

SELECT
    account_holder,
    balance
FROM bank_accounts
WHERE id = 1;

COMMIT;


-- =====================================================
-- SECTION 9: SERIALIZABLE ISOLATION
-- =====================================================

BEGIN;

SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

SELECT SUM(balance) AS total_bank_balance
FROM bank_accounts;

-- Perform concurrent transactions in another session
-- to experiment with serialization conflicts.

COMMIT;


-- =====================================================
-- SECTION 10: FINAL ACCOUNT REPORT
-- =====================================================

SELECT
    id,
    account_holder,
    balance,
    created_at
FROM bank_accounts
ORDER BY id;


-- =====================================================
-- SECTION 11: VERIFY TOTAL BANK BALANCE
-- =====================================================

SELECT
    SUM(balance) AS total_money_in_bank
FROM bank_accounts;


-- =====================================================
-- END OF DAY 11 TRANSACTION LAB
-- =====================================================
