# Case 02: backdoor admin account on ubuntu-01

**Summary:** After the SSH password of `student` was compromised (see case 01), the attacker logged in and created a new account `sysmon-svc`, gave it a password and added it to the `sudo` group. This is persistence: a hidden admin to come back with. Verdict: escalate and contain.

**Detection:** Wazuh on `ubuntu-01`.
- "New user added to the system"
- "User added to group sudo." (highest level of the set)

**Attacker actions (run as `student` over SSH from Kali):**

```bash
sudo useradd -m -s /bin/bash sysmon-svc
echo 'sysmon-svc:Backdoor123' | sudo chpasswd
sudo usermod -aG sudo sysmon-svc
```

The name `sysmon-svc` is chosen to look like a system service and not draw attention.

**Timeline (local time, 25 Dec 2026):**

- 00:37:47 - `useradd` creates user `sysmon-svc` (uid 1002)
- 00:37:47 - password set for `sysmon-svc`
- 00:37:47 - `sysmon-svc` added to the `sudo` group

**Evidence (victim journald):**

```text
sudo[5518]: student : COMMAND=/usr/sbin/useradd -m -s /bin/bash sysmon-svc
useradd[5520]: new user: name=sysmon-svc, UID=1002, home=/home/sysmon-svc, shell=/bin/bash
usermod[5536]: add 'sysmon-svc' to group 'sudo'
```

**MITRE ATT&CK:** T1136.001 Create Account - Local Account, T1098 Account Manipulation.

**Analysis:**

- The actions were run by `student`, the account whose password was guessed in case 01. Same intrusion, next stage.
- A new account with sudo rights is a backdoor. It survives a password reset of the first account.
- `sudo` was used for every step, so the attacker had administrator rights through the compromised user.

**Verdict:** escalate and contain. This is active persistence by an intruder, not a failed attempt.

**Response (what an analyst would do):**

1. Report and isolate the host from the network.
2. Delete `sysmon-svc` (`userdel -r sysmon-svc`).
3. Reset the `student` password and remove its sudo rights if it should not have them.
4. Check for other persistence: new users, cron jobs, SSH authorized_keys, systemd services.
5. Block the attacker IP.

**Lessons:**

- A login is not the end of an investigation. Always check what was done after it.
- `useradd` + `usermod -aG sudo` in the logs means a new admin was created - treat it as a backdoor.
- This is the Linux version of the "hidden admin" idea; the Windows version (`net user` + `net localgroup administrators`) is case 2 of the plan, still to do.
