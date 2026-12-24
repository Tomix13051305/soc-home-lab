# 04 - Kali attacker

An existing Kali machine was moved into the lab network.

## What was done

```powershell
VBoxManage snapshot kali take before-soc-lab
VBoxManage modifyvm kali --nic1 natnetwork --nat-network1 SOCLab
VBoxManage dhcpserver modify --network=SOCLab --mac-address=<MAC> --fixed-address=10.10.10.20
```

The snapshot comes first, so the old state can be restored.

## Making it faster

Kali was very slow. Two things were changed:

- the machine was moved from a hard disk to an SSD: `VBoxManage movevm kali --type basic --folder C:\VMs`
- it got 4 CPUs and 4 GB RAM instead of 2 and 3.

One cause is still there: Hyper-V is active on the host, so VirtualBox runs in a slow mode. The log says `Snail execution mode is active`.

## Spare attacker

[attacker-setup.sh](attacker-setup.sh) turns a clone of the Ubuntu victim into a small attacker machine with Hydra and Nmap. It was used for the first connection test.
