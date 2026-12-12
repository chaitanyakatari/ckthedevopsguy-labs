# SQL for beginners on PostgreSQL: the statements

For the video [SQL for beginners on PostgreSQL: UPDATE without WHERE, quotes, and how to undo with ROLLBACK](https://youtu.be/P6SzM2hcSn8) (PostgreSQL, zero to hero, video 3). Blog post with the real output: [ckthedevopsguy.com/blog/pgsql/](https://ckthedevopsguy.com/blog/pgsql/)

Files: [`products.sql`](products.sql), the `products` table from the video with its 7 good rows. You only need it if you want to skip the typing (see the end of step 2).

You need Postgres running in Docker with a database called `shop`, as in [`postgres-docker/`](../postgres-docker/) and [`postgres-psql/`](../postgres-psql/). psql runs inside the container, so every statement below is the same on Mac, Windows and Linux:

- **Mac**: Terminal. Open Docker Desktop first.
- **Windows**: PowerShell. Open Docker Desktop first. Type the long `docker run` on one line, without the `\`.
- **Linux**: a terminal. Permission denied from docker? Add yourself to the docker group (see `postgres-docker/`).

The first minute of the video (the UPDATE that sets every price to 0) is only to watch. Start here.

## 1. Connect

Did the last video? Start the container and connect straight to `shop`:

```bash
docker start pg
docker exec -it pg psql -U postgres -d shop
```

Starting fresh? Run the container from the first video, connect, and make the database once:

```bash
docker run -d --name pg --hostname ckthedevopsguy -e POSTGRES_PASSWORD=secret \
  -v pgdata:/var/lib/postgresql -p 5432:5432 postgres:19
docker exec -it pg psql -U postgres
```

```sql
CREATE DATABASE shop;
\c shop
```

The prompt should be `shop=#`. Use `docker exec -it pg psql -U postgres -d shop` each time you come back.

## 2. CREATE TABLE and INSERT

```sql
CREATE TABLE products (
  id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name text NOT NULL,
  price numeric(8,2) NOT NULL,
  stock integer NOT NULL DEFAULT 0
);
\d products
```

Enter only starts a new line; nothing runs until the `;`. While the bracket is open the prompt is `shop(#`. You should see `CREATE TABLE`, then four columns, all `not null`.

```sql
INSERT INTO products (name, price, stock) VALUES ('Keyboard', 49.00, 10);
INSERT INTO products (name, price, stock) VALUES
  ('Mouse', 19.50, 25),
  ('Monitor', 189.00, 4),
  ('Cable', 6.99, 100);
SELECT * FROM products;
INSERT INTO products (name, price) VALUES ('Webcam', 45.00);
```

`INSERT 0 1`, then `INSERT 0 3` (the second number is the rows added; the 0 is always 0). The webcam gets stock 0 from the default.

Rather not type it all? Instead of this step, leave psql with `\q`, open a terminal in the folder where you saved the file (`cd ~/Downloads` on Mac and Linux, `cd $HOME\Downloads` in PowerShell) and run:

```bash
docker cp products.sql pg:/products.sql
docker exec -it pg psql -U postgres -d shop
```

```sql
\i /products.sql
```

That loads all 7 rows, so skip the good inserts in step 3. `relation "products" already exists` means the table is already there.

## 3. The INSERT mistakes

```sql
INSERT INTO products (name) VALUES ('Dock');
INSERT INTO products (name, price) VALUES (Dock, 129.00);
INSERT INTO products (name, price) VALUES ("Dock", 129.00);
INSERT INTO products (name, price) VALUES ('Dock', 129.00);
```

The first three fail: `violates not-null constraint` (no price), `column "dock" does not exist` (no quotes), `column "Dock" does not exist` (double quotes). The fourth works: text goes in single quotes.

```sql
INSERT INTO products (name, price) VALUES ('Kid's mouse', 12.00);
```

Nothing happens and the prompt becomes `shop'#`: a quote is still open. Press Ctrl+C (Control on a Mac too). Then type the apostrophe twice:

```sql
INSERT INTO products (name, price) VALUES ('Kid''s mouse', 12.00);
SELECT * FROM products;
```

Seven rows. The ids jump from 5 to 7: the failed insert used up 6. That is normal.

## 4. SELECT: WHERE, ORDER BY, LIMIT

```sql
SELECT name, price FROM products;
SELECT * FROM products WHERE price > 40;
SELECT * FROM products WHERE name = 'Mouse';
SELECT * FROM products WHERE name = 'mouse';
SELECT * FROM products ORDER BY price DESC;
SELECT * FROM products ORDER BY price LIMIT 2;
```

`'mouse'` with a small m gives `(0 rows)`: text must match exactly. The last one gives the two cheapest, Cable and Kid's mouse.

## 5. UPDATE, and undo with BEGIN and ROLLBACK

```sql
UPDATE products SET price = 17.99 WHERE name = 'Mouse';
SELECT * FROM products;
```

`UPDATE 1`. The mouse may now be at the bottom: without `ORDER BY`, rows have no fixed order.

```sql
BEGIN;
UPDATE products SET stock = 0;
SELECT * FROM products;
ROLLBACK;
SELECT * FROM products;
```

After `BEGIN` the prompt is `shop=*#`. The update without `WHERE` says `UPDATE 7`, every row. `ROLLBACK` undoes it and the stock is back. `COMMIT;` instead would have saved it. Without `BEGIN` there is no undo. If the prompt shows `shop=!#`, there was an error inside the transaction: type `ROLLBACK;` and start again.

## 6. DELETE

```sql
DELETE FROM products WHERE name = 'Cable';
DELETE FROM products WHERE price > 500;
SELECT * FROM products;
```

`DELETE 1`, then `DELETE 0` (nothing matched, not an error). Six rows left.

## 7. Table names: Users vs users

```sql
CREATE TABLE Users (id integer);
\dt
SELECT * FROM "Users";
SELECT * FROM users;
DROP TABLE users;
\q
```

`\dt` shows `users` in lower case. `"Users"` in double quotes gives `relation "Users" does not exist`. Use lowercase names and no quotes. `DROP TABLE` removes the table and its data: no undo.

## Your turn

Connect again, then in `shop`:

1. Create a table `books` with an identity `id`, a required `title` and a `price`.
2. Insert three books in one `INSERT`.
3. Find the cheapest book with `ORDER BY` and `LIMIT`.
4. `BEGIN;`, update every price, look, then `ROLLBACK;`.
5. Delete one book by its title.

## Done for today

```bash
docker stop pg
```

Next time `docker start pg`: the data stays in the volume. Keep it: the next video uses the customers and orders tables from [`postgres-psql/`](../postgres-psql/).
