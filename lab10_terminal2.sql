BEGIN;

DELETE FROM products
WHERE shop = 'Joe''s Shop';

INSERT INTO products (shop, product, price)
VALUES ('Joe''s Shop', 'Fanta', 3.50);

COMMIT;

SELECT * FROM products;

COMMIT;




BEGIN;

DELETE FROM products
WHERE shop = 'Joe''s Shop';

INSERT INTO products (shop, product, price) VALUES
    ('Joe''s Shop', 'Coke', 2.50),
    ('Joe''s Shop', 'Pepsi', 3.00);

COMMIT;


BEGIN;

DELETE FROM products
WHERE shop = 'Joe''s Shop';

INSERT INTO products (shop, product, price)
VALUES ('Joe''s Shop', 'Fanta', 3.50);

COMMIT;




BEGIN;

INSERT INTO products (shop, product, price)
VALUES ('Joe''s Shop', 'Sprite', 4.00);

COMMIT;

SELECT * FROM products;




BEGIN;

UPDATE products
SET price = 99.99
WHERE product = 'Fanta';

SELECT * FROM products;

ROLLBACK;

SELECT * FROM products;




BEGIN TRANSACTION ISOLATION LEVEL READ COMMITTED;

SELECT balance FROM accounts
WHERE name = 'Bob';


UPDATE accounts
SET balance = balance - 400
WHERE name = 'Bob'
AND balance >= 400;


SELECT * FROM accounts WHERE name = 'Bob';

COMMIT;






BEGIN;

DELETE FROM products
WHERE shop = 'Joe''s Shop';

INSERT INTO products (shop, product, price)
VALUES ('Joe''s Shop', 'Fanta', 3.50);

COMMIT;

SELECT * FROM products;