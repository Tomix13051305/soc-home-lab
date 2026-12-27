# Case 03: SSH key persistence

**Attack:** Account Manipulation: SSH Authorized Keys
**MITRE ATT&CK:** T1098.004
**Caught by Wazuh:** yes. FIM, rule 550 (integrity checksum changed)
**Verdict:** escalate

## What happened

An attacker with access to the `student` account added their own SSH public key to `/home/student/.ssh/authorized_keys`. With that key in place they can log in over SSH **without a password**, at any time — even if the password is later changed. It is a quiet, durable backdoor.

## How Wazuh caught it

The login logs stayed silent. nothing was "wrong" from an authentication point of view. The change was caught by **File Integrity Monitoring (FIM)**, configured in realtime on the `.ssh` directories:

```
<directories check_all="yes" realtime="yes" report_changes="yes">/home/student/.ssh</directories>
```

- Rule **550** - "Integrity checksum changed"
- Path: `/home/student/.ssh/authorized_keys`

## Investigation

- A key appeared in `authorized_keys` that was not placed there by the user.
- No corresponding change ticket or admin action.
- Correlates with earlier brute-force activity against `student` (Case 01) — the likely way the attacker got in.

## Verdict: escalate

A persistence mechanism means an active intrusion, not noise.

**Response:**
- Remove the rogue key from `authorized_keys`.
- Check for `Accepted publickey for student` logins (did they already use it?).
- Check other users' `authorized_keys` for the same key.
- Lock the `student` account pending investigation.

## What I learned

- Logs can be silent while the system is being backdoored. FIM catches what authentication logs miss.
- A login is one thing; **persistence** (making sure you can come back) is what turns an incident into a breach.
