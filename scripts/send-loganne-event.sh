#!/bin/sh
# Usage: send-loganne-event.sh <type> <json>.  Always exits 0, so a failed event can't block certificate work.
type="$1"

if [ -z "$PRODUCTION" ]; then
	echo "Not in production, so not sending $type event to Loganne"
	exit 0
fi
[ -n "$KEY_LUCOS_LOGANNE" ] || echo "Warning: KEY_LUCOS_LOGANNE not set; sending $type event to Loganne without it" >&2

# The key goes to curl on stdin, to keep it off the command line
status=$(
	if [ -n "$KEY_LUCOS_LOGANNE" ]; then
		printf 'header = "Authorization: Bearer %s"\n' "$KEY_LUCOS_LOGANNE"
	fi | curl --config - https://loganne.l42.eu/events \
		-H "User-Agent: $SYSTEM" -H "Content-Type: application/json" --data "$2" \
		--max-time 30 --silent --show-error --output /dev/null --write-out '%{http_code}'
)
case "$status" in
	2??) ;;
	*) echo "Error: Loganne didn't accept $type event (HTTP status $status)" >&2 ;;
esac
exit 0
