CREATE DATABASE labwork10;


SELECT current_database();

-- 3.1 Setup: Create Test Database

CREATE TABLE accounts (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    balance DECIMAL(10, 2) DEFAULT 0.00
);

CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    shop VARCHAR(100) NOT NULL,
    product VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL
);


INSERT INTO accounts (name, balance) VALUES
    ('Alice', 1000.00),
    ('Bob', 500.00),
    ('Wally', 750.00);

INSERT INTO products (shop, product, price) VALUES
    ('Joe''s Shop', 'Coke', 2.50),
    ('Joe''s Shop', 'Pepsi', 3.00);

SELECT * FROM accounts;
SELECT * FROM products;

-- 3.2 Task 1: Basic Transaction with COMMIT

BEGIN;

UPDATE accounts
SET balance = balance - 100.00
WHERE name = 'Alice';

UPDATE accounts
SET balance = balance + 100.00
WHERE name = 'Bob';

COMMIT;

SELECT * FROM accounts;

-- What are the balances of Alice and Bob after the transaction?
-- After the transaction, Alice's balance is $900.00, and Bob's balance is $600.00.
-- Wally's balance remains unchanged at $750.00.


-- Why is it important to group these two UPDATE statements in a single transaction?
-- It is important because both operations must be executed as a single logical unit.
-- If one operation fails, the entire transaction can be rolled back.
-- This ensures atomicity and maintains database consistency.


-- What would happen if the system crashed between the two UPDATE statements without a transaction?
-- If the first UPDATE was committed before the system crashed,
-- $100 would be deducted from Alice's account, but Bob would not receive the money.
-- This would result in inconsistent data and a loss of $100 from the total account balances.



-- 3.3 Task 2: Using ROLLBACK

BEGIN;

UPDATE accounts
SET balance = balance - 500.00
WHERE name = 'Alice';

SELECT * FROM accounts WHERE name = 'Alice';

ROLLBACK;

SELECT * FROM accounts WHERE name = 'Alice';


-- What was Alice's balance after the UPDATE but before ROLLBACK?
-- Alice's balance was $300.00 because $500.00 was deducted from her original balance of $800.00.


-- What is Alice's balance after ROLLBACK?
-- Alice's balance is $800.00 because ROLLBACK cancels all uncommitted changes made during the transaction.


-- In what situations would you use ROLLBACK in a real application?
-- ROLLBACK can be used when a payment fails, an incorrect amount is transferred, an error occurs, or a user cancels an operation.
-- It helps maintain database consistency by undoing unwanted changes.



-- 3.4 Task 3: Working with SAVEPOINTs

BEGIN;

UPDATE accounts
SET balance = balance - 100.00
WHERE name = 'Alice';

SAVEPOINT my_savepoint;

UPDATE accounts
SET balance = balance + 100.00
WHERE name = 'Bob';

SELECT * FROM accounts ORDER BY id;

ROLLBACK TO my_savepoint;

SELECT * FROM accounts ORDER BY id;

UPDATE accounts
SET balance = balance + 100.00
WHERE name = 'Wally';

COMMIT;

SELECT * FROM accounts ORDER BY id;


-- After COMMIT, what are the balances of Alice, Bob, and Wally?
-- After COMMIT, Alice's balance is $700.00, Bob's balance is $700.00, and Wally's balance is $850.00.


-- Was Bob's account ever credited? Why or why not in the final state?
-- Yes, Bob's account was temporarily credited with $100.00.
-- However, the ROLLBACK TO statement cancelled this operation because it was performed after the SAVEPOINT.
-- Therefore, Bob's balance remained unchanged in the final state.


-- What is the advantage of using SAVEPOINT over starting a new transaction?**
-- SAVEPOINT allows us to undo specific operations without cancelling the entire transaction.
-- It preserves the previous operations and allows the transaction to continue, making error handling more flexible and efficient.


-- 3.5 Task 4: Scenario A

BEGIN TRANSACTION ISOLATION LEVEL READ COMMITTED;

SELECT * FROM products
WHERE shop = 'Joe''s Shop';

SELECT * FROM products
WHERE shop = 'Joe''s Shop';

COMMIT;



-- Task 4: Scenario B

BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;

SELECT * FROM products
WHERE shop = 'Joe''s Shop';


SELECT * FROM products
WHERE shop = 'Joe''s Shop';


COMMIT;

SELECT * FROM products
WHERE shop = 'Joe''s Shop';


-- In Scenario A, what data does Terminal 1 see before and after Terminal 2 commits?
-- Before Terminal 2 commits, Terminal 1 sees Coke with a price of $2.50 and Pepsi with a price of $3.00.
-- After Terminal 2 commits, Terminal 1 sees Fanta with a price of $3.50 because the READ COMMITTED isolation level allows each query to access the latest committed data.


-- In Scenario B, what data does Terminal 1 see?
-- Terminal 1 sees Coke and Pepsi both before and after Terminal 2 commits.
-- The SERIALIZABLE isolation level provides a consistent snapshot throughout the transaction.
-- After Terminal 1 completes its transaction, a new query can see Fanta.


-- Explain the difference in behavior between READ COMMITTED and SERIALIZABLE.
-- READ COMMITTED allows a transaction to see newly committed changes made by other transactions between SQL statements.
-- SERIALIZABLE provides a higher level of isolation and ensures that concurrent transactions behave as if they were executed sequentially.
-- It prevents dirty reads, non-repeatable reads, phantom reads, and serialization anomalies, but may introduce additional overhead or require transactions to be retried.



