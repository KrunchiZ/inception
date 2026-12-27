#!/bin/sh
set -e

if [ ! -f /etc/nginx/ssl/inception.crt ]; then
    openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
        -subj "/CN=$DOMAIN_NAME" -addext "subjectAltName=DNS:$DOMAIN_NAME" \
        -keyout /etc/nginx/ssl/inception.key \
        -out /etc/nginx/ssl/inception.crt
fi

sed "s/DOMAIN_NAME/$DOMAIN_NAME/g" /etc/nginx/default.conf.template \
    > /etc/nginx/conf.d/default.conf

exec nginx -g 'daemon off;'
