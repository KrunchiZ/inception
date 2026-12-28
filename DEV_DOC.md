# Developer documentation

This guide explains how to set up, build and work on the project.

## Set up from scratch

### Prerequisites

- A Linux virtual machine (developed on Debian 13)
- Docker Engine with the Compose plugin
- `make` and `git`
- A user in the `docker` group
- Internet access, for the base image, packages and WordPress
- About 5 GB of free space where Docker stores its images

Check the tools:

```bash
docker run --rm hello-world
docker compose version
```

### Domain name

```bash
echo "127.0.0.1 kchiang.42.fr" | sudo tee -a /etc/hosts
```

### Configuration: `srcs/.env`

```
DOMAIN_NAME=kchiang.42.fr
MYSQL_DATABASE=wordpress
MYSQL_USER=wpuser
WP_TITLE=Inception
WP_ADMIN_USER=<administrator username>
WP_ADMIN_EMAIL=<email>
WP_USER=<second username>
WP_USER_EMAIL=<different email>
```

`WP_ADMIN_USER` must not contain "admin" in any form.

### Secrets

Create these files in `secrets/`, at the root of the repository:

```bash
mkdir -p secrets
printf '<password>' > secrets/db_password.txt
printf '<password>' > secrets/db_root_password.txt
```

`secrets/credentials.txt` is read by a shell script, so keep the single quotes and put no spaces around `=`:

```
WP_ADMIN_PASSWORD='<password>'
WP_USER_PASSWORD='<password>'
```

Passwords must not contain a single quote. `secrets/` and `srcs/.env` are listed in `.gitignore`.

### Using another login

Replace `kchiang` in the `Makefile` (`LOGIN`), in the `device:` paths in `srcs/docker-compose.yml`, in `srcs/.env` and in `/etc/hosts`.

## Project structure

```
Makefile
secrets/                      not in git
srcs/
  .env                        not in git
  docker-compose.yml
  requirements/
    mariadb/                  Dockerfile, conf/, tools/
    nginx/
    wordpress/
    bonus/
      adminer/
      backup/
      redis/
      website/
```

`conf/` holds configuration files, and `tools/` holds startup scripts.

## Build and launch

| Make command | What it does |
|---|---|
| `make` | Creates the data folders, then builds and starts everything |
| `make down` | Stops and removes the containers |
| `make logs` | Follows the logs |
| `make ps` | Shows the status of the containers |
| `make clean` | `down`, and removes the images |
| `make fclean` | `clean`, and deletes the database and website files |
| `make re` | `fclean`, then `make` |

To work on one service, use Docker Compose directly from `srcs/`:

```bash
docker compose up --build -d <service>
docker compose build --no-cache <service>
```

## Manage containers and volumes

Containers:

```bash
docker logs -f <service>                              # follow one service's log
docker exec -it <service> sh                          # open a shell inside
docker exec wordpress wp user list --allow-root       # run WP-CLI
docker exec -it mariadb mariadb -u root -p            # open the database as root
docker exec wordpress wp redis status --allow-root    # check the cache
```

Volumes and network:

```bash
docker volume ls
docker volume inspect srcs_wordpress_data
docker network inspect srcs_inception
```

Disk space:

```bash
docker system df
docker builder prune -af      # clear the build cache
```

## Where data is stored

| Volume | Mounted at | Data on the host |
|---|---|---|
| `mariadb_data` | `/var/lib/mysql` in `mariadb` | `/home/kchiang/data/mariadb` |
| `wordpress_data` | `/var/www/html` in `wordpress` and `nginx` (read-only) | `/home/kchiang/data/wordpress` |
| `backup_data` | `/backups` in `backup` | `/home/kchiang/data/backups` |

These are Docker named volumes. Their `driver_opts` tell Docker to keep the data in the folders above. The folders must exist before the containers start, and `make` creates them.

### How data persists

- The data is outside the containers, so it survives `make down`, `make clean`, rebuilds and reboots.
- Only `make fclean` and `make re` delete the database and website. They leave the backups.
- Redis stores nothing on disk, because it is only a cache.

### Things to know

- **Startup scripts only do missing setup.** Changing a password or username in `.env` or `secrets/` does not change an existing installation. Change it in the service too, or run `make re` to start again.
- **Docker remembers a volume's path.** After changing a `device:` path, remove the old volume entry: run `make down`, then `docker volume rm <volume>`.
- **Start order:** `wordpress`, `adminer` and `backup` wait for `mariadb` to be healthy. `wordpress` also waits for `redis`.
