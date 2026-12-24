# SOC Home Lab

A small home SOC: a Wazuh SIEM watches two virtual machines. I attack them myself in a safe way, look for the traces in the logs and write a short analyst report for each case.

**Status: in progress.** Wazuh and the Ubuntu victim are set up, Kali is being added, Windows is next.

## Why

At school I wrote a research paper on password protection and studied dictionary attacks ([hash-cracker-salt-demo](https://github.com/Tomix13051305/hash-cracker-salt-demo)). This project is the other side: how a defender notices such an attack.

## Lab plan

| Machine | Role | RAM |
|---|---|---|
| Wazuh 4.14 | SIEM: collects logs, raises alerts | 8 GB |
| Windows + Sysmon | victim | 4 GB |
| Ubuntu Server | victim (SSH) | 2.5 GB |
| Kali Linux | attacker | 4 GB |

All machines will share one VirtualBox NAT network, `10.10.10.0/24`.

## Cases

| # | Attack | MITRE ATT&CK | Status |
|---|---|---|---|
| 1 | SSH brute force | T1110.001 | [done](cases/case-01-ssh-bruteforce.md) |
| 2 | Hidden admin account | T1136.001, T1098 | [done (Linux)](cases/case-02-backdoor-admin.md); Windows planned |
| 3 | Encoded PowerShell | T1059.001 | planned |
| 4 | Autostart persistence | T1547.001, T1053.005 | planned |
| 5 | Security log cleared | T1070.001 | planned |

Practice: [Case 00 - failed logins followed by a success](cases/case-00-warmup.md)

## Setup notes

- [01 - Lab network](setup/01-network.md)
- [02 - Wazuh server](setup/02-wazuh.md)
- [03 - Ubuntu victim](setup/03-ubuntu.md)
- [04 - Kali attacker](setup/04-kali.md)
- [Error log](setup/errors.md)

## Safety

Everything runs in my own virtual machines, for learning only. No real malware is used.
