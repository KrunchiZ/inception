#!/bin/sh
set -e
export MYSQL_PWD=$(cat /run/secrets/db_password)
FILE=${1:-$(ls -1t /backups/*.sql.gz | head -n 1)}

echo "Restoring $FILE"
gunzip -c "$FILE" | mariadb -h mariadb -u "$MYSQL_USER" "$MYSQL_DATABASE"
echo "Done"
