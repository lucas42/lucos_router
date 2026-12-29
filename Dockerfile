FROM nginx:1.31.11
ARG VERSION
ENV VERSION=$VERSION

RUN rm /etc/nginx/conf.d/*
RUN rm -rf /usr/share/nginx/html

RUN apt-get update
RUN apt-get install cron logrotate python3-certbot-nginx -y
# The stock rule would rotate the stdout/stderr symlinks
RUN rm /etc/logrotate.d/nginx
RUN mkdir /var/log/router

# Create a group for services that need to read TLS private keys.
# Fixed GID 1500 so other containers can use the same GID without sharing /etc/group.
RUN groupadd --gid 1500 certreaders

COPY conf/default.conf     /etc/nginx/conf.d/
COPY conf/nginx.conf       /etc/nginx/
COPY conf/logrotate.conf   /etc/logrotate-router.conf
# logrotate ignores configs which are group-writable
RUN chmod 0644 /etc/logrotate-router.conf
COPY templates/router.conf /etc/nginx/router-template.conf
COPY templates/error.conf  /etc/nginx/error-template.conf
COPY templates/https.conf  /etc/nginx/https-template.conf
COPY scripts/*     /usr/bin/

CMD /usr/bin/startup.sh