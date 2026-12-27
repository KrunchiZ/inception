#!/bin/sh
set -e
export MYSQL_PWD=$(cat /run/secrets/db_password)
FILE="/backups/${MYSQL_DATABASE}_$(date +%Y-%m-%d_%H-%M-%S).sql"

if ! mariadb-dump -h mariadb -u "$MYSQL_USER" --single-transaction \
        "$MYSQL_DATABASE" > "$FILE"; then
    rm -f "$FILE"
    echo "Backup FAILED"
    exit 1
fi

gzip "$FILE"
echo "Backup saved: $FILE.gz"

# keep only the 3 newest
ls -1t /backups/*.sql.gz | tail -n +4 | xargs -r rm --
