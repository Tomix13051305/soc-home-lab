#!/bin/bash
# Turns a clone of the Ubuntu victim into the attacker machine.
# Run INSIDE the clone as root.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

old=$(hostname)
hostnamectl set-hostname attacker-01
sed -i "s/\b$old\b/attacker-01/g" /etc/hosts

# A clone has the same SSH host keys as the original, make new ones
rm -f /etc/ssh/ssh_host_*
ssh-keygen -A
systemctl restart ssh

apt-get -o DPkg::Lock::Timeout=300 -qq update
apt-get -o DPkg::Lock::Timeout=300 -qq install -y hydra nmap >/dev/null

# New machine id, used after the next reboot
truncate -s 0 /etc/machine-id
rm -f /var/lib/dbus/machine-id

command -v hydra nmap
echo "attacker ready"
