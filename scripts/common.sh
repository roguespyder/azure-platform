#!/usr/bin/env bash

set -euo pipefail
umask 077

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

cd "$ROOT"

ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
export ARM_SUBSCRIPTION_ID
export KUBECONFIG="$ROOT/.kube/azure-platform.kubeconfig"

load_platform() {
    RESOURCE_GROUP="$(terraform -chdir=terraform output -raw resource_group_name)"
    CLUSTER_NAME="$(terraform -chdir=terraform output -raw cluster_name)"
    # shellcheck disable=SC2034 # Used by wrappers that source this shared function.
    NODE_RESOURCE_GROUP="$(terraform -chdir=terraform output -raw node_resource_group)"
}

connect_platform() {
    load_platform

    mkdir -p "$ROOT/.kube"

    az aks get-credentials \
        --resource-group "$RESOURCE_GROUP" \
        --name "$CLUSTER_NAME" \
        --file "$KUBECONFIG" \
        --overwrite-existing

    chmod 0600 "$KUBECONFIG"

    kubelogin convert-kubeconfig -l azurecli
}
