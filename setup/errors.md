# Error log

What broke while building the lab, why, and what fixed it.

| # | What happened | Cause | Fix |
|---|---|---|---|
| 1 | The Wazuh dashboard did not open | The port rule pointed to `10.10.10.10`, the machine had `10.10.10.3` | Checked the real address with `dhcpserver findlease`, fixed the rule |
| 2 | Ubuntu did not answer over SSH after the install, one CPU stayed at 100% | Not proven. Hyper-V is active on the host, so VirtualBox runs in a slow mode. The machine had 2 CPUs | Set 1 CPU, kept the `kvm` paravirtualisation. It has started normally since |
| 3 | The clone and the original took each other's address: `ubuntu-01` answered on the clone's `10.10.10.13` | Both had the same `/etc/machine-id`, and Ubuntu builds its DHCP id from it | Made both use the MAC address as the id: `dhcp-identifier: mac` |
| 4 | The attacker script stopped with code 141 | `hydra -h \| head -1` with `pipefail`: `head` closes early and the script counts it as an error | Replaced it with `command -v hydra nmap` |
| 5 | Every SSH login attempt would have been counted twice | The agent read both `journald` and `auth.log` | Kept only `journald` |
| 6 | A snapshot was taken while Ubuntu was still shutting down | Did not wait for the power-off | Took a new one with the machine off, deleted the bad one |
| 7 | The first test attack got "Connection refused" | The victim was still booting | Check that the victim is up before attacking |
| 8 | Kali was very slow | Its disk was on a hard disk together with the other machines, and it had only 2 CPUs and 3 GB | Moved it to the SSD, gave it 4 CPUs and 4 GB |
| 9 | The Windows installer did not start: "No bootable option" | The "Press any key to boot from CD" prompt was missed | Restarted and pressed a key in time |
| 10 | After a restart the agent stayed in `pending`: port 1515 on the server was open, 1514 was closed | The service that receives logs did not start. Likely reason: the server booted while the disk was busy with other machines | Restarted the server while the disk was idle, port 1514 opened and the agent connected. Start Wazuh first, the others after it |
| 11 | Ten minutes after a start the Wazuh dashboard stopped answering and the agent went offline | One of its 4 virtual CPUs was stuck at 100%, and the network of the machine stopped. VirtualBox runs in slow mode next to Hyper-V. Error 2 looked the same, and this may also explain error 10 | Set 1 CPU: `VBoxManage modifyvm soc-wazuh --cpus 1`. After the restart it uses about 5% CPU and the agent reconnected |

## Lesson

Check the state first (address, power, service status), then change things.
