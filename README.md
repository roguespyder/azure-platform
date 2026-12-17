# RogueSpyder Azure Platform

Cloud-native platform engineering on Microsoft Azure.

## Architecture

- Azure Kubernetes Service
- Terraform infrastructure as code
- Microsoft Entra authentication
- Azure RBAC
- Azure CNI Overlay networking
- Managed identities
- GitHub Actions CI/CD with immutable image deployment
- GitHub Container Registry
- GitHub-to-Azure OIDC federation
- GitOps reconciliation (planned)

## Initial infrastructure

| Component | Configuration |
|---|---|
| Region | Central US |
| Kubernetes | 1.36.6 |
| AKS tier | Free |
| System VM | Standard_D4as_v7 |
| System nodes | 1 |
| CPU | 4 vCPUs |
| Memory | 16 GiB |
| Architecture | AMD64 |

The optional application node pool uses Standard_D2as_v7
VMs with autoscaling from zero to three nodes.

The application pool remains disabled until sufficient
Azure compute quota is available.

## Operational entry points

- `./rs_azure_provision.sh` — Terraform plan
- `./rs_azure_provision.sh --apply` — provision
- `./rs_azure_start.sh` — start AKS
- `./rs_azure_stop.sh` — stop AKS
- `./rs_azure_status.sh` — inspect platform
- `./rs_azure_destroy.sh` — destruction plan
- `./rs_azure_destroy.sh --destroy` — remove infrastructure

## Cost management

Initial VM retail price: $0.182 per running hour,
excluding storage and networking.

Stop the cluster between development sessions.

AKS Free tier eliminates the management fee, not the
underlying infrastructure charges.

Stopped clusters may retain billable disks and networking.

Budget alerts do not enforce a hard spending limit.

## Security

Terraform state is maintained locally and excluded from Git.

Preserve state securely for reliable infrastructure teardown.

Azure Kubernetes configuration is isolated from existing
homelab Kubernetes contexts.

## Development limitations

The trial subscription currently permits four standard
regional vCPUs.

This initial single-node platform is not highly available.
Additional node pools and surge upgrades require more quota.

SKU availability and Terraform planning do not guarantee
successful Azure provisioning.

## RogueSpyder Cloud AI

The application layer is a Python FastAPI service with a lightweight
browser interface, automated tests and container-based delivery.

The intended AI backend is Microsoft Foundry / Azure OpenAI.

Application documentation:
[Cloud AI architecture](docs/09-cloud-ai-application.md) and
[Azure AI integration](docs/11-azure-ai-integration.md).

Validate locally:

    ./rs_validate_app.sh

The application uses AKS workload identity for Azure OpenAI and does not
require or contain API keys.
