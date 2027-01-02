
# DHCP server setup

## install dhcp server
```
apt update
apt install curl apt-transport-https -y


```

## configure DHCP server

Includes configuration for PX booting.

```
 nano /etc/kea/kea-dhcp4.conf
```

```
{
    "interfaces-config": {
        "interfaces": [ "eth1" ]
    },

    "lease-database": {
        "type": "memfile",
        "persist": true,
        "name": "/var/lib/kea/kea-leases4.csv"
    },

    "valid-lifetime": 86400,
    "renew-timer": 43200,
    "rebind-timer": 75600,
    "client-classes": [
        {
            "name": "pxe-bios",
            "test": "substring(option[60].hex,0,20) == 'PXEClient:Arch:00000'",
            "boot-file-name": "bios/pxelinux.0"
        },
        {
            "name": "pxe-efi64",
            "test": "substring(option[60].hex,0,20) == 'PXEClient:Arch:00007'",
            "boot-file-name": "efi64/syslinux.efi"
        }
    ],
    "subnet4": [
        {
            "id": 1,
            "subnet": "192.168.100.0/24",

            "pools": [
                {
                    "pool": "192.168.100.100 - 192.168.100.200"
                }
            ],

            "option-data": [
                {
                    "name": "routers",
                    "data": "192.168.100.1"
                },
                {
                    "name": "domain-name-servers",
                    "data": "192.168.100.1"
                },
                {
                    "name": "domain-name",
                    "data": "k8s.lab"
                }
                {
                    "name": "time-servers",
                    "data": "192.168.100.1"
                },
                {
                    "name": "ntp-servers",
                    "data": "192.168.100.1"
                }
            ]
            "reservations": [
                {
                    "hw-address": "00:15:5d:00:8a:3d",
                    "ip-address": "192.168.100.250",
                    "hostname": "someserver"
                }
                // You can add more reservations here.
            ]
        }
    ]
}
```


## Restart service

systemctl restart kea-dhcp4-server
systemctl status kea-dhcp4-server

## check logs
```

journalctl -u kea-dhcp4-server -n 50 --no-pager -o cat

```

## Check listening ports
```
ss -lunp | grep ':67'

```