#!/usr/bin/env bash
source "$(dirname "$(realpath "$0")")/scripts/common.sh"

load_platform

az aks stop \
    --resource-group "$RESOURCE_GROUP" \
    --name "$CLUSTER_NAME"

printf '\n===== VERIFY CLUSTER POWER STATE =====\n'

POWER_STATE="$(az aks show \
    --resource-group "$RESOURCE_GROUP" \
    --name "$CLUSTER_NAME" \
    --query powerState.code -o tsv)"

printf 'Power state: %s\n' "$POWER_STATE"

if [[ "$POWER_STATE" != "Stopped" ]]; then
    printf 'WARNING: Cluster stop not confirmed.\n'
    exit 1
fi

printf '\n===== VERIFY NODE SCALE SETS =====\n'

az vmss list \
    --resource-group "$NODE_RESOURCE_GROUP" \
    --query '[].{Name:name,Capacity:sku.capacity}' \
    --output table

printf '\nAKS stopped. Compute charges should cease.\n'
printf 'Storage and networking charges may remain.\n'
