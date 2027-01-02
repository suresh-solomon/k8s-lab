# Connect to the jumpbox from the Hyper-V host

Assign the Hyper-V host an address on the lab subnet before connecting to the jumpbox at `192.168.100.1`.

## 1. Configure the Hyper-V host network adapter

Use a static IP address on the host's lab-facing adapter. Do not configure a default gateway on this adapter: the host's other network adapter should provide the default route. Having two default gateways can cause intermittent connectivity issues.

Run the following in **Windows Terminal as Administrator**. Update the adapter-name filter if your lab adapter has a different name:

```powershell
$ifindex = (Get-NetAdapter | Where-Object { $_.Name -like "*192.168.100.0*" }).InterfaceIndex
New-NetIPAddress -InterfaceIndex $ifindex -IPAddress 192.168.100.2 -PrefixLength 24
Set-DnsClientServerAddress -InterfaceIndex $ifindex -ServerAddresses "192.168.100.1"
```

## 2. Verify network connectivity

Check that the lab adapter has the expected address:

```powershell
Get-NetIPAddress -InterfaceIndex (Get-NetAdapter | Where-Object { $_.Name -like "*192.168.100.0*" }).InterfaceIndex
```

Then test connectivity to the jumpbox:

```powershell
ping 192.168.100.1
```

If the ping fails, check the adapter selection, IP address, subnet prefix, and cable or virtual-switch connection. Also confirm that the lab adapter has no default gateway.

## 3. Connect over SSH

From Windows Terminal or another SSH client, connect to the jumpbox:

```powershell
ssh root@192.168.100.1
```

Authenticate with the account credentials configured on the jumpbox. For passwordless sign-in, follow [Configure SSH key authentication](create-vm.md).