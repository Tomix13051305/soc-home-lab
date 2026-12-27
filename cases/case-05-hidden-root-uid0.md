# Case 05 — Hidden root account (UID 0)

**Attack:** Create Account + a second root-equivalent user
**MITRE ATT&CK:** T1136.001, T1078
**Caught by Wazuh:** yes. rule 5902 (new user added)
**Verdict:** escalate (critical)

## What happened

An attacker created a new account with **UID 0**:

```
useradd -o -u 0 -g 0 -M -d /root -s /bin/bash backup-svc
```

In Linux, root is defined by the **number 0**, not by the name `root`. Any account with UID 0 **is** root. So `backup-svc` is a second, full root account hidden among the normal lines of `/etc/passwd`, named to look like a service account.

## How Wazuh caught it

- Rule **5902** — "New user added to the system"
- `full_log`: `new user: name=backup-svc, UID=0, GID=0, home=/root`

The decisive detail is in the raw log: **UID=0**.

## Investigation

- At first glance this looks like an ordinary new-user event (as in Case 02).
- Opening `full_log` and reading the **UID** is what reveals the severity: UID 0 = root.
- Normal users get UID ≥ 1000. UID 0 on anything other than the real `root` account is almost always a backdoor.

## Verdict: escalate (critical)

Worse than a sudo backdoor: sudo is a grantable, revocable, logged privilege. A UID 0 account **is** root directly and is easy to miss.

**Response:**
- Lock/remove the account (`userdel backup-svc`).
- Check whether anyone logged in as it and what it did.
- Find out how the attacker got root in order to create it.

## What I learned

- On a "new user" alert, **always check the UID**. The alert title doesn't tell you it's root — the raw log does.
- Identity in Linux is a number, not a name.
