FROM debian:bookworm-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends cron mariadb-client \
 && rm -rf /var/lib/apt/lists/*

COPY tools/ /usr/local/bin/
RUN chmod +x /usr/local/bin/*.sh

ENTRYPOINT ["/usr/local/bin/setup.sh"]
