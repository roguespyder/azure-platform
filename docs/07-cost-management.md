# Azure Cost Management

## Development budget

Target monthly spending: approximately USD 30.

The AKS Free tier does not charge a separate cluster management fee,
but underlying compute, disks, networking and optional services
can incur charges.

## Compute pricing baseline

Standard_D4as_v7 Linux retail pricing observed during selection:

- USD 0.182 per running hour.
- USD 0.728 for four running hours.
- Approximately USD 132.86 for 730 running hours.

These are compute-only estimates, not actual invoices.

The initial total running infrastructure estimate is approximately
USD 0.23 to USD 0.30 per hour, pending actual billing data.

## Operating policy

Stop AKS when not actively developing or demonstrating the platform.

Stopping AKS eliminates running node compute charges, but retained
disks, networking resources and other services may continue to
incur charges.

Destroy infrastructure when it is no longer needed.

## Operational commands

Stop the cluster:

    az aks stop \
      --resource-group rg-roguespyder-platform \
      --name aks-roguespyder-platform

Start the cluster:

    az aks start \
      --resource-group rg-roguespyder-platform \
      --name aks-roguespyder-platform

Inspect cluster power state:

    az aks show \
      --resource-group rg-roguespyder-platform \
      --name aks-roguespyder-platform \
      --query powerState.code \
      --output tsv

## Billing controls

Review subscription-level Cost Management and Budgets.

A budget alert is not a hard spending limit.

Azure OpenAI `GlobalStandard` deployment capacity is not a spending cap.
Review model usage and actual billing in Azure Cost Management. Live
inference is kept out of routine CI and is performed only by the explicit
acceptance script. See [Azure AI integration](11-azure-ai-integration.md).

Budget configuration and actual recurring costs must be verified
in the Azure Portal.

Azure billing data may be delayed.
