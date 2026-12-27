FROM debian:bookworm-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
    ca-certificates curl php8.2-cli php8.2-mysql \
 && rm -rf /var/lib/apt/lists/* \
 && mkdir -p /var/www/adminer \
 && curl -fsSL -o /var/www/adminer/index.php \
    https://www.adminer.org/latest-mysql-en.php

USER www-data
EXPOSE 8080
STOPSIGNAL SIGINT
CMD ["php", "-S", "0.0.0.0:8080", "-t", "/var/www/adminer"]
