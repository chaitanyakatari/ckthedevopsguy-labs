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

## Video 6: back up and restore with pg_dump

For [Dropped a table by mistake? Back up and restore PostgreSQL in Docker with pg_dump](https://youtu.be/NALZ-UBNaBs) (video 6).

The video makes a backup of the `shop` database with one `pg_dump` command, drops the `orders` table on purpose, and brings it back. It uses the same [`shop.sql`](shop.sql) tables as above (`customers` with 5 rows, `orders` with 30): no new practice file. The backup files the video makes (`shop-backup.sql`, `backup.sql`) are written by the commands below.

### Before you start

- The course container `pg`, running, with the `shop` database loaded from `shop.sql` (section 1 above). On a Mac or Windows, open Docker Desktop first, then `docker start pg`.
- The container in the video is called `pgbackup`: wherever it types `pgbackup`, you type `pg`.
- The backup file lands in the folder your terminal is in (a new terminal starts in your home folder).
- **Windows**: the `>` and `<` signs work in Command Prompt. In PowerShell, use the `pg_dump -f` and `docker cp` way at the end of this section, for both the backup and the restore.

### Back up: pg_dump to a file

```bash
docker exec pg pg_dump -U postgres shop > shop-backup.sql
ls                               # Windows Command Prompt: dir
grep CREATE shop-backup.sql      # CREATE TABLE public.customers ... public.orders
grep COPY shop-backup.sql        # COPY public.customers ... COPY public.orders
grep -c COPY shop-backup.sql     # 2
```

Nothing prints for `pg_dump`: `>` sends its output into the file (an existing file is replaced). No `-it`: nobody types into it. On Windows, `findstr` does what `grep` does (`findstr COPY shop-backup.sql`). Check the file every time before you delete anything: with a wrong container name the file is empty, and an empty file is no backup.

### The mistake: DROP TABLE orders

```bash
docker exec -it pg psql -U postgres -d shop
```

```sql
DROP TABLE orders;
\dt
\q
```

`\dt` lists only `customers`. There is no undo.

### Restore: an empty database, then psql

```bash
docker exec -it pg psql -U postgres -d shop
```

```sql
DROP DATABASE shop;
\c postgres
DROP DATABASE shop;
CREATE DATABASE shop;
\q
```

The first `DROP DATABASE shop;` gives `ERROR:  cannot drop the currently open database`: you can't drop the database you're connected to. `\c postgres` moves to the `postgres` database (always there), and then it works.

```bash
docker exec -it pg psql -U postgres -d shop < shop-backup.sql
```

Refused: `cannot attach stdin to a TTY-enabled container because stdin is not a terminal` (some terminals say `the input device is not a TTY`). `-i` passes your input (here, the file) into the container; `-t` pretends there's a keyboard and a screen. With a file, use `-i` without `-t`:

```bash
docker exec -i pg psql -U postgres -d shop < shop-backup.sql
docker exec pg psql -U postgres -d shop -c "SELECT count(*) FROM orders;"
```

Lots of `SET` and `ALTER` lines are normal; look for `COPY 5` and `COPY 30`. The count is `30`: the orders are back.

### Restore twice: relation already exists

Run the same restore again, on top of the tables that are already there:

```bash
docker exec -i pg psql -U postgres -d shop < shop-backup.sql
```

You get `ERROR:  relation "orders" already exists`, `duplicate key value violates unique constraint`, and `multiple primary keys` errors: all the same cause. Nothing changed, because the primary keys refused the duplicate rows. Two fixes: restore into an empty database (as above), or make the backup with `--clean --if-exists`, so the file drops each table before creating it again:

```bash
docker exec pg pg_dump -U postgres --clean --if-exists shop > shop-backup.sql
grep DROP shop-backup.sql        # DROP TABLE IF EXISTS public.orders ... public.customers
docker exec -i pg psql -U postgres -d shop < shop-backup.sql
```

`COPY 5`, `COPY 30`, no errors. Careful: restoring a `--clean` backup on top throws away anything newer than the backup.

### Any terminal, PowerShell too: pg_dump -f and docker cp

PowerShell has no `<`, and its `>` can save the file in a format psql can't read. Save the file inside the container with `-f`, and copy it with `docker cp`. In Git Bash on Windows, type two slashes before `tmp` (`//tmp/backup.sql`) in every command here.

```bash
docker exec pg pg_dump -U postgres -f /tmp/backup.sql shop
docker cp pg:/tmp/backup.sql .
ls                               # backup.sql, on your computer (Windows: dir)
```

This file has no `--clean`, so restore it into an empty database, `shop2`:

```bash
docker exec pg psql -U postgres -c "CREATE DATABASE shop2;"
docker cp backup.sql pg:/tmp/backup.sql
docker exec pg psql -U postgres -d shop2 -f /tmp/backup.sql
```

`COPY 5`, `COPY 30`: restored, with no `>` or `<` anywhere.

### A backup that saves you

- A Docker volume is not a backup: `docker volume rm` deletes it, and the data with it.
- Keep a copy of the file somewhere else: another disk, or a cloud drive.
- Test the restore, into an empty database, like the video.
- Run `pg_dump` inside the container. An older `pg_dump` on your computer stops with `server version mismatch`.
- `pg_dump` saves one database, not the roles. `pg_dumpall` saves every database and the roles.

### When you see...

| Message | Fix |
|---|---|
| `cannot attach stdin to a TTY-enabled container` / `the input device is not a TTY` | `docker exec -i`, not `-it`, with `<` |
| `relation "x" already exists` | restore into an empty database, or `pg_dump --clean --if-exists` |
| `cannot drop the currently open database` | `\c postgres` first |
| `is being accessed by other users` | close the other psql windows first |
| `database "shop" does not exist` | `CREATE DATABASE shop;` then restore |
| `server version mismatch` | run `pg_dump` inside the container |
| `The '<' operator is reserved for future use` (PowerShell) | Command Prompt, or `pg_dump -f` and `docker cp` |

### Your turn

1. Back up `shop` to a file, and find it with `ls` (`dir` on Windows).
2. In psql: `DELETE FROM customers WHERE name = 'Eli';`
3. `\c postgres`, then `DROP DATABASE shop;` and `CREATE DATABASE shop;`
4. Restore the file with `docker exec -i` (PowerShell: the `docker cp` way).
5. Check Eli is back: `SELECT * FROM customers;`

Recorded on PostgreSQL 19 (the official `postgres:19` image) in Docker.

### Clean up

```bash
docker exec pg psql -U postgres -c "DROP DATABASE shop2;"   # the extra copy from the docker cp part
rm shop-backup.sql backup.sql                               # Windows Command Prompt: del shop-backup.sql backup.sql
docker stop pg
```
