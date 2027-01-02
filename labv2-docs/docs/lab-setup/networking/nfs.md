Bashi script to setup NFS server to serve `ubuntu-24.04.4-live-server-amd64.iso`

```
# ============================================================
# Ubuntu ISO -> NFS Server
# Debian 13
# ============================================================

# 1. Install required packages
apt update
apt install -y wget nfs-kernel-server

# 2. Create directories
mkdir -p /srv/tftp/iso
mkdir -p /srv/isoubuntu

# 3. Download Ubuntu ISO
wget -P /srv/tftp/iso \
https://releases.ubuntu.com/24.04.4/ubuntu-24.04.4-live-server-amd64.iso

# 4. Mount ISO
mount -o loop,ro -t iso9660 \
/srv/tftp/iso/ubuntu-24.04.4-live-server-amd64.iso \
/srv/isoubuntu

# 5. Verify ISO
ls -lah /srv/isoubuntu

# 6. Configure permanent mount
nano /etc/fstab

# Add:
# /srv/tftp/iso/ubuntu-24.04.4-live-server-amd64.iso /srv/isoubuntu iso9660 loop,ro 0 0

# 7. Test fstab
umount /srv/isoubuntu
mount -a

# 8. Verify
findmnt /srv/isoubuntu
ls -lah /srv/isoubuntu

# 9. Configure NFS
nano /etc/exports

# Add:
# /srv/isoubuntu 192.168.100.0/24(async,ro,no_subtree_check,no_root_squash)
# install tools
apt update
apt install -y nfs-kernel-server nfs-common

# 10. Reload NFS exports
exportfs -arv

# 11. Enable/start services
systemctl enable --now rpcbind
systemctl enable --now nfs-server

# 12. Verify NFS
systemctl is-active nfs-server
/usr/sbin/exportfs -v
/usr/sbin/showmount -e 192.168.100.1

```