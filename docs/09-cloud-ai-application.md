# RogueSpyder Cloud AI

## Objective

Build an Azure-native AI application that demonstrates infrastructure
provisioning, container packaging, automated testing, continuous
delivery, cloud identity and AI model integration.

## Application architecture

    GitHub repository
        |
        v
    GitHub Actions
        |
        v
    GitHub Container Registry
        |
        v
    Azure Kubernetes Service
        |
        v
    Python FastAPI application
        |
        v
    Microsoft Foundry / Azure OpenAI (future integration)

## Application endpoints

| Endpoint | Purpose |
|---|---|
| / | Browser interface |
| /healthz | Kubernetes liveness probe |
| /readyz | Kubernetes readiness probe |
| /api/info | Non-sensitive runtime information |
| /api/chat | Future AI inference interface |
| /docs | Interactive OpenAPI documentation |

The chat endpoint intentionally returns HTTP 503 until a real
AI provider is configured. Application readiness does not imply
AI provider readiness.

## Local development

Run the reusable validation script:

    ./rs_validate_app.sh

Start the local application after validation:

    .venv/bin/python -m uvicorn app.main:app --port 8080

Open http://localhost:8080 in a browser.

## Container security

The application runs as a non-root user. Kubernetes manifests
drop Linux capabilities, prohibit privilege escalation and use
a read-only root filesystem.

The default Kubernetes service account token is not mounted.

## Continuous integration

GitHub Actions tests Python code and builds the container image.

Successful main-branch workflows publish images to GHCR.
Pull requests build and test without publishing.

The initial manifest uses the main image tag for development.
The deployment phase will introduce immutable image references.

Dependency lock files and action commit-SHA pinning are deferred
hardening tasks.

## Microsoft Foundry integration

Future work will include:

- Azure AI resource and model availability discovery.
- Terraform-managed Foundry infrastructure where supported.
- Model deployment and inference cost evaluation.
- AKS workload identity and least-privilege Azure permissions.
- Real inference requests from the FastAPI backend.
- Provider readiness and error handling.
- Token usage and cost awareness.

No model credentials or AI resources are introduced in this phase.

## GitHub Actions versus GitOps

GitHub Actions executes automated tests and container builds.

Continuous delivery will authenticate to Azure using GitHub OIDC
federation and deploy an approved application revision.

Flux will later demonstrate continuous reconciliation from Git.

GitHub OIDC federation and AKS workload identity are separate
trust relationships with different purposes.

## Current limitations

- Single-node AKS development cluster.
- No external application ingress.
- No configured AI provider.
- No automated Azure deployment yet.
- GHCR package visibility requires verification.
- Foundry model availability and quota require verification.
