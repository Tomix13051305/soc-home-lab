# 01 - Lab network

Host: Ryzen 7 5700X, 32 GB RAM, Windows 10, VirtualBox 7.2.

## What was done

```powershell
VBoxManage natnetwork add --netname SOCLab --network 10.10.10.0/24 --enable --dhcp on
VBoxManage list natnetworks
```

- `SOCLab` is the network name.
- `10.10.10.0/24` gives the machines addresses that start with `10.10.10.`
- `--dhcp on` hands out the addresses automatically.

## Why a NAT network

- Plain NAT: each machine has internet but cannot see the others, so there is nobody to attack.
- Bridged: the machines join the real home network, which is not wanted for attack tests.
- NAT network: the machines see each other and the internet, and other devices at home cannot open connections to them.

It is not full isolation: the machines can still open outgoing connections, so attacks must only target `10.10.10.x` addresses.

## Version choice: Wazuh 4.14, not 5.0

Wazuh 5.0 came out in December 2026 and no longer loads custom XML rules. This lab uses XML rules in `local_rules.xml`, so it stays on 4.14.
