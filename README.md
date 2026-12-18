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

The application uses AKS workload identity for Azure OpenAI authentication. Local validation does not establish live provider availability.

### Controlled AKS deployment

Pull requests and main-branch pushes run application tests and container build validation. Separate manual workflows publish an immutable image digest and deploy that digest to AKS from `main`. The deployment workflow requests a GitHub OIDC token, authenticates with `azure/login`, obtains non-admin AKS credentials using `kubelogin`, and applies the application manifests in the `cloud-ai` namespace. The workflow requires repository variables for Azure identity and cluster selection, plus workload identity, Azure OpenAI endpoint and GHCR pull-secret configuration.

The workflow and Azure identity are configured for GitHub OIDC federation. The successful deployment recorded below confirms Azure authentication and AKS API access for that run. Terraform enables AKS Azure RBAC integration; the workflow uses non-admin cluster credentials and namespace-scoped manifests. This documents the workflow's exercised access path, not a claim that every role assignment or namespace authorization rule was independently inspected in the current Azure CLI session.

Recent successful deployment evidence is recorded in [Azure AI integration](docs/11-azure-ai-integration.md). Current repository variables do not include the workload identity client ID, AI endpoint or GHCR pull-secret name, so a new deployment requires those values and a pre-created pull secret. The active Azure CLI session could not list Entra application registrations or federated credentials; the exact credential subject was not independently queried in this review. No new live deployment was performed.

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
