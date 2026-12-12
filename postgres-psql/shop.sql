-- shop.sql: practice tables for "psql for beginners" (PostgreSQL, zero to hero)
-- Copy it into the container:   docker cp shop.sql pg:/shop.sql
-- Then, inside psql, connected to the database shop:   \i /shop.sql
CREATE TABLE customers (
    id    integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name  text NOT NULL,
    email text,
    city  text
);

CREATE TABLE orders (
    id          integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id integer NOT NULL,
    product     text NOT NULL,
    amount      numeric(8,2) NOT NULL,
    ordered_on  date NOT NULL
);

INSERT INTO customers (name, email, city) VALUES
    ('Asha',  'asha@example.com',  'Leeds'),
    ('Ben',   'ben@example.com',   'Austin'),
    ('Chen',  'chen@example.com',  'Toronto'),
    ('Dana',  'dana@example.com',  'Berlin'),
    ('Eli',   'eli@example.com',   'Pune');

INSERT INTO orders (customer_id, product, amount, ordered_on) VALUES
    (1, 'Keyboard',  49.00, '2026-11-02'), (2, 'Mouse',     19.50, '2026-11-02'),
    (3, 'Monitor',  189.00, '2026-11-03'), (4, 'Laptop',   899.00, '2026-11-04'),
    (5, 'Cable',      6.99, '2026-11-05'), (1, 'Headset',   59.00, '2026-11-06'),
    (2, 'Webcam',    45.00, '2026-11-07'), (3, 'Keyboard',  49.00, '2026-11-08'),
    (4, 'Mouse',     19.50, '2026-11-09'), (5, 'Monitor',  189.00, '2026-11-10'),
    (1, 'Dock',     129.00, '2026-11-11'), (2, 'Cable',      6.99, '2026-11-12'),
    (3, 'Headset',   59.00, '2026-11-13'), (4, 'Webcam',    45.00, '2026-11-14'),
    (5, 'Keyboard',  49.00, '2026-11-15'), (1, 'Mouse',     19.50, '2026-11-16'),
    (2, 'Laptop',   899.00, '2026-11-17'), (3, 'Cable',      6.99, '2026-11-18'),
    (4, 'Dock',     129.00, '2026-11-19'), (5, 'Headset',   59.00, '2026-11-20'),
    (1, 'Webcam',    45.00, '2026-11-21'), (2, 'Keyboard',  49.00, '2026-11-22'),
    (3, 'Mouse',     19.50, '2026-11-23'), (4, 'Monitor',  189.00, '2026-11-24'),
    (5, 'Dock',     129.00, '2026-11-25'), (1, 'Cable',      6.99, '2026-11-26'),
    (2, 'Headset',   59.00, '2026-11-27'), (3, 'Laptop',   899.00, '2026-11-28'),
    (4, 'Keyboard',  49.00, '2026-11-29'), (5, 'Webcam',    45.00, '2026-11-30');
