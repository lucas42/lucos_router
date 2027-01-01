#!/bin/sh
# Usage: send-loganne-event.sh <type> <json>.  Always exits 0, so a failed event can't block certificate work.
type="$1"

if [ -z "$PRODUCTION" ]; then
	echo "Not in production, so not sending $type event to Loganne"
	exit 0
fi
# Cron's environment lacks the key, so fall back to the file written by startup.sh
key="${KEY_LUCOS_LOGANNE:-$(sed -n 's/^KEY_LUCOS_LOGANNE="\(.*\)"$/\1/p' /etc/.env 2>/dev/null)}"
[ -n "$key" ] || echo "Warning: KEY_LUCOS_LOGANNE not set; sending $type event to Loganne without it" >&2

# The key goes to curl on stdin, to keep it off the command line
status=$(
	if [ -n "$key" ]; then
		printf 'header = "Authorization: Bearer %s"\n' "$key"
	fi | curl --config - https://loganne.l42.eu/events \
		-H "User-Agent: $SYSTEM" -H "Content-Type: application/json" --data "$2" \
		--max-time 30 --silent --show-error --output /dev/null --write-out '%{http_code}'
)
case "$status" in
	2??) ;;
	*) echo "Error: Loganne didn't accept $type event (HTTP status $status)" >&2 ;;
esac
exit 0
