# LAB ONLY - prepares the Windows victim (audit, PowerShell logging, Sysmon, Wazuh agent).
# For the upcoming Windows machine; not run yet.
# Prepares the Windows victim: audit logs, PowerShell log, Sysmon, Wazuh agent.
# Run INSIDE the lab Windows VM, in PowerShell as administrator.
# Running it accepts the Sysmon licence (-accepteula).
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = 'Tls12'

$WazuhServer = '10.10.10.3'
$AgentVersion = '4.14.12-1'
$AgentName = 'windows-01'
$tmp = 'C:\lab-setup'

# Safety check: only run inside VirtualBox, never on the real PC
if ((Get-CimInstance Win32_ComputerSystem).Model -notmatch 'VirtualBox') {
    throw 'This is not a VirtualBox machine. Stopped.'
}
New-Item -ItemType Directory -Force $tmp | Out-Null

function Run($exe, $arguments) {
    & $exe @arguments
    if ($LASTEXITCODE -ne 0) { throw "$exe failed with code $LASTEXITCODE" }
}

Write-Host '1/4 Audit policy'
# GUIDs work in every Windows language
$audit = @{
    'Logon'                     = '{0CCE9215-69AE-11D9-BED3-505054503030}'
    'User account management'   = '{0CCE9235-69AE-11D9-BED3-505054503030}'
    'Security group management' = '{0CCE9237-69AE-11D9-BED3-505054503030}'
    'Other object access'       = '{0CCE9227-69AE-11D9-BED3-505054503030}'  # scheduled tasks, 4698
}
foreach ($name in $audit.Keys) {
    Run 'auditpol.exe' @('/set', "/subcategory:$($audit[$name])", '/success:enable', '/failure:enable')
}

Write-Host '2/4 PowerShell script block logging (event 4104)'
$key = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging'
New-Item -Path $key -Force | Out-Null
Set-ItemProperty -Path $key -Name EnableScriptBlockLogging -Value 1 -Type DWord

Write-Host '3/4 Sysmon'
Invoke-WebRequest 'https://download.sysinternals.com/files/Sysmon.zip' -OutFile "$tmp\Sysmon.zip" -UseBasicParsing
Expand-Archive "$tmp\Sysmon.zip" "$tmp\Sysmon" -Force
$sig = Get-AuthenticodeSignature "$tmp\Sysmon\Sysmon64.exe"
if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch 'Microsoft') { throw 'Sysmon signature is not valid' }
Invoke-WebRequest 'https://raw.githubusercontent.com/SwiftOnSecurity/sysmon-config/master/sysmonconfig-export.xml' -OutFile "$tmp\sysmonconfig.xml" -UseBasicParsing
if (Get-Service Sysmon64 -ErrorAction SilentlyContinue) {
    Run "$tmp\Sysmon\Sysmon64.exe" @('-c', "$tmp\sysmonconfig.xml")
} else {
    Run "$tmp\Sysmon\Sysmon64.exe" @('-accepteula', '-i', "$tmp\sysmonconfig.xml")
}

Write-Host '4/4 Wazuh agent'
$msi = "$tmp\wazuh-agent.msi"
Invoke-WebRequest "https://packages.wazuh.com/4.x/windows/wazuh-agent-$AgentVersion.msi" -OutFile $msi -UseBasicParsing
if ((Get-AuthenticodeSignature $msi).Status -ne 'Valid') { throw 'Wazuh agent signature is not valid' }
$p = Start-Process msiexec.exe -Wait -PassThru -ArgumentList "/i `"$msi`" /q WAZUH_MANAGER=$WazuhServer WAZUH_AGENT_NAME=$AgentName"
if ($p.ExitCode -notin 0, 3010) { throw "Agent installer failed with code $($p.ExitCode)" }

# Send the Sysmon and PowerShell channels to Wazuh too
$conf = 'C:\Program Files (x86)\ossec-agent\ossec.conf'
$text = [IO.File]::ReadAllText($conf)
foreach ($channel in 'Microsoft-Windows-Sysmon/Operational', 'Microsoft-Windows-PowerShell/Operational') {
    if ($text -notmatch [regex]::Escape($channel)) {
        $text += "`r`n<ossec_config>`r`n  <localfile>`r`n    <location>$channel</location>`r`n    <log_format>eventchannel</log_format>`r`n  </localfile>`r`n</ossec_config>`r`n"
    }
}
[IO.File]::WriteAllText($conf, $text, (New-Object Text.UTF8Encoding $false))
Restart-Service WazuhSvc

Get-Service Sysmon64, WazuhSvc | Format-Table Name, Status
Write-Host 'Done. Check the agent in the Wazuh dashboard.'
