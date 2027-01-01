#!/bin/sh
set -e

# Start up nginx in the background
nginx -g "daemon off;" &

# Save the environment for cron jobs and certbot hooks. "export -p" quotes each value so that the file
# can be sourced as it is.  It holds keys, so only root can read it.
(umask 077; export -p > /etc/.env)

# Fix permissions on any existing certs (certs pre-dating this change may have root-only keys)
fix-cert-permissions.sh || true

# Update all the domains on startup
update-domains.sh

# Then re-run the script once a day using the cron
[ -p /var/log/cron.log ] || mkfifo /var/log/cron.log
crontab - <<END
16 22 * * * /usr/bin/update-domains.sh >> /var/log/cron.log 2>&1
0 0 * * * /usr/sbin/logrotate --state /var/log/router/logrotate.status /etc/logrotate-router.conf >> /var/log/cron.log 2>&1
END
service cron start
cat <> /var/log/cron.log