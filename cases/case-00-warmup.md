# Case 00 (practice): failed SSH logins followed by a success

This was a test to learn how to read alerts, not one of the five planned cases.

**Summary:** Six SSH login attempts with an unknown user, then a successful login from the same address. The login was ours. Verdict: false positive, close.

**Detection:** Wazuh rule 40112 "Multiple authentication failures followed by a success", level 12, on `ubuntu-01`. Alert time 24 Dec 2026, 23:40:16.

**Timeline (local time, 24 Dec 2026):**

- 23:40:15.372 - first attempt as `intruder`
- 23:40:15.650 - sixth and last attempt
- 23:40:15.726 - successful login as `lab`
- 23:40:16.903 - alert in Wazuh, about 1.2 seconds after the login

**Evidence:**

```text
sshd[3955]: Invalid user intruder from 10.10.10.1 port 51906
sshd[3955]: Connection reset by invalid user intruder 10.10.10.1 port 51906 [preauth]
...
sshd[3967]: Accepted publickey for lab from 10.10.10.1 port 51912 ssh2
```

**MITRE ATT&CK (set by the rule):** T1110 Brute Force, T1078 Valid Accounts.

**Analysis:**

- `10.10.10.1` is the lab gateway. Connections from the host PC come from this address.
- The successful user is `lab`, not `intruder`.
- The login used an SSH key. Password login is turned off on this machine, so no password could be guessed.
- After the login, `sudo` was used only to read logs and the agent status.

**Verdict:** close, false positive. The login is known and explained. The rule itself worked correctly.

**Response:** none needed. If the login had used a password or come from an unknown address, the case would be escalated.

**Lessons:**

- One attempt writes two log lines, "Invalid user" and "Connection reset". Six attempts gave 12 lines, so count attempts and not alerts.
- `full_log` shows UTC, the dashboard shows local time.
