# setup DNS Server

Enter sudo mode
```
 apt update
 apt install -y bind9 bind9-utils dnsutils

```

## check if DNS server is running

```
systemctl status bind9
```

## Configure Bind
`nano /etc/bind/named.conf.options`

```
options {
        directory "/var/cache/bind";

        listen-on {
                127.0.0.1;
                192.168.100.1;
        };

        listen-on-v6 { none; };

        allow-query {
                localhost;
                192.168.100.0/24;
        };

        recursion yes;

        forwarders {
                192.168.0.1;
                1.1.1.1;
                8.8.8.8;
        };

        forward only;

        dnssec-validation auto;
};
```


## Configure zone k8s.lab

```
nano /etc/bind/named.conf.local
```

```
zone "k8s.lab" {
        type master;
        file "/etc/bind/db.k8s.lab";
};
# reverse lookup
zone "100.168.192.in-addr.arpa" {
        type master;
        file "/etc/bind/db.192.168.100";
};
```


## Create Forward DNS zone

```
nano /etc/bind/db.k8s.lab
```

```
$TTL 86400
@       IN      SOA     jumpbox.k8s.lab. admin.k8s.lab. (
                        2026091501
                        3600
                        1800
                        604800
                        86400
)

        IN      NS      jumpbox.k8s.lab.

jumpbox         IN      A       192.168.100.1
hyper-v-host    IN      A       192.168.100.2
coreplatform    IN      A       192.168.100.200
argocd          IN      A       192.168.100.200
k3s1            IN      A       192.168.100.201
k3s2            IN      A       192.168.100.202
k3s3            IN      A       192.168.100.203

vm01            IN      A       192.168.100.204
vm02            IN      A       192.168.100.205
vm03            IN      A       192.168.100.206
django          IN      A       192.168.100.206
postgres        IN      A       192.168.100.206

```


## Create reverse DNS

```
nano /etc/bind/db.192.168.100
```

```
$TTL 86400
@       IN      SOA     jumpbox.k8s.lab. admin.k8s.lab. (
                        2026091501
                        3600
                        1800
                        604800
                        86400
)

        IN      NS      jumpbox.k8s.lab.

1       IN      PTR     jumpbox.k8s.lab.
2       IN      PTR     hyper-v-host.k8s.lab.
200     IN      PTR     coreplatform.k8s.lab.

201     IN      PTR     k3s1.k8s.lab.
202     IN      PTR     k3s2.k8s.lab.
203     IN      PTR     k3s3.k8s.lab.

204     IN      PTR     vm01.k8s.lab.
205     IN      PTR     vm02.k8s.lab.
206     IN      PTR     vm03.k8s.lab.

```


## Validate Bind configuration

```
named-checkconf # no returns


named-checkzone k8s.lab /etc/bind/db.k8s.lab

named-checkzone 100.168.192.in-addr.arpa /etc/bind/db.192.168.100

```

## Restart bind

```
systemctl restart bind9
systemctl status bind9

```

## check if server is listening

```
ss -lntup | grep ':53'
```

