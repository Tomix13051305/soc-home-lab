# 03 - Ubuntu victim

`ubuntu-01`, address `10.10.10.11`, 1 CPU, 2.5 GB RAM. It will be attacked over SSH.

## What was done

1. Downloaded Ubuntu Server 24.04.5 from releases.ubuntu.com and checked the SHA-256.
2. Installed it automatically: a small second disc (`cidata`) held the answers for the installer.
3. Created the user `lab`. It has no password, login works only with an SSH key.
4. Fixed the address: [dhcp-by-mac.sh](dhcp-by-mac.sh).
5. Installed the Wazuh agent 4.14.12, the same version as the server: [ubuntu-agent.sh](ubuntu-agent.sh).
6. Took a snapshot while the machine was off: `01-ready-clean`.

## Check

```bash
sudo grep '^status' /var/ossec/var/run/wazuh-agentd.state
# status='connected'
```

Problems met on the way are in the [error log](errors.md).
