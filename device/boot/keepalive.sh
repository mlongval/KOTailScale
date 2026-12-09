#!/bin/sh
# Keep Tailscale on for as long as the Kobo is up, whichever program has the
# screen (the Kobo software, KOReader, Cobalt). Started once per boot by
# boot.sh. Wi-Fi is not this script's business: tailscaled waits for a link
# and picks it up when it arrives.
#
# Once a minute: if the daemon is gone, or has been told to stop, start it
# again through tailscale-ctl.sh (which also logs in state and syncs
# /etc/hosts). A healthy daemon costs one cheap status call.
#
# Off switch: a file named tailscale-no-autostart at the top of the Kobo's
# drive. While it exists this loop does nothing, and the toggles in the
# Kobo menu and in KOReader decide as before. Delete it to resume.
TS_DIR=/mnt/onboard/.adds/tailscale
CTL="$TS_DIR/tailscale-ctl.sh"
OFF=/mnt/onboard/tailscale-no-autostart
SOCK=/tmp/tailscaled.sock

# Wait (up to two minutes) for the user partition.
i=0
while [ $i -lt 120 ] && [ ! -e "$CTL" ]; do
    sleep 1
    i=$((i + 1))
done

while :; do
    if [ ! -e "$OFF" ] && [ -e "$CTL" ]; then
        # `tailscale status` fails when there is no daemon and when the
        # daemon is stopped; it succeeds while it is merely offline.
        if ! "$TS_DIR/bin/tailscale" --socket="$SOCK" status >/dev/null 2>&1; then
            /bin/sh "$CTL" start >/dev/null 2>&1
        fi
    fi
    sleep 60
done
