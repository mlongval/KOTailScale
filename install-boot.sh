#!/bin/sh
# Make Tailscale start at boot on a Kobo and stay on, over KOReader's SSH
# server. Tailscale itself must already be installed (./install.sh).
#
#   ./install-boot.sh KOBO_IP             install (again after a firmware update)
#   ./install-boot.sh KOBO_IP --remove    take it out
#
# Off switch without removing: a file named tailscale-no-autostart at the
# top of the Kobo's drive. See device/boot/keepalive.sh.
set -eu

IP=${1:?"usage: $0 KOBO_IP [--remove]"}
HERE=$(cd "$(dirname "$0")" && pwd)
DIR=/usr/local/tailscale-boot
RULE=/etc/udev/rules.d/98-tailscale-boot.rules

kobo() {
    sshpass -p '' ssh -o ConnectTimeout=10 -p 2222 "root@$IP" "$@"
}

if [ "${2:-}" = "--remove" ]; then
    kobo "rm -rf $DIR $RULE /tmp/tailscale-boot.done; pkill -f $DIR/keepalive.sh || true"
    echo "Removed. Tailscale no longer starts at boot (it is still installed)."
    exit 0
fi

# rcS re-triggers udev just after starting the Kobo software (non-freescale
# platforms); that is the moment the rule fires.
kobo 'command -v setsid >/dev/null || { echo "no setsid on the Kobo"; exit 1; }
      [ -e /mnt/onboard/.adds/tailscale/tailscale-ctl.sh ] ||
          { echo "Tailscale is not installed on the Kobo; run ./install.sh first"; exit 1; }
      grep -qF "udevadm trigger &" /etc/init.d/rcS ||
          { echo "rcS does not re-trigger udev at boot; not installing"; exit 1; }'

for f in boot.sh keepalive.sh; do
    kobo "mkdir -p $DIR && cat > $DIR/$f && chmod 755 $DIR/$f" < "$HERE/device/boot/$f"
done
kobo "cat > $RULE" < "$HERE/device/boot/98-tailscale-boot.rules"
# Start it now as well, so no reboot is needed.
kobo "rm -f /tmp/tailscale-boot.done; $DIR/boot.sh"
echo "Installed. Tailscale starts at boot and is kept on."
