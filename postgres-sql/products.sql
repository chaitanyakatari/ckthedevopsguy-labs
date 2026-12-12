-- products.sql: the products table from "SQL for beginners on PostgreSQL" (PostgreSQL, zero to hero)
-- Copy it into the container:   docker cp products.sql pg:/products.sql
-- Then, inside psql, connected to the database shop:   \i /products.sql
CREATE TABLE products (
    id    integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name  text NOT NULL,
    price numeric(8,2) NOT NULL,
    stock integer NOT NULL DEFAULT 0
);

INSERT INTO products (name, price, stock) VALUES ('Keyboard', 49.00, 10);

INSERT INTO products (name, price, stock) VALUES
    ('Mouse', 19.50, 25),
    ('Monitor', 189.00, 4),
    ('Cable', 6.99, 100);

INSERT INTO products (name, price) VALUES ('Webcam', 45.00);
INSERT INTO products (name, price) VALUES ('Dock', 129.00);
INSERT INTO products (name, price) VALUES ('Kid''s mouse', 12.00);
