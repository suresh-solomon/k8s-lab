
# Install and validate cloud-init

Install `cloud-init` on the system where you want to validate a user-data file:

```bash
sudo apt update
sudo apt install -y cloud-init
```

Validate a user-data file with:

```bash
cloud-init schema --config-file /path/to/user-data
```

