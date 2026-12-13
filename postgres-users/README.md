# PostgreSQL users, roles and passwords: the commands

For the video [psql: role "root" does not exist in Docker? PostgreSQL users, roles and passwords](https://youtu.be/LWTPqgWd6tY) (PostgreSQL, zero to hero, video 5). Blog post with the real output: [ckthedevopsguy.com/blog/pgusers/](https://ckthedevopsguy.com/blog/pgusers/)

No new files: this lesson uses the `shop` database and the tables from [`postgres-psql/shop.sql`](../postgres-psql/shop.sql). See [`postgres-joins/`](../postgres-joins/) step 1 if you need to load it.

You need Postgres running in Docker, as in [`postgres-docker/`](../postgres-docker/). Most commands run psql inside the container, so they are the same on Mac, Windows and Linux:

- **Mac**: Terminal. Open Docker Desktop first.
- **Windows**: PowerShell. Open Docker Desktop first. Type the long `docker run` on one line, without the `\`.
- **Linux**: a terminal. Permission denied from docker? Add yourself to the docker group (see `postgres-docker/`).

Step 6 connects from your own computer, so it needs psql installed there (see [`postgres-psql/`](../postgres-psql/)).

Two things look different in the video: the container is called `pgusers` (type `pg`), and connections from the computer use `-p 5433` because 5432 was taken on that machine. Yours use 5432, the default, so you can leave `-p` out.

```bash
docker start pg
```

## 1. role "root" does not exist

```bash
docker exec -it pg psql
docker exec -it pg psql -U postgress -d shop
docker exec -it pg psql -U postgres -d shop
```

The first fails with `role "root" does not exist`: without `-U`, psql uses the name of the user running it, and `docker exec` runs as root. The second is a typo: `role "postgress" does not exist`. The third connects.

```sql
\du
\q
```

One role, `postgres`, a superuser.

## 2. CREATE ROLE vs CREATE USER

```bash
docker exec -it pg psql -U postgres -d shop
```

```sql
CREATE ROLE reporting;
CREATE USER app WITH PASSWORD 'apppass';
\du
\q
```

Both print `CREATE ROLE`. `\du` shows `reporting` as `Cannot login`; `app` can log in. `apppass` is for practice only.

```bash
docker exec -it pg psql -U reporting -d shop
docker exec -it pg psql -U postgres -d shop
```

`role "reporting" is not permitted to log in`. As postgres:

```sql
ALTER ROLE reporting WITH LOGIN;
\q
```

## 3. Capital letters

```bash
docker exec -it pg psql -U postgres -d shop
```

```sql
CREATE ROLE Admin LOGIN;
\du
\q
```

```bash
docker exec -it pg psql -U Admin -d shop
docker exec -it pg psql -U admin -d shop
```

`\du` shows `admin`: unquoted names become lowercase. `-U Admin` gives `role "Admin" does not exist`; `-U admin` works. The prompt is `shop=>`, not `shop=#`: admin is not a superuser. `\q`.

## 4. GRANT

```bash
docker exec -it pg psql -U app -d shop
```

```sql
SELECT name FROM customers LIMIT 2;
\q
```

`permission denied for table customers`. As postgres, the owner of the tables:

```bash
docker exec -it pg psql -U postgres -d shop
```

```sql
GRANT SELECT ON customers TO app;
GRANT SELECT ON customers TO bob;
\c shop app
SELECT name FROM customers LIMIT 2;
SELECT * FROM orders LIMIT 1;
INSERT INTO customers (name) VALUES ('Gus');
\q
```

`GRANT`, then `role "bob" does not exist` (create a role before granting to it). As app, customers can be read (Asha, Ben); orders and the insert are still `permission denied`.

## 5. role "postgres" does not exist: POSTGRES_USER

A second, throwaway container:

```bash
docker run -d --name pgapp --hostname ckthedevopsguy \
  -e POSTGRES_PASSWORD=secret -e POSTGRES_USER=app postgres:19
docker exec -it pgapp psql -U postgres
docker exec -it pgapp psql -U app
```

Wait a few seconds after `docker run` (connection failed = still starting, run it again). `-U postgres` gives `role "postgres" does not exist`: with `POSTGRES_USER=app` the first role is `app`. `-U app` connects with the prompt `app=#`. Then `\q` and remove it:

```bash
docker rm -f -v pgapp
```

This removes only `pgapp` and its own volume. `pg` and `pgdata` are not touched.

## 6. Passwords from your own computer

Needs psql on your computer. Inside the container no password was asked; through the port it is.

```bash
psql -h localhost -U app -d shop
```

Type a wrong password first: `password authentication failed for user "app"`. Run it again with `apppass`: you are in. A warning that your psql is one major version older than the server is harmless here.

```sql
SELECT current_user;
\q
```

```bash
psql -h localhost -U bob -d shop
```

Any password gives `password authentication failed for user "bob"`, not "does not exist": from outside, Postgres doesn't say which roles exist. Still failing with the right password? Check the role name, and that no Postgres installed on your computer is answering on 5432 instead of Docker.

Change a password (nothing shows while typing, and it stays out of your history):

```bash
docker exec -it pg psql -U postgres -d shop
```

```sql
\password app
\q
```

```bash
psql -h localhost -U app -d shop
```

The old `apppass` now fails; the new password works.

Port note: `-p 5432:5432` opens the port to your network. On a shared network use `-p 127.0.0.1:5432:5432`, and a real password, not `secret`.

## Your turn

1. Connect without `-U` and read which role it asks for.
2. As postgres: `CREATE USER shopper;`, then `\password shopper`, then `\du`.
3. `\c shop shopper` and read `orders`. Denied?
4. As postgres, `GRANT SELECT ON orders TO shopper;` and try again.
5. From your computer: `psql -h localhost -U shopper -d shop` with the password.

## Tidy up

As postgres:

```sql
REVOKE SELECT ON orders FROM shopper;
DROP ROLE shopper;
\q
```

A role that still has grants can't be dropped until you revoke them. The roles from the video (reporting, app, admin) are harmless to keep. Then:

```bash
docker stop pg
```
