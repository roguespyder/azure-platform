# Terraform Learning Guide

## What Terraform does

Terraform describes the desired infrastructure in configuration files
and uses provider APIs to reconcile actual infrastructure with that
configuration.

For this project, the AzureRM provider communicates with Azure
Resource Manager.

## Important files

| File | Purpose |
|---|---|
| terraform/versions.tf | Terraform and provider requirements |
| terraform/variables.tf | Configurable infrastructure parameters |
| terraform/main.tf | Infrastructure resource declarations |
| terraform/outputs.tf | Values exported after provisioning |
| terraform/.terraform.lock.hcl | Provider version and checksum lock |
| terraform/terraform.tfstate | Local infrastructure state |
| terraform/platform.tfplan | Generated execution plan |

## Terraform lifecycle

1. init: Initialize the backend and install providers.
2. fmt: Normalize Terraform configuration formatting.
3. validate: Validate configuration syntax and structure.
4. plan: Compare desired infrastructure with current state.
5. apply: Execute the planned infrastructure changes.
6. destroy: Remove infrastructure managed by Terraform.

## Understanding state

Terraform state associates configuration resources with actual
Azure resource identifiers.

State can contain sensitive information and must not be committed
to Git. The current project uses local state.

A future phase will introduce protected remote state storage and
state locking suitable for collaborative infrastructure management.

## Phase 03 execution

Terraform successfully created:

- azurerm_resource_group.platform
- azurerm_kubernetes_cluster.platform
- azurerm_role_assignment.operator_admin

AKS provisioning completed in approximately five minutes.

Azure automatically provisioned supporting infrastructure in the
AKS node resource group.

These supporting resources are managed through the AKS service,
rather than being independently declared in our Terraform configuration.

## Infrastructure drift

Changes made manually through the Azure Portal can cause differences
between the actual infrastructure and the Terraform configuration.

Use the Portal primarily for inspection and troubleshooting.
Make persistent infrastructure configuration changes through Terraform.

Always review the Terraform plan before applying changes.

## Important distinction

Terraform manages infrastructure.

GitHub Actions executes CI/CD workflows.

Kubernetes manages application workloads.

GitOps introduces continuous reconciliation of desired application
configuration stored in Git.

These technologies complement one another but serve different roles.
