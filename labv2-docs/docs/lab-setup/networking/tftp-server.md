```
apt update
apt install -y tftpd-hpa
```

```
systemctl status tftpd-hpa
 
```

## Disable IPv6

nano /etc/default/tftpd-hpa

```
TFTP_USERNAME="tftp"
TFTP_DIRECTORY="/srv/tftp"
TFTP_ADDRESS="192.168.100.1:69"
TFTP_OPTIONS="--ipv4 --secure"
```

```
systemctl status tftpd-hpa
ss -lunp | grep ':69'
```