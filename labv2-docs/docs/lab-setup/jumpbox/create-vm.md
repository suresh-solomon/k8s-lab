# Configure SSH key authentication for VS Code Remote - SSH

VS Code Remote - SSH may open separate SSH connections for server setup and tunneling. With password authentication, this can result in multiple password prompts. SSH key authentication, together with the Windows OpenSSH agent, lets both connections authenticate without repeatedly entering the account password.

## 1. Check for an existing key on Windows

In PowerShell, check whether you already have an Ed25519 key pair:

```powershell
Get-ChildItem $env:USERPROFILE\.ssh\id_ed25519*
```

If the files exist, you should see a private key (`id_ed25519`) and its public key (`id_ed25519.pub`). Only share or copy the public key. Never share the private key.

Display the public key:

```powershell
Get-Content $env:USERPROFILE\.ssh\id_ed25519.pub
```

If you do not have a key pair, create one before continuing:

```powershell
ssh-keygen -t ed25519
```

## 2. Install the public key on the remote account

From PowerShell, append the public key to the account's `authorized_keys` file. The examples below configure access to the jumpbox and an Ubuntu host; use only the command for each host you need:

```powershell
Get-Content $env:USERPROFILE\.ssh\id_ed25519.pub |
    ssh jumpbox@192.168.100.1 "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

```powershell
Get-Content $env:USERPROFILE\.ssh\id_ed25519.pub |
    ssh ubuntu@192.168.100.192 "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

Enter the remote account's password when prompted. Verify the permissions on the remote host:

```bash
ls -ld ~/.ssh
ls -l ~/.ssh/authorized_keys
```

If necessary, correct the permissions and ownership for the `jumpbox` account:

```bash
chmod 700 /home/jumpbox/.ssh
chmod 600 /home/jumpbox/.ssh/authorized_keys
chown -R jumpbox:jumpbox /home/jumpbox/.ssh
```

Adjust the home directory and account name if you installed the key for a different user.

## 3. Cache the key passphrase with the Windows SSH agent

If your private key has a passphrase, use the Windows OpenSSH Authentication Agent to avoid entering it for every connection. In an elevated PowerShell window, check the service:

```powershell
Get-Service ssh-agent
```

If the service is stopped, enable and start it:

```powershell
Set-Service -Name ssh-agent -StartupType Automatic
Start-Service ssh-agent
```

Add the private key to the agent:

```powershell
ssh-add $env:USERPROFILE\.ssh\id_ed25519
```

Enter the key's passphrase when prompted.

Verify that the key is loaded:

```powershell
ssh-add -l
```