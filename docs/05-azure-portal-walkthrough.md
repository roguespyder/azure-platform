# Azure Portal Walkthrough

## Resource groups

Navigate to Resource Groups.

Inspect:

- rg-roguespyder-platform
- rg-roguespyder-platform-nodes
- NetworkWatcherRG

The platform resource group contains the AKS resource.
The node resource group contains Azure-managed supporting resources.

NetworkWatcherRG was automatically created by Azure.

## AKS navigation

| Portal location | Purpose | CLI equivalent |
|---|---|---|
| Overview | Cluster configuration and status | az aks show |
| Activity log | Azure management operations | az monitor activity-log list |
| Access control (IAM) | Azure role assignments | az role assignment list |
| Kubernetes resources / Namespaces | Namespace inventory | kubectl get ns |
| Kubernetes resources / Workloads | Application and system workloads | kubectl get deployments,pods -A |
| Services, gateways and ingresses | Kubernetes networking | kubectl get svc,ingress -A |
| Settings / Networking | Cluster network configuration | az aks show |
| Cost analysis | Infrastructure spending | Azure Cost Management |

## Phase 03A acceptance

Portal inspection confirmed:

- Platform resource group exists.
- AKS node resource group exists.
- Terraform resource tags are visible.
- AKS creation succeeded in the Activity Log.
- Four initial Kubernetes namespaces are Active.
- All six system deployments are fully Ready.
- All four initial Kubernetes services report OK.
- Operator has subscription Owner and AKS administrative access.
- Azure CNI Overlay networking matches the Terraform configuration.

The resource group reports no ARM template deployments.
This is expected because Terraform provisions through Azure APIs.

The Portal offers additional monitoring features. Do not enable
additional paid services without reviewing their cost.
