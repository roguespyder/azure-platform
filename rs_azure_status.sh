#!/usr/bin/env bash
source "$(dirname "$(realpath "$0")")/scripts/common.sh"

load_platform

az aks show \
    --resource-group "$RESOURCE_GROUP" \
    --name "$CLUSTER_NAME" \
    --query '{
        Name:name,
        Power:powerState.code,
        State:provisioningState,
        Version:kubernetesVersion,
        Tier:sku.tier
    }' \
    --output table

POWER_STATE="$(az aks show \
    --resource-group "$RESOURCE_GROUP" \
    --name "$CLUSTER_NAME" \
    --query powerState.code -o tsv)"

if [[ "$POWER_STATE" == "Running" ]]; then
    kubectl get nodes -o wide
    kubectl get deployments,pods,services -A
fi
