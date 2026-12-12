# psql for beginners: the commands

For the video [psql for beginners: show tables, describe a table, switch database, exit](https://youtu.be/VQY5z9INyF4) (PostgreSQL, zero to hero, video 2). Blog post with the real output: [ckthedevopsguy.com/blog/pgpsql/](https://ckthedevopsguy.com/blog/pgpsql/)

Files: [`shop.sql`](shop.sql), two practice tables (`customers` with 5 rows, `orders` with 30). Download it and save it in your Downloads folder.

You need Postgres running in Docker, as in [`postgres-docker/`](../postgres-docker/). psql runs inside the container, so every command below is the same on Mac, Windows and Linux:

- **Mac**: Terminal, `cd ~/Downloads`
- **Windows**: PowerShell, `cd $HOME\Downloads`. Type the long `docker run` on one line, without the `\`.
- **Linux**: a terminal, `cd ~/Downloads`. Permission denied from docker? Add yourself to the docker group (see `postgres-docker/`).

## 1. Start Postgres and load shop.sql

```bash
docker run -d --name pg --hostname ckthedevopsguy -e POSTGRES_PASSWORD=secret \
  -v pgdata:/var/lib/postgresql -p 5432:5432 postgres:19
docker cp shop.sql pg:/shop.sql
docker exec -it pg psql -U postgres
```

Name `/pg` already in use? Your container from last time still exists: `docker start pg` instead of `docker run`. Inside psql, once:

```sql
CREATE DATABASE shop;
\c shop
\i /shop.sql
\q
```

You should see `CREATE TABLE` twice, `INSERT 0 5` and `INSERT 0 30`. `database "shop" already exists` is fine; `relation "customers" already exists` means the file already ran.

## 2. Where am I?

```bash
docker exec -it pg psql -U postgres -d shop
```

```sql
\conninfo
\l
\x
\l
\x
\q
```

`\l` lists databases. `(END)` or a `:` at the bottom is the pager: Space for more, `q` to leave. `\x` switches expanded display on and off.

## 3. Show tables and describe a table

```bash
docker exec -it pg psql -U postgres
```

```sql
\dt
\c shop
\dt
\d customers
\d orders
\d cu
```

The first `\dt` says `Did not find any tables.`: you are in the `postgres` database. After `\c shop` it lists `customers` and `orders`. For the last line, press Tab after `cu` and psql completes `customers`; Enter runs it.

## 4. Rows, help and exit

```sql
SELECT * FROM customers;
SELECT * FROM orders;
help
\h DROP TABLE
\?
\q
```

`orders` opens the pager: Space, then `q`. `\h DROP TABLE` only shows help. Other ways out of psql: `exit`, `quit`, Ctrl+D. With a half-typed query (prompt `shop-#`), `exit` prints `Use \q to quit.`: Ctrl+C clears the query, `\q` always works.

## 5. psql on your own computer (optional)

Needs psql installed (see `postgres-docker/`) and a container started with `-p 5432:5432`. The password is `secret`, from the first start.

```bash
psql -h localhost -U postgres -d shop
```

## Coming from MySQL?

| MySQL | psql |
|---|---|
| `SHOW DATABASES;` | `\l` |
| `USE shop;` | `\c shop` |
| `SHOW TABLES;` | `\dt` |
| `DESCRIBE customers;` | `\d customers` |
| `exit` | `\q` |

## Done for today

```bash
docker stop pg
```

Next time `docker start pg`: the data stays in the volume. Keep it for the next video.
