#!/bin/sh
set -e

cat > /etc/cron.d/backup << EOF
PATH=/usr/local/bin:/usr/bin:/bin
MYSQL_DATABASE=$MYSQL_DATABASE
MYSQL_USER=$MYSQL_USER
0 3 * * * root backup.sh > /proc/1/fd/1 2>&1
EOF
chmod 644 /etc/cron.d/backup

exec cron -f