-- 3.6 Task 5: Phantom Read Demonstration

BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;

SELECT MAX(price), MIN(price)
FROM products
WHERE shop = 'Joe''s Shop';


SELECT MAX(price), MIN(price)
FROM products
WHERE shop = 'Joe''s Shop';

COMMIT;

SELECT MAX(price), MIN(price)
FROM products
WHERE shop = 'Joe''s Shop';


-- Does Terminal 1 see the new product inserted by Terminal 2?
-- No, Terminal 1 does not see the newly inserted product during the transaction
-- because PostgreSQL's REPEATABLE READ isolation level maintains a consistent snapshot of the database.
-- The new product becomes visible after Terminal 1 commits its transaction.


-- What is a phantom read?
-- A phantom read occurs when a transaction executes the same query twice and receives a
-- different set of rows because another transaction has inserted or deleted records that satisfy the query conditions.


-- Which isolation level prevents phantom reads?
-- According to the SQL standard, SERIALIZABLE prevents phantom reads.
-- However, in PostgreSQL, both REPEATABLE READ and SERIALIZABLE prevent phantom reads.




-- 3.7 Task 6: Dirty Read Demonstration

BEGIN TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

SELECT * FROM products
WHERE shop = 'Joe''s Shop';

SELECT * FROM products
WHERE shop = 'Joe''s Shop';

SELECT * FROM products
WHERE shop = 'Joe''s Shop';

COMMIT;

-- Did Terminal 1 see the price of 99.99? Why is this problematic?
-- No, Terminal 1 did not see the price of $99.99 because PostgreSQL treats READ UNCOMMITTED as READ COMMITTED and prevents dirty reads.
-- Reading uncommitted data would be problematic because the changes could be rolled back, causing other transactions to use incorrect or temporary information.


-- What is a dirty read?**
-- A dirty read occurs when one transaction reads uncommitted changes made by another transaction.
-- If the second transaction rolls back its changes, the first transaction has read data that was never permanently saved in the database.


-- Why should READ UNCOMMITTED be avoided in most applications?
-- READ UNCOMMITTED should generally be avoided in database systems that allow dirty reads because it can expose temporary and incorrect data.
-- This may lead to inaccurate calculations, incorrect decisions, and unreliable results.
-- In PostgreSQL, this isolation level behaves like READ COMMITTED, so dirty reads are prevented.



-- 4. Independent Exercises

-- Exercise 1: Transfer with error handling

BEGIN;

DO $$
DECLARE
    bob_balance DECIMAL(10, 2);
BEGIN
    SELECT balance INTO bob_balance
    FROM accounts
    WHERE name = 'Bob'
    FOR UPDATE;

    IF bob_balance >= 200.00 THEN

        UPDATE accounts
        SET balance = balance - 200.00
        WHERE name = 'Bob';

        UPDATE accounts
        SET balance = balance + 200.00
        WHERE name = 'Wally';

        RAISE NOTICE 'Transfer successful';

    ELSE
        RAISE EXCEPTION 'Insufficient funds';
    END IF;
END;
$$;

COMMIT;

SELECT * FROM accounts ORDER BY id;


BEGIN;

DO $$
DECLARE
    bob_balance DECIMAL(10, 2);
BEGIN
    SELECT balance INTO bob_balance
    FROM accounts
    WHERE name = 'Bob'
    FOR UPDATE;

    IF bob_balance >= 1000.00 THEN

        UPDATE accounts
        SET balance = balance - 1000.00
        WHERE name = 'Bob';

        UPDATE accounts
        SET balance = balance + 1000.00
        WHERE name = 'Wally';

        RAISE NOTICE 'Transfer successful';

    ELSE
        RAISE EXCEPTION 'Insufficient funds';
    END IF;
END;
$$;

ROLLBACK;

SELECT * FROM accounts ORDER BY id;



-- Exercise 2: Multiple SAVEPOINTs

BEGIN;

INSERT INTO products (shop, product, price)
VALUES ('Joe''s Shop', 'Water', 1.50);

SAVEPOINT sp1;

SELECT * FROM products ORDER BY id;


UPDATE products
SET price = 2.50
WHERE product = 'Water';

SAVEPOINT sp2;

SELECT * FROM products ORDER BY id;


DELETE FROM products
WHERE product = 'Water';

SELECT * FROM products ORDER BY id;


ROLLBACK TO sp1;

SELECT * FROM products ORDER BY id;


COMMIT;

SELECT * FROM products ORDER BY id;





-- Exercise 3: Scenario A

BEGIN TRANSACTION ISOLATION LEVEL READ COMMITTED;

SELECT balance FROM accounts
WHERE name = 'Bob';

UPDATE accounts
SET balance = balance - 400
WHERE name = 'Bob'
AND balance >= 400;

SELECT * FROM accounts WHERE name = 'Bob';

COMMIT;



-- Exercise 4
DELETE FROM products
WHERE shop = 'Joe''s Shop';

INSERT INTO products (shop, product, price)
VALUES
    ('Joe''s Shop', 'Coke', 2.50),
    ('Joe''s Shop', 'Pepsi', 3.00);

SELECT * FROM products;



SELECT MAX(price)
FROM products
WHERE shop = 'Joe''s Shop';


SELECT MIN(price)
FROM products
WHERE shop = 'Joe''s Shop';

