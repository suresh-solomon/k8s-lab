# OS boot files

While PXE enables remote booting, there must be an OS to load. Here the OS from Ubuntu is used to load the initial menu for boot selection.


## Step1 ISO image 
Ensure the Ubuntu ISO is mounted. See the [NFS server setup](../../networking/nfs.md).

```
ls /srv/isoubuntu

```

## Step 2  Extract `vmlinuz` and `initrd

```
#create ubuntu folder to store the boot files.
# this way we can have boot files for multple distros if required.
mkdir -p /srv/tftp/ubuntu/casper

# copy files
cp  /srv/isoubuntu/casper/vmlinuz /srv/tftp/ubuntu/casper
cp  /srv/isoubuntu/casper/initrd /srv/tftp/ubuntu/casper

```
## Validate if files extracted

http://192.168.100.1/tftp/ubuntu/casper/