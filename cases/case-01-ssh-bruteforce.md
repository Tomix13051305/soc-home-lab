# Case 01: SSH brute force against ubuntu-01

**Summary:** An attacker ran a brute-force attack over SSH from Kali against `ubuntu-01`, found the password of the account `student` after several failed tries and logged in. Verdict: escalate - the account is compromised.

**Detection:** Wazuh on `ubuntu-01`.
- rule 5712 "sshd: brute force trying to get access to the system" (level 10)
- rule 40112 "Multiple authentication failures followed by a success" (level 12)

**Attack:** Hydra 9.7 on Kali (`10.10.10.20`):

```bash
hydra -l student -P words.txt ssh://10.10.10.11
# [22][ssh] host: 10.10.10.11  login: student  password: summer2024
```

The password `summer2024` was in an 8-word list and was found in about 5 seconds.

**Timeline (local time, 25 Dec 2026):**

- 00:20:48 - first connection from `10.10.10.20`
- 00:20:49-51 - 7 failed password attempts for `student`
- 00:20:49.935 - `Accepted password for student` - successful login
- the alert in Wazuh followed within about a second

(Hydra used 8 parallel tasks, so the success is timestamped among the failures, not strictly after them.)

**Evidence (victim journald):**

```text
sshd[4995]: Failed password for student from 10.10.10.20 port 37142 ssh2
...
sshd[4997]: Accepted password for student from 10.10.10.20 port 37168 ssh2
```

**MITRE ATT&CK:** T1110.001 Password Guessing.

**Analysis:**

- `10.10.10.20` is the Kali attacker, an address that has no reason to log in here.
- The login used `password`, not a key, so a guessed password worked.
- The account `student` had a weak password that sat in a wordlist.

**Verdict:** escalate. A successful password login from an unknown host after a burst of failures means the credentials are compromised.

**Response (what an analyst would do):**

1. Report to the senior analyst.
2. Block `10.10.10.20`.
3. Disable or reset the `student` account.
4. Turn off SSH password login, allow keys only.
5. Check what the attacker did after the login (new users, sudo, cron).

**Lessons:**

- The decisive words in the log are `Accepted`/`Failed` and `password`/`publickey`.
- Compared with case 00 (publickey, known host, known user -> close), this one is password + new host + success -> escalate.
- A weak password turns a noisy, harmless brute force into a real breach.
