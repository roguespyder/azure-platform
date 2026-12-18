# Azure AI integration

## Platform and model

Microsoft Foundry is Microsoft's platform for discovering, evaluating,
deploying and operating AI models. This demonstration uses an Azure OpenAI
deployment exposed through the Foundry ecosystem. The FastAPI application
calls the Azure OpenAI v1 chat completions API from AKS.

| Setting | Value |
|---|---|
| Account | An Azure OpenAI resource configured by the operator |
| Endpoint | `https://<your-resource>.openai.azure.com/` |
| Deployment/model | `gpt-4.1-mini` |
| Model version | `2025-04-14` |
| SKU | `GlobalStandard`, capacity 1 |

The deployment name is passed as the API model. The application reads the
endpoint and deployment from `AZURE_OPENAI_ENDPOINT` and
`AZURE_OPENAI_DEPLOYMENT`. No API key is stored or requested. Responses are
limited to 256 tokens; request timeout is 20 seconds with one bounded retry.
Health and readiness report application process health and remain available
when AI configuration is absent. `/api/info` reports configuration, not
inference health.

## Two identity relationships

GitHub Actions and the AKS application have separate Azure trust paths.

1. **GitHub Actions to Azure:** the manually dispatched deployment workflow
   is restricted to `main` and requests a GitHub OIDC token with
   `id-token: write`; routine CI and image publication do not receive one.
   `azure/login` exchanges the short-lived token through the configured Entra
   federated identity credential. Run 49952801544 completed Azure login and
   the AKS deployment job successfully. The current Azure CLI session could
   not list the Entra application registration or its federated credentials,
   so the credential's exact subject was not independently rechecked in this
   documentation review. The successful workflow is evidence that the
   configured authentication path worked for that run.
2. **AKS workload to Azure OpenAI:** the `cloud-ai` Kubernetes service account
   is federated as `system:serviceaccount:cloud-ai:cloud-ai` to an operator
   configured managed identity. Set its client ID in the service account
   annotation and grant the identity Cognitive Services OpenAI User at the
   account scope. AKS projects a workload identity
   token; `WorkloadIdentityCredential` exchanges it for an Entra token scoped
   to `https://cognitiveservices.azure.com/.default`.

The pod opts in with `azure.workload.identity/use: "true"`. Its normal
Kubernetes service account token automount remains disabled. No token or
credential material is returned by the application.

## Connectivity and operations

The pod calls the Azure OpenAI public service endpoint over outbound HTTPS.
This repository does not create a public application ingress or load
balancer; the Kubernetes application service is `ClusterIP`. Azure endpoint
reachability, DNS, role assignment propagation, model availability and quota
can still affect an inference request.

Run local tests and build the container with:

    ./rs_validate_app.sh

Container publication and AKS deployment use separate manual workflows from
`main`. Publication reruns tests and validates the container build, then
reports an immutable digest. Deployment requires that digest and the repository
variables `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`,
`AZURE_SUBSCRIPTION_ID`, `AZURE_RESOURCE_GROUP`, `AZURE_AKS_NAME`,
`AZURE_WORKLOAD_IDENTITY_CLIENT_ID`, `AZURE_OPENAI_ENDPOINT`, and
`GHCR_PULL_SECRET_NAME`. The `cloud-ai` namespace must already contain that
private GHCR pull secret. The deployment identity does not receive Kubernetes
Secret read access. The workflow renders the Kubernetes placeholders and
stops before Azure login if required values are missing or malformed.
Untrusted pull requests cannot reach either workflow's privileged job.

Repository variables currently include the deployment identity and AKS selection values, but not `AZURE_WORKLOAD_IDENTITY_CLIENT_ID`, `AZURE_OPENAI_ENDPOINT` or `GHCR_PULL_SECRET_NAME`; these are required by the deployment workflow. The `cloud-ai` namespace must already contain the named private GHCR pull secret. The Azure CLI session used for this review could not enumerate Entra federated credentials. The exact subject therefore remains unverified here; no current evidence establishes a subject mismatch.

For explicit live acceptance, with AKS running and the repository-local
`.kube/azure-platform.kubeconfig` available:

    ./rs_validate_azure_app.sh

This checks deployment readiness, service account configuration, health,
readiness and runtime configuration, then makes one small billable inference
request. To view the browser separately, start a port-forward:

    kubectl --kubeconfig .kube/azure-platform.kubeconfig -n cloud-ai \
      port-forward service/cloud-ai 8080:80

Open `http://127.0.0.1:8080`. Live inference is intentionally excluded from
routine CI to control usage and cost.

## Cost and infrastructure ownership

GlobalStandard capacity is not a spending cap. Token usage, deployment
availability and billing depend on Azure pricing and account configuration;
review Cost Management for actual charges. Keep the AKS development cluster
stopped when it is not in use, while accounting for retained-resource charges.

The AI account, model deployment, application managed identity, federated
credential and role assignment were created through Azure CLI for this
phase. They are not yet represented in Terraform and require reconciliation
before relying on Terraform for their lifecycle. No additional resources are
created by the application deployment.

## Verification and technical debt

Live acceptance passed on 2026-12-16 after deploying commit
`761abbe33f5ab530f30a9dc4190221c77b8d1e08`. GitHub Actions run
`49952801544` passed its Python tests, image publication and AKS deployment
jobs. The repository-local acceptance script verified deployment readiness,
workload identity configuration, health, readiness and configured model
information; one real `/api/chat` request returned a nonempty response. The
script does not print model content or identity tokens. During this review,
Azure CLI returned an enabled authenticated account, but Entra application
and federated-credential enumeration was unavailable. Current AKS role query
showed AKS Cluster User and AKS RBAC Cluster Admin assignments at cluster
scope; it did not independently establish namespace-level role bindings.
The successful deployment run and acceptance evidence demonstrate that the
application deployment completed, while exact federation subject and
namespace authorization configuration remain unverified by current read-only
queries.

GitHub Actions currently reports Node.js deprecation warnings for one or
more JavaScript actions. Update or replace affected actions before GitHub's
announced runner runtime deadlines; action version and runtime compatibility
remain CI maintenance work.
