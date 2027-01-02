# Lab v2 Documentation

Documentation for a Hyper-V lab with a Debian jumpbox, network services, and Kubernetes hosts.

## Lab overview
file locations `G:\home-lab-repo`
domain : `k8s.lab`

| Hostname | IP address | Role |
| ---------------| ---------------------| ------------------------------- |
| `jumpbox`      | `192.168.100.1/24`   | Gateway and network services    |
| `Hyper-V-Host` | `192.168.100.2/24`   | Hyper-V host                    |
| `coreplatform` | `192.168.100.200/24` | Argocd,Vault,Authentik,Prometheus,Grafana, certmanager, harbour ,trivy                         |
| `k3s1`         | `192.168.100.201/24` | K3s node                        |
| `k3s2`         | `192.168.100.202/24` | K3s node                        |
| `k3s3`         | `192.168.100.203/24` | K3s node                        |
| `vm01`         | `192.168.100.204/24` | Application VM                  |
| `vm02`         | `192.168.100.205/24` | Application VM                  |
| `vm03`         | `192.168.100.206/24` | Application VM Django,postgres  |

```



```

The `jumpbox` provides DHCP, DNS, routing, NGINX, NFS, and TFTP services for the `192.168.100.0/24` subnet. It has one network interface for upstream connectivity and one for the lab network.

`coreplatform` is a single-node Kubernetes host for core infrastructure. The `k3s1`–`k3s3` hosts form the K3s lab, while `vm01`–`vm03` are available for workloads that require separate virtual machines.

## Network overview

```mermaid
flowchart TD
    internet((Internet)) --> jumpbox
    subgraph Hyper-V lab network
        jumpbox["jumpbox<br/>Gateway and network services"]
        jumpbox --> coreplatform
        jumpbox --> k3s1
        jumpbox --> k3s2
        jumpbox --> k3s3
        jumpbox --> vm01
        jumpbox --> vm02
        jumpbox --> vm03
    end
end
```

## SSH command.

ssh ubuntu@coreplatform  - coreplatform.k8s.lab
ssh ubuntu@k3s1  - k3s1.k8s.lab
ssh ubuntu@k3s2  - k3s2.k8s.lab
ssh ubuntu@k3s3  - k3s3.k8s.lab
ssh ubuntu@vm01  - vm01.k8s.lab
ssh ubuntu@vm02  - vm02.k8s.lab
ssh ubuntu@vm03  - vm03.k8s.lab


## ssh connection setup passwordless
```
ssh-keygen -t ed25519 -C "jumpbox-to-ubuntu"

```
Public key
```
/home/jumpbox/.ssh/id_ed25519.pub

```
copy public key to remote server
```
ssh-copy-id ubuntu@coreplatform
ssh-copy-id ubuntu@k3s1
ssh-copy-id ubuntu@k3s2
ssh-copy-id ubuntu@k3s3
ssh-copy-id ubuntu@vm01
ssh-copy-id ubuntu@vm02
ssh-copy-id ubuntu@vm03
```

## Documentation

Use the navigation to browse setup guides for the [jumpbox](jumpbox/jumpbox-setup.md), [network services](networking/dhcp.md), [PXE boot](hyper-v/pxe-boot/108-jumpbox-PXE-boot.md), and [containers](containers/112-jumpbox-container-podman.md).