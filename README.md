*This project has been created as part of the 42 curriculum by kchiang.*

# Inception

## Description

Inception is a system administration project. Its goal is to build a small web infrastructure with Docker, where every service runs in its own container built from its own Dockerfile.

The result is a WordPress website served over HTTPS at `https://kchiang.42.fr`.

| Service | Role | Port on the host |
|---|---|---|
| `nginx` | HTTPS entry point (TLSv1.2 and TLSv1.3 only) | 443 |
| `wordpress` | WordPress and php-fpm | none |
| `mariadb` | WordPress database | none |
| `adminer` (bonus) | Web page for browsing the database | 8080 |
| `website` (bonus) | Static HTML/CSS website | 8081 |
| `redis` (bonus) | Object cache for WordPress | none |
| `backup` (bonus) | Daily database backup | none |

## Instructions

Requirements: a Linux virtual machine with Docker, the Docker Compose plugin, `make` and `git`.

1. Clone the repository.
2. Create `srcs/.env` and the files in `secrets/`. They are not stored in git. [DEV_DOC.md](DEV_DOC.md) lists what they must contain.
3. Add the domain to `/etc/hosts`:

   ```bash
   echo "127.0.0.1 kchiang.42.fr" | sudo tee -a /etc/hosts
   ```

4. Build and start everything:

   ```bash
   make
   ```

5. Open `https://kchiang.42.fr` and accept the warning about the self-signed certificate.

More detail: [USER_DOC.md](USER_DOC.md) for using the site, [DEV_DOC.md](DEV_DOC.md) for working on the project.

## Project description

### How Docker is used

Each service has a folder in `srcs/requirements/` (bonus services are in `srcs/requirements/bonus/`) with its Dockerfile, configuration and scripts. `srcs/docker-compose.yml` defines how the containers are built and connected, and the `Makefile` runs Docker Compose.

A request travels like this:

```
Browser --HTTPS 443--> nginx --FastCGI 9000--> wordpress --SQL 3306--> mariadb
```

### Main design choices

- **Base image:** `debian:bookworm-slim`, the penultimate stable slim version of Debian.
- **One entry point:** the WordPress site is only reachable through NGINX on port 443. Bonus services use their own ports.
- **PID 1:** each container's main service runs in the foreground, and startup scripts end with `exec`, so the service receives stop signals directly.
- **Start order:** WordPress waits for MariaDB's healthcheck instead of using a wait loop.
- **Safe restarts:** startup scripts skip any setup that has already been done.
- **Passwords:** stored as Docker secrets, never in a Dockerfile or in git.

### Virtual Machines vs Docker

- A Virtual Machine (Type-2 Hyperviosr) emulates a brand new environment that is secluded from the host machine's environment, with its own kernel, network, storage partition, etc. VMs operate at the hardware level.
- A container, Docker in this case, is just a package containing the application and its dependencies, built using a recipe file, utilizing the host's system kernel directly. Containers operate at the OS level.
- Due to having to install a separate OS, VMs are more heavy in terms of resource footprint and take longer to startup, usually seconds to minutes.
- Containers on the other hand, is lightweight and start usually within a minute.
- However, when it comes to security and isolation, VMs is better because of the isolation it provides on the hardware-level. Containers share the same kernel with the host, relying solely on process-level isolation. Accessing the host machine will be easier from a container compared to a VM.
- Operating on the OS level also means container packages have to be compatible with the host OS while VMs have the flexibility to install any OS as long as it is compatible with the host hardware architecture.
- Combining VM and Containers in this project gives us the best of both world, by running ephemeral disposable containers on an isolated environment in the form of a Virtual Machine, protecting the host machine.

### Secrets vs Environment Variables

Environment variables are plaintext values injected into the container metadata, so it is not safe to use it to store sensitive credentials like API keys and passwords. Docker secrets are read-only files mounted at `/run/secrets/<name>` and stored in memory, which means they are destroyed together with a container. It's not stored in the container image. Running `docker inspect` would expose env values but not docker secrets. Docker secrets requires more setup in the docker compose recipe file to mount the secret files while env can be accessed by almost all frameworks straighaway.

### Docker Network vs Host Network

By defaut, docker creates its containers within a isolated private virtual network environment, preventing direct access to external network on the host machine. However, the container network can be configure to bind with the host network, sharing the host's IP address, hostname, interfaces and ports. Doing so would post higher security risk since it exposes the internal network of the container to the host network and vice versa. Malicious actors could infiltrate the host netwrok via the containers and exploit its vulnerabilities. Attach radius will be bigger.

### Docker Volumes vs Bind Mounts

While both methods bind a docker directory to a directory on the host machines, ownerships is the biggest difference. Bind mounts are owned by the host and hidden away from `docker volume`. Host manages the bind storage. The data in the target directory on the containers will be overwritten by the host data binded to it. On the other hand, named volumes with bind options is completely owned and managed by the containers themselves. Each initialization copies existing files from the container image into the host directory if the host directory is empty. If it's not empty, host files overwrite/hide the container files. Managed volumes create better isolation between the host and the container environment and they are configurable per volume compared to bind mounts which inherit host filesystem flags directly.

## Resources

- [Docker documentation](https://docs.docker.com/)
- [Dockerfile best practices](https://docs.docker.com/build/building/best-practices/)
- [Compose file reference](https://docs.docker.com/reference/compose-file/)
- [NGINX documentation](https://nginx.org/en/docs/)
- [MariaDB documentation](https://mariadb.com/docs/)
- [PHP-FPM manual](https://www.php.net/manual/en/install.fpm.php)
- [WP-CLI commands](https://developer.wordpress.org/cli/commands/)
- [Redis documentation](https://redis.io/docs/latest/)

### How AI was used

Claude (Anthropic), ChatGPT and Gemini were used for:
- **Explanations:** Docker, PID 1, FastCGI, TLS certificates, healthchecks and volumes
- **Configuration and scripts:** first versions of the Dockerfiles, configuration files, startup scripts, `docker-compose.yml` and `Makefile`
- **Debugging:** DNS problems, disk space and volume path errors in the virtual machine
- **Documentation:** first drafts of this file, `USER_DOC.md` and `DEV_DOC.md`

AI results are reviewed by testing and cross-checking with documentation as well as through peer discussion.
