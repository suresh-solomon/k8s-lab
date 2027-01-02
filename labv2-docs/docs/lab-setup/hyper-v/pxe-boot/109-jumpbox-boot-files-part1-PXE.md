# PXE bootfiles

When a VM has Remote booting enabled, they look for PXE boot files. 

Here we prepare these files in the tftp folder .

syslinux-6.04-pre1-PXE-specific.tar
root@debian:/home/jumpbox/git-repo/kubernetes-lab/syslinux-files# 

Extract to PXE boot files
from `/home/jumpbox/git-repo/kubernetes-lab/syslinux-files`

```
tar -xf syslinux-6.04-pre1-PXE-specific.tar \
    -C /srv/tftp \
    --strip-components=1

```

Check files 

```
ls -lah /srv/tftp

```

# Check the files via webserver

http://192.168.100.1/tftp/



