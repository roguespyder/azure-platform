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
    CI --> Validate[Tests and build validation]
    Operator -->|Explicit workflow dispatch| Publish[Container publishing workflow]
    Publish -->|Immutable image| Registry
    Operator -->|Explicit workflow dispatch| Deploy[AKS deployment workflow]
    Deploy -->|OIDC federation| Entra
    Deploy -->|Deploy immutable image| AKS[Azure Kubernetes Service]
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

The following values describe the current development setup. Resource names,
quotas and SKU availability are environment-specific; use the Terraform
variables and operator configuration for another environment.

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

The development subscription currently permits four standard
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

The application is designed to authenticate to Azure OpenAI using AKS workload identity rather than API keys. The Kubernetes manifests contain example placeholders; configure environment-specific identity and endpoint values before deployment. Live provider acceptance is separate from local validation.

### Controlled AKS deployment

Pull requests and main-branch pushes run application tests and a container
build without deployment credentials. To publish an image, dispatch
**Publish Azure Platform container** from `main`; it reports the immutable
`sha256:` digest. Then dispatch **Controlled AKS deployment** from the `main`
branch with that digest. The
workflow requires the repository variables `AZURE_CLIENT_ID`,
`AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`, `AZURE_RESOURCE_GROUP`,
`AZURE_AKS_NAME`, `AZURE_WORKLOAD_IDENTITY_CLIENT_ID`,
`AZURE_OPENAI_ENDPOINT`, and `GHCR_PULL_SECRET_NAME`. It stops before Azure
authentication if required configuration is missing or invalid. The
`cloud-ai` namespace must already contain the named private GHCR pull secret.
The deployment workflow is restricted to manual dispatch from `main`. A
read-only review found that the configured Azure deployment identity's
main-branch federation subject does not match this repository. The earlier
main-branch deployment run reached Kubernetes, so the trust evidence is
inconsistent. Keep deployment disabled until the Azure owner confirms or
updates the federation to this repository's exact main-branch subject. The
endpoint, workload identity and GHCR pull-secret variables are also not
configured, and AKS is stopped. No live deployment is claimed by local
validation.

## Engineering roadmap

| Area | Status |
|---|---|
| Terraform and AKS foundation | Implemented |
| GitHub Actions and container delivery | Implemented |
| Federated identity and workload identity integration | Implemented; live AI acceptance to verify |
| Additional application node pool | Disabled pending quota |
| GitOps reconciliation | Planned |
| High availability | Not implemented in the initial environment |

## License

Licensed under the Apache License, Version 2.0. See [LICENSE](LICENSE).

---

<div align="center">

**RogueSpyder Technology & Engineering**

*Design / Build / Validate / Iterate*

[ RogueSpyder ](https://roguespyder.com) · [ GitHub ](https://github.com/roguespyder)

</div>
