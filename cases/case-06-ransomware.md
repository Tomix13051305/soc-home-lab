# Case 06 — Ransomware

**Attack:** Data Encrypted for Impact
**MITRE ATT&CK:** T1486
**Caught by Wazuh:** yes. FIM, a burst of ~30 syscheck events (added / deleted / modified) plus a ransom note
**Verdict:** escalate (critical)

## What happened

An attacker ran ransomware against the `student` user's documents. In a couple of seconds, twelve files in `/home/student/documents` were "encrypted": each original `.txt` was deleted and replaced with a `.locked` version, and a ransom note `README_RESTORE_FILES.txt` was dropped demanding payment in Bitcoin.

## How Wazuh caught it

FIM in realtime on the documents directory caught the whole burst at once:

- ~30 syscheck events in seconds: **13 added**, **12 deleted**, **5 modified**
- New files all ending in **`.locked`**
- A new file `README_RESTORE_FILES.txt` (the ransom note)

Ransomware is not a single alert — it is a **pattern**: a high volume of file changes in a very short window.

## Investigation: the three signals

1. **Mass delete + add in seconds**: originals destroyed, replaced in bulk.
2. **`.locked` extension** on every new file: the encryption marker.
3. **Ransom note** demanding payment:the confirming signal. There is no ransomware without one.

## Verdict: escalate (critical)

**Response (order matters):**
1. **Isolate the host from the network first** — ransomware spreads to network shares and other machines; containment beats cleanup.
2. Identify patient zero.
3. **Do not pay** payment does not guarantee recovery and funds the attackers.
4. Restore from backups.
5. Close the entry vector and rotate compromised credentials.

## What I learned

- Detect ransomware by the **pattern and volume** of events, not by a single alert.
- For this class of incident, the first response is **containment (isolate)**, not investigation.
