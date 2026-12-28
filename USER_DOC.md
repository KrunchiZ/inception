# User documentation

This guide explains how to use and manage the Inception website. Run all `make` commands from the root of the repository.

## What the stack provides

| Service | What it does for you | Address |
|---|---|---|
| WordPress site | The main website | `https://kchiang.42.fr` |
| WordPress admin panel | Write posts, manage users and settings | `https://kchiang.42.fr/wp-admin` |
| Adminer | View and edit the database | `http://kchiang.42.fr:8080` |
| Static website | A separate small website | `http://kchiang.42.fr:8081` |

NGINX, MariaDB, Redis and the backup service run in the background and have no page of their own.

## Start and stop

| Command | What it does | Is your content kept? |
|---|---|---|
| `make` | Builds and starts everything | Yes |
| `make down` | Stops everything | Yes |
| `make clean` | Stops everything and removes the images | Yes |
| `make fclean` | Removes everything, including the website and database | **No** (backups are kept) |
| `make re` | Runs `fclean`, then installs a new site | **No** (backups are kept) |

The first start takes a few minutes, because the images are built and WordPress is downloaded.

## Open the website

1. Open `https://kchiang.42.fr` in a browser on the virtual machine.
2. Accept the security warning. It appears because the certificate is self-signed. The connection is still encrypted.

Use the domain name, not the IP address. The page looks broken when opened by IP.

## Open the admin panel

1. Go to `https://kchiang.42.fr/wp-admin`.
2. Log in as the administrator. The username is `WP_ADMIN_USER` in `srcs/.env`, and the password is `WP_ADMIN_PASSWORD` in `secrets/credentials.txt`.

There is also a second user with the Author role, `WP_USER`, who can write posts but cannot change settings.

## Open Adminer

Go to `http://kchiang.42.fr:8080` and enter:

| Field | Value |
|---|---|
| System | MySQL / MariaDB |
| Server | `mariadb` |
| Username | `MYSQL_USER` from `srcs/.env` |
| Password | the contents of `secrets/db_password.txt` |
| Database | `MYSQL_DATABASE` from `srcs/.env` |

## Credentials

| File | Contains |
|---|---|
| `srcs/.env` | Usernames, emails, domain and database name |
| `secrets/credentials.txt` | The two WordPress passwords |
| `secrets/db_password.txt` | The password WordPress uses for the database |
| `secrets/db_root_password.txt` | The database root password |

These files are not in git. Keep a private copy somewhere safe, and never commit them.

**Changing a WordPress password:** use **Users** in the admin panel, or run:

```bash
docker exec wordpress wp user update <username> --user_pass='<new password>' --allow-root
```

Then update `secrets/credentials.txt` so it matches. Editing the file alone does not change the password of an existing user.

## Check that everything is running

```bash
make ps
```

Every service should say `Up`. Services with a healthcheck, such as `mariadb` and `redis`, should also say `(healthy)`.

Then check that the site answers:

```bash
curl -kI https://kchiang.42.fr
```

The first line should contain `200`.

If something is wrong, read the messages from the services. Press Ctrl+C to stop:

```bash
make logs
```

| Problem | What to do |
|---|---|
| `502 Bad Gateway` | WordPress may still be starting. Wait a minute, then check `docker logs wordpress`. |
| The site cannot be found | Check that `/etc/hosts` contains a line pairing 127.x.x.x network with `kchiang.42.fr`. |
| A service keeps restarting | Run `docker logs <service>` and look for the error. |

## Backups

The database is backed up every day at 03:00 UTC, if the virtual machine is running. The 3 newest backups are kept in `/home/kchiang/data/backups`. Uploaded images are not included.

Make a backup now:

```bash
docker exec backup backup.sh
```

Restore the newest backup. **This replaces the current database**, so anything added since that backup is lost:

```bash
docker exec backup restore.sh
docker exec wordpress wp cache flush --allow-root
```

To restore an older one, add its path:

```bash
docker exec backup restore.sh /backups/<file name>.sql.gz
```
