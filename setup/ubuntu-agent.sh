#!/bin/bash
# Installs the Wazuh agent on the Ubuntu victim. Run INSIDE the VM as root.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

SERVER=10.10.10.3
VERSION=4.14.12-1
CONF=/var/ossec/etc/ossec.conf

curl -fsS https://packages.wazuh.com/key/GPG-KEY-WAZUH | gpg --batch --yes --dearmor -o /usr/share/keyrings/wazuh.gpg
echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" \
  > /etc/apt/sources.list.d/wazuh.list
apt-get -o DPkg::Lock::Timeout=300 -qq update
WAZUH_MANAGER=$SERVER WAZUH_AGENT_NAME=ubuntu-01 \
  apt-get -o DPkg::Lock::Timeout=300 -qq install -y "wazuh-agent=$VERSION" >/dev/null

# The agent must not become newer than the server, so hold this version
apt-mark hold wazuh-agent

# SSH logins must be collected once. The agent already reads journald, so
# auth.log would send every login attempt a second time.
if grep -q '<location>journald</location>' $CONF; then
  python3 - "$CONF" <<'EOF'
import re, sys
path = sys.argv[1]
text = open(path).read()
text = re.sub(r'[ \t]*<localfile>(?:(?!</localfile>).)*?/var/log/auth\.log(?:(?!</localfile>).)*?</localfile>\n?', '', text, flags=re.S)
text = re.sub(r'<ossec_config>\s*</ossec_config>\n?', '', text)
open(path, 'w').write(text)
EOF
fi

systemctl daemon-reload
systemctl enable --now wazuh-agent
systemctl restart wazuh-agent
sleep 20
grep '^status' /var/ossec/var/run/wazuh-agentd.state
grep -n '<location>' $CONF
