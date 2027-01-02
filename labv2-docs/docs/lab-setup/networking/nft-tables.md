## to enable jumpbox as a router

apt update
apt install -y nftables

systemctl enable nftables

nft list ruleset > /etc/nftables.conf

systemctl restart nftables
systemctl status nftables --no-pager

nft add rule ip nat postrouting ip saddr 192.168.100.0/24 oifname "eth0" masquerade