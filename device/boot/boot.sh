#!/bin/sh
# Run by udev (98-tailscale-boot.rules). udev wants its programs back
# quickly, so hand over to keepalive.sh in its own session and leave. Only
# the first call of each boot counts (/tmp is emptied at every boot).
DONE=/tmp/tailscale-boot.done
[ -e "$DONE" ] && exit 0
: > "$DONE"
setsid /bin/sh /usr/local/tailscale-boot/keepalive.sh </dev/null >/dev/null 2>&1 &
exit 0
