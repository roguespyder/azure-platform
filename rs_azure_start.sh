#!/usr/bin/env bash
source "$(dirname "$(realpath "$0")")/scripts/common.sh"

load_platform

az aks start \
    --resource-group "$RESOURCE_GROUP" \
    --name "$CLUSTER_NAME"

connect_platform

kubectl get nodes -o wide
kubectl get pods -A
