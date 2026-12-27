FROM debian:bookworm-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends nginx \
 && rm -rf /var/lib/apt/lists/* \
 && rm -f /etc/nginx/sites-enabled/default \
 && ln -sf /dev/stdout /var/log/nginx/access.log \
 && ln -sf /dev/stderr /var/log/nginx/error.log

COPY conf/default.conf /etc/nginx/conf.d/default.conf
COPY site/ /var/www/site/

EXPOSE 8081
CMD ["nginx", "-g", "daemon off;"]
