# Azure Platform Architecture

## Purpose

RogueSpyder Azure Platform is a hands-on platform engineering
environment for learning Azure, Terraform, Kubernetes, identity
management, GitHub Actions and automated application delivery.

The environment complements the existing RogueSpyder K3s homelab.

## Architecture

GitHub Repository
    |
    | Terraform / Azure Resource Manager API
    v
Azure Subscription
    |
    +-- rg-roguespyder-platform
    |       |
    |       +-- AKS managed Kubernetes cluster
    |       +-- Azure RBAC role assignment
    |
    +-- rg-roguespyder-platform-nodes
    |       |
    |       +-- Azure-managed compute and networking
    |
    +-- NetworkWatcherRG
            |
            +-- Azure network diagnostics

## Infrastructure baseline

| Component | Configuration |
|---|---|
| Region | Central US |
| AKS cluster | aks-roguespyder-platform |
| Kubernetes | 1.36.6 |
| AKS pricing tier | Free |
| System node pool | system |
| Node count | 1 |
| VM size | Standard_D4as_v7 |
| CPU | 4 vCPUs |
| Memory | 16 GB |
| Operating system | Ubuntu 24.04 |
| OS disk | 64 GB managed disk |
| Container runtime | containerd |
| Networking | Azure CNI Overlay |
| Pod CIDR | 10.244.0.0/16 |
| Service CIDR | 10.96.0.0/16 |
| Cluster DNS | 10.96.0.10 |
| Outbound networking | Azure Load Balancer |
| Authentication | Microsoft Entra ID |
| Authorization | Azure RBAC |
| Local AKS accounts | Disabled |
| OIDC issuer | Enabled |
| Workload identity | Enabled |

## Azure compared with the homelab

| Homelab concept | Azure equivalent |
|---|---|
| Physical server | Azure virtual machine |
| Kubernetes worker | AKS node |
| Group of compute servers | AKS node pool |
| Self-managed K3s control plane | Azure-managed AKS control plane |
| Physical LAN | Azure Virtual Network |
| Firewall rules | Network Security Groups |
| MetalLB | Azure Load Balancer |
| Local storage | Azure Managed Disks |
| Local identity management | Microsoft Entra ID |
| Kubernetes RBAC | Azure RBAC integration |
| Infrastructure scripts | Terraform configuration |
| Infrastructure inventory | Azure Resource Manager |

These are conceptual comparisons, not exact feature equivalents.

## Design decisions

- Use Terraform as the infrastructure source of truth.
- Keep application deployment separate from infrastructure provisioning.
- Use Microsoft Entra authentication instead of static administrator credentials.
- Use a single node to limit development costs.
- Use ClusterIP services and port forwarding for initial application access.
- Use GitHub Actions for application testing and delivery.
- Introduce GitHub OIDC federation before automated Azure deployment.
- Avoid permanent Azure client secrets.

## Development limitations

This is not a production high-availability environment.

The cluster has one worker node, a publicly accessible authenticated
Kubernetes API endpoint and no configured network policy engine.

Advanced monitoring, private networking, additional node capacity,
production security controls and remote Terraform state are deferred.

The current AKS OIDC issuer supports Kubernetes workload identity.
GitHub Actions federation is a separate identity configuration that
will be implemented during the CI/CD phase.
