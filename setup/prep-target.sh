#!/bin/bash
# Makes ubuntu-01 a brute-force target FOR THE LAB ONLY:
# turns on SSH password login and adds a weak account. Run as root.
set -euo pipefail

# deliberate lab weakness: allow password login.
# 00- prefix so it is read before cloud-init's 50- file (first match wins in sshd).
cat > /etc/ssh/sshd_config.d/00-lab-weak.conf <<'EOF'
# LAB ONLY - password login enabled so the SSH brute-force case works
PasswordAuthentication yes
KbdInteractiveAuthentication no
EOF
rm -f /etc/ssh/sshd_config.d/99-lab-weak.conf
systemctl restart ssh

# target account with a weak password that sits in the wordlist
id operator >/dev/null 2>&1 || useradd -m -s /bin/bash operator
echo 'operator:summer2024' | chpasswd

# undo the earlier accidental change to the system 'backup' account
usermod -p '*' backup 2>/dev/null || true

echo "password auth: $(sshd -T | grep -i '^passwordauthentication')"
echo "target user: $(id operator)"
echo "my ip: $(hostname -I)"
