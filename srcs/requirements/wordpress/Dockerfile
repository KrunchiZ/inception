FROM debian:bookworm-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
    ca-certificates curl php8.2-fpm php8.2-cli php8.2-mysql php-redis \
    php8.2-curl php8.2-gd php8.2-intl php8.2-mbstring php8.2-xml php8.2-zip \
 && rm -rf /var/lib/apt/lists/* \
 && mkdir -p /run/php /var/www/html

RUN curl -fsSL -o /usr/local/bin/wp \
    https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
 && chmod +x /usr/local/bin/wp

COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf
COPY tools/setup.sh /usr/local/bin/setup.sh
RUN chmod +x /usr/local/bin/setup.sh

WORKDIR /var/www/html
EXPOSE 9000
ENTRYPOINT ["/usr/local/bin/setup.sh"]
