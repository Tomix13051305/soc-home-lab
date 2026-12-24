# 02 - Wazuh server

Wazuh ships a ready virtual machine (OVA) with the server, the log storage and the web dashboard inside.

## 1. Download and check

```powershell
curl.exe -L -O https://packages.wazuh.com/4.x/vm/wazuh-4.14.12.ova
curl.exe -O https://packages.wazuh.com/4.x/checksums/wazuh/4.14.12/wazuh-4.14.12.ova.sha512
Get-FileHash wazuh-4.14.12.ova -Algorithm SHA512
```

The SHA-512 of the file matched the published one, so the download was not damaged.

## 2. Import

```powershell
VBoxManage import wazuh-4.14.12.ova --vsys 0 --vmname soc-wazuh --basefolder D:\soc-lab --cpus 4 --memory 8192
VBoxManage modifyvm soc-wazuh --nic1 natnetwork --nat-network1 SOCLab --graphicscontroller vmsvga --rtc-use-utc on
```

- `--nic1 natnetwork` moves the machine from the default bridged mode into the lab network.
- `vmsvga` and the UTC clock are the settings recommended in the Wazuh docs.

- Later changed to 1 CPU, because the machine froze with 4. See error 11 in the [error log](errors.md).

## 3. Clean snapshot

```powershell
VBoxManage snapshot soc-wazuh take 01-imported-clean
```

## 4. Start and open the dashboard

```powershell
VBoxManage startvm soc-wazuh --type headless
VBoxManage dhcpserver findlease --network=SOCLab --mac-address=<MAC>
VBoxManage dhcpserver modify --network=SOCLab --mac-address=<MAC> --fixed-address=10.10.10.3
VBoxManage natnetwork modify --netname SOCLab --port-forward-4 "wazuh-ui:tcp:[127.0.0.1]:8443:[10.10.10.3]:443"
```

The dashboard is then at `https://127.0.0.1:8443`. The rule listens on `127.0.0.1` only, so it opens from this PC and not from other devices at home.

## Where I got stuck

- **Fixed address before the first start.** `dhcpserver modify` said "DHCP server does not exist". The command worked once the machine had been started.
- **Dashboard did not open.** The port rule pointed to `10.10.10.10`, but the machine got `10.10.10.3`. Fixing the rule solved it.

## Still to do

- Change the default passwords.
