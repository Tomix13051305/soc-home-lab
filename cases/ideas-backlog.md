# Ideas for future cases

A backlog of attacks to add next, from easy to hard.

## Linux (current lab)

- **SSH key persistence** - the attacker appends their key to `authorized_keys`. Caught by Wazuh FIM (file integrity monitoring), a different mechanism from log rules. Easy.
- **Cron persistence** - the attacker adds a scheduled job so their code runs by itself. Caught via cron logs. Easy.
- **Reverse shell** - after the break-in the victim connects back to Kali and hands over a shell (`bash -i >& /dev/tcp/...`). Shows what happens right after access. Medium.
- **Privilege escalation via SUID** - a misconfigured SUID binary (from GTFOBins) lets a normal user become root. Medium.
- **Real vulnerability - DVWA** - a deliberately vulnerable web app on Ubuntu; SQL injection and command execution, caught via Apache logs in Wazuh. Harder, strong portfolio piece.

## Windows (after the Windows victim is set up)

- Case 03 - encoded PowerShell (T1059.001)
- Case 04 - autostart persistence (T1547.001, T1053.005)
- Case 05 - security log cleared (T1070.001)

## Defense, not just detection

- **Wazuh active response** - automatically block the attacker IP after a brute force. Shows response, not only detection.
