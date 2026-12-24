#!/bin/bash
# By default Ubuntu asks for an address with an id made from /etc/machine-id.
# Cloned machines share that id and get each other's address.
# This makes the machine use its MAC address instead. Run as root, then reboot.
set -euo pipefail
cat > /etc/netplan/60-dhcp-by-mac.yaml <<'EOF'
network:
  version: 2
  ethernets:
    enp0s3:
      dhcp-identifier: mac
EOF
chmod 600 /etc/netplan/60-dhcp-by-mac.yaml
netplan generate
echo "netplan ok"
