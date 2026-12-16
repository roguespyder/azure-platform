#!/usr/bin/env bash
source "$(dirname "$(realpath "$0")")/scripts/common.sh"

terraform -chdir=terraform init
terraform -chdir=terraform validate
terraform -chdir=terraform plan -out=platform.tfplan

if [[ "${1:-}" != "--apply" ]]; then
    printf '\nPlan complete. No infrastructure created.\n'
    exit 0
fi

terraform -chdir=terraform apply platform.tfplan

connect_platform

printf '\n===== VERIFY CLUSTER ACCESS =====\n'

for attempt in {1..12}; do
    if kubectl --request-timeout=15s get nodes -o wide; then
        kubectl get pods -A
        exit 0
    fi

    printf 'Waiting for AKS access and RBAC propagation...\n'
    sleep 15
done

printf 'Infrastructure created, but Kubernetes access needs verification.\n'
exit 1
