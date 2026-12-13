# SQL joins on PostgreSQL: the queries

For the video [Why did my SQL JOIN drop a row? INNER vs LEFT JOIN on PostgreSQL](https://youtu.be/WQi7T4W8-3w) (PostgreSQL, zero to hero, video 4). Blog post with the real output: [ckthedevopsguy.com/blog/pgjoins/](https://ckthedevopsguy.com/blog/pgjoins/)

No new files: this lesson uses the `customers` and `orders` tables from [`postgres-psql/shop.sql`](../postgres-psql/shop.sql) (5 customers, 30 orders).

You need Postgres running in Docker with the `shop` database, as in [`postgres-docker/`](../postgres-docker/) and [`postgres-psql/`](../postgres-psql/). psql runs inside the container, so every statement below is the same on Mac, Windows and Linux:

- **Mac**: Terminal. Open Docker Desktop first.
- **Windows**: PowerShell. Open Docker Desktop first.
- **Linux**: a terminal. Permission denied from docker? Add yourself to the docker group (see `postgres-docker/`).

The container in the video is called `pgjoins`. It is the same Postgres: type `pg` wherever the video shows `pgjoins`.

## 1. Connect

```bash
docker start pg
docker exec -it pg psql -U postgres -d shop
```

No `customers` table? Save `shop.sql`, leave psql with `\q`, open a terminal in that folder (`cd ~/Downloads` on Mac and Linux, `cd $HOME\Downloads` in PowerShell) and load it:

```bash
docker cp shop.sql pg:/shop.sql
docker exec -it pg psql -U postgres -d shop
```

```sql
\i /shop.sql
```

`database "shop" does not exist`? Connect without `-d shop`, run `CREATE DATABASE shop;` and `\c shop`, then `\i /shop.sql`.

Then, every time you connect:

```sql
\pset pager off
```

`Pager usage is off.` Long results now scroll instead of opening the pager. It lasts until `\q`.

## 2. The two tables

```sql
SELECT * FROM orders WHERE id <= 3;
SELECT * FROM customers;
```

Each order has a `customer_id`; it matches the `id` of a customer (2 is Ben).

## 3. JOIN ... ON, ambiguous columns, aliases

```sql
SELECT customers.name, orders.product, orders.amount
FROM orders
JOIN customers ON customers.id = orders.customer_id
WHERE orders.id <= 5;

SELECT id, name, product
FROM orders JOIN customers ON customers.id = orders.customer_id;

SELECT c.name, o.product, o.amount
FROM orders o
JOIN customers c ON c.id = o.customer_id
WHERE o.id <= 5;

SELECT * FROM orders JOIN customers;
```

Press Enter at the end of each line; psql runs it at the `;`. The second query fails with `column reference "id" is ambiguous` (both tables have `id`: write `o.id` or `c.id`). The last fails with `syntax error at or near ";"`: the `ON` is missing.

## 4. INNER JOIN drops Fay, LEFT JOIN keeps her

```sql
SELECT c.name, o.product
FROM customers c
JOIN orders o ON o.customer_id = c.id
ORDER BY c.name;

INSERT INTO customers (name, email, city)
VALUES ('Fay', 'fay@example.com', 'Lagos');

SELECT c.name, o.product
FROM customers c
JOIN orders o ON o.customer_id = c.id
ORDER BY c.name;

SELECT c.name, o.product
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id
ORDER BY c.name;
```

`(30 rows)` both times with `JOIN`: Fay has no orders, so she is left out. `LEFT JOIN` gives `(31 rows)`, Fay last with an empty product (NULL).

## 5. Customers who never ordered: IS NULL

```sql
SELECT c.name
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id
WHERE o.id IS NULL;

SELECT c.name
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id
WHERE o.id = NULL;
```

`IS NULL` returns Fay. `= NULL` returns `(0 rows)` and no error: nothing is ever equal to NULL.

## 6. FULL JOIN and RIGHT JOIN

```sql
INSERT INTO orders (customer_id, product, amount, ordered_on)
VALUES (99, 'Mouse', 19.50, '2026-12-01');

SELECT c.name, o.product
FROM customers c
FULL JOIN orders o ON o.customer_id = c.id
ORDER BY c.name;

SELECT c.name, o.product
FROM customers c
RIGHT JOIN orders o ON o.customer_id = c.id
ORDER BY c.name;
```

There is no customer 99, but the insert works: these tables have no foreign key. `FULL JOIN` gives `(32 rows)`: Fay with no product, and a Mouse with no name at the bottom. `RIGHT JOIN` gives `(31 rows)`: every order, and no Fay.

## Your turn

Connect, turn the pager off, then in `shop`:

1. Add a customer with no orders (yourself, maybe).
2. `JOIN`: every order with its customer's city.
3. `LEFT JOIN`: find your customer, with an empty product.
4. Find all customers who never ordered.
5. Add an order for customer 100 and run a `FULL JOIN`.

## Tidy up

```sql
DELETE FROM orders WHERE customer_id IN (99, 100);
DELETE FROM customers WHERE name = 'Fay';
\q
```

Delete your own test customers by name the same way. Then:

```bash
docker stop pg
```

Keep the volume: the next video, users, roles and passwords, uses the same `shop` database ([`postgres-users/`](../postgres-users/)).
