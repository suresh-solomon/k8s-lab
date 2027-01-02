# Steps to check and enable IP forwarding

```
export PATH=$PATH:/usr/sbin:/sbin

# check if IP forwarding is enabled
sysctl net.ipv4.ip_forward

```
## Configure
```
nano /etc/sysctl.d/99-lab-router.conf
# add
net.ipv4.ip_forward=1
#reload
sysctl --system
# validate
sysctl net.ipv4.ip_forward


```

## ROuting

```
apt install -y iptables
```


```
#check if routing configured
iptables -t nat -L -n -v

# add rule
iptables -t nat -A POSTROUTING -s 192.168.100.0/24 -o eth0 -j MASQUERADE

# allow forwarding
iptables -A FORWARD -i eth1 -o eth0 -j ACCEPT
iptables -A FORWARD -i eth0 -o eth1 -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
```

```
# check service
systemctl status nftables

#check IP tables config
iptables -V
iptables -L FORWARD -n -v
```

                    Internet
                       │
                 192.168.0.1
                       │
                 eth0 192.168.0.26
                       │
                 ┌─────┴─────┐
                 │   Debian  │
                 │  Router   │
                 │ DHCP/DNS  │
                 │ TFTP/NFS  │
                 └─────┬─────┘
                       │
                 eth1 192.168.100.1
                       │
              192.168.100.0/24
                 │      │      │
              Ubuntu   k3s   other VMs
