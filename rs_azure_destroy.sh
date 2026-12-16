#!/usr/bin/env bash
source "$(dirname "$(realpath "$0")")/scripts/common.sh"

load_platform

terraform -chdir=terraform plan \
    -destroy \
    -out=destroy.tfplan

if [[ "${1:-}" != "--destroy" ]]; then
    printf '\nDestroy plan only. No resources removed.\n'
    exit 0
fi

terraform -chdir=terraform apply destroy.tfplan

for group in "$RESOURCE_GROUP" "$NODE_RESOURCE_GROUP"; do
    exists="$(az group exists --name "$group")"
    printf '%s exists: %s\n' "$group" "$exists"

    if [[ "$exists" != "false" ]]; then
        printf 'WARNING: Resource group remains.\n'
        exit 1
    fi
done

rm -f "$KUBECONFIG"

printf 'PASS: Platform resource groups removed.\n'
