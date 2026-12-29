#!/bin/sh
set -e
cd /var/www/html

DB_PASSWORD=$(cat /run/secrets/db_password)
. /run/secrets/credentials

if [ ! -f wp-load.php ]; then
    wp core download --allow-root
fi

if [ ! -f wp-config.php ]; then
    wp config create --allow-root --skip-check \
        --dbname="$MYSQL_DATABASE" --dbuser="$MYSQL_USER" \
        --dbpass="$DB_PASSWORD" --dbhost=mariadb:3306
fi
wp config set DB_HOST mariadb:3306 --allow-root

if ! wp core is-installed --allow-root; then
    wp core install --allow-root --skip-email \
        --url="https://$DOMAIN_NAME" --title="$WP_TITLE" \
        --admin_user="$WP_ADMIN_USER" --admin_email="$WP_ADMIN_EMAIL" \
        --admin_password="$WP_ADMIN_PASSWORD"
fi
wp option update home "$SITE_URL" --allow-root
wp option update siteurl "$SITE_URL" --allow-root

if ! wp user get "$WP_USER" --allow-root > /dev/null 2>&1; then
    wp user create "$WP_USER" "$WP_USER_EMAIL" --allow-root \
        --role=author --user_pass="$WP_USER_PASSWORD"
fi

# redis setup
# -----------
wp config set WP_REDIS_HOST redis --allow-root
wp config set WP_REDIS_PORT 6379 --raw --allow-root

if ! wp plugin is-installed redis-cache --allow-root; then
    wp plugin install redis-cache --activate --allow-root \
        || echo "Redis plugin could not be installed"
fi
wp redis enable --allow-root || echo "Redis cache not enabled"
# -----------

chown -R www-data:www-data /var/www/html
exec php-fpm8.2 -F
