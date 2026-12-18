<div align="center">

<img src="https://raw.githubusercontent.com/roguespyder/roguespyder/main/assets/roguespyder-logo.png" width="160" alt="RogueSpyder Technology &amp; Engineering">

# RogueSpyder Azure Platform

**Cloud-native infrastructure. Secure delivery. Applied AI.**

![Status](https://img.shields.io/badge/Status-Active%20Development-a78bfa?style=flat-square) ![Cloud](https://img.shields.io/badge/Cloud-Azure-0891b2?style=flat-square) ![IaC](https://img.shields.io/badge/IaC-Terraform-a78bfa?style=flat-square) ![Platform](https://img.shields.io/badge/Platform-AKS-0891b2?style=flat-square) ![CI/CD](https://img.shields.io/badge/CI/CD-GitHub%20Actions-a78bfa?style=flat-square)

[Website](https://roguespyder.com) · [Engineering profile](https://github.com/roguespyder)

</div>

---

## Overview

An independent cloud platform engineering project focused on reproducible Azure infrastructure, secure application delivery and practical AI integration. The platform combines Terraform-managed infrastructure, managed Kubernetes and federated identities with a containerized application workload.

> **Development status:** Active engineering environment, not a production-ready or highly available reference deployment.

## Architecture

```mermaid
flowchart LR
    Dev[Developer] --> Repo[GitHub repository]
    Repo --> CI[GitHub Actions]
    CI -->|Build and publish| Registry[GitHub Container Registry]
    CI -->|OIDC federation| Entra[Microsoft Entra ID]
    CI -->|Deploy| AKS[Azure Kubernetes Service]
    Terraform -->|Provision| AKS
    Registry -->|Container image| AKS
    AKS --> App[Cloud AI application]
    App -->|Workload identity| AI[Azure OpenAI]
```

The diagram describes the intended delivery and identity architecture, not a claim that every external integration has passed live acceptance.

### Platform capabilities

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

## Reference environment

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

Run from the repository root with the appropriate Azure subscription and tooling configured. Review plans before applying or destroying infrastructure.

- `./rs_azure_provision.sh` — Terraform plan
- `./rs_azure_provision.sh --apply` — provision
- `./rs_azure_start.sh` — start AKS
- `./rs_azure_stop.sh` — stop AKS
- `./rs_azure_status.sh` — inspect platform
- `./rs_azure_destroy.sh` — destruction plan
- `./rs_azure_destroy.sh --destroy` — remove infrastructure

## Cost management

Initial VM retail price estimate (not a current quote): $0.182 per running hour,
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

The application is designed to authenticate to Azure OpenAI using AKS workload identity rather than API keys. Live provider acceptance and repository-wide secret scanning should be verified separately.

## Engineering roadmap

| Area | Status |
|---|---|
| Terraform and AKS foundation | Implemented |
| GitHub Actions and container delivery | Implemented |
| Federated identity and workload identity integration | Implemented; live AI acceptance to verify |
| Additional application node pool | Disabled pending quota |
| GitOps reconciliation | Planned |
| High availability | Not implemented in the initial environment |

---

<div align="center">

**RogueSpyder Technology & Engineering**

*Design / Build / Validate / Iterate*

[ RogueSpyder ](https://roguespyder.com) · [ GitHub ](https://github.com/roguespyder)

</div>
