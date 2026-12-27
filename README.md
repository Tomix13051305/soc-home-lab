# SOC Home Lab

A small home SOC. A Wazuh SIEM watches two virtual machines; I attack them myself in a safe, isolated way, find the traces in the logs, and write a short analyst report for each case with a verdict.

**Status:** lab running on hardware acceleration. 6 of 9 investigations done (plus a practice one). Windows victim and custom detection rules are next.

## Why

At school I wrote a research paper on password protection and studied dictionary attacks ([hash-cracker-salt-demo](https://github.com/Tomix13051305/hash-cracker-salt-demo)). This project is the other side of it: how a defender notices such an attack.

## The lab

```mermaid
flowchart LR
    Kali["Kali attacker<br/>10.10.10.20"]
    Ubuntu["Ubuntu victim<br/>10.10.10.11<br/>Wazuh agent"]
    Windows["Windows victim<br/>Sysmon + agent<br/>(planned)"]
    Wazuh["Wazuh SIEM<br/>10.10.10.3<br/>dashboard"]
    Kali -->|attacks| Ubuntu
    Kali -->|attacks| Windows
    Ubuntu -->|sends logs| Wazuh
    Windows -->|sends logs| Wazuh
```

All machines share one VirtualBox NAT network, `10.10.10.0/24`, isolated from the home network. Host: Ryzen 7 5700X, 32 GB RAM, VirtualBox 7.2.

| Machine | Role | Address |
|---|---|---|
| Wazuh 4.14 | SIEM: collects logs, raises alerts, dashboard | 10.10.10.3 |
| Ubuntu Server 24.04 | victim, attacked over SSH | 10.10.10.11 |
| Windows 11 + Sysmon | victim (planned) | — |
| Kali Linux | attacker (Hydra, Nmap) | 10.10.10.20 |

## Investigations

Each case follows one routine: run an attack against my own VM, find it in Wazuh, read the raw log, decide **close / monitor / escalate**, and write it up.

| # | Attack | MITRE ATT&CK | Caught by Wazuh | Verdict |
|---|---|---|---|---|
| [01](cases/case-01-ssh-bruteforce.md) | SSH brute force (Hydra) | T1110.001 | yes (rules 5712, 40112) | escalate |
| [02](cases/case-02-backdoor-admin.md) | Backdoor admin account | T1136.001, T1098 | yes (new user / sudo) | escalate |
| [03](cases/case-03-ssh-key-persistence.md) | SSH key persistence | T1098.004 | yes (FIM, rule 550) | escalate |
| [04](cases/case-04-cron-backdoor.md) | Cron backdoor + C2 callback | T1053.003, T1036 | yes (FIM, rule 554) | escalate |
| [05](cases/case-05-hidden-root-uid0.md) | Hidden root account (UID 0) | T1136.001, T1078 | yes (rule 5902) | escalate |
| [06](cases/case-06-ransomware.md) | Ransomware | T1486 | yes (FIM event burst) | escalate |
| 07 | Encoded PowerShell (Windows) | T1059.001 | planned | — |
| 08 | Autostart persistence (Windows) | T1547.001, T1053.005 | planned | — |
| 09 | Security log cleared (Windows) | T1070.001 | planned | — |

Practice run: [Case 00 - failed logins followed by a success](cases/case-00-warmup.md) (a false positive, to learn how to read an alert).

More attacks planned: [ideas backlog](cases/ideas-backlog.md).

## What I learned

- Read the raw `full_log`, not just the alert title. The decisive words are `Accepted`/`Failed` and `password`/`publickey`.
- A login is never the end of an investigation: always check what was done after it.
- `publickey` from a known host and user is normal; `password` from a new host after a burst of failures is a breach.
- Count attempts, not log lines: one SSH attempt writes several lines.

## Repository layout

```
soc-home-lab/
  README.md        - this file
  setup/           - how the lab was built, scripts, and an error log
  cases/           - one report per investigation
```

- Setup: [01 network](setup/01-network.md) · [02 Wazuh](setup/02-wazuh.md) · [03 Ubuntu](setup/03-ubuntu.md) · [04 Kali](setup/04-kali.md) · [error log](setup/errors.md)

## Safety

Everything runs in my own virtual machines, in an isolated network, for learning only. I attack only my own machines. No real malware is used; the weak accounts and passwords exist only inside the lab.
