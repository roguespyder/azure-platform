#!/usr/bin/env bash
set -euo pipefail

ROOT="$(dirname "$(realpath "$0")")"
KUBECONFIG_PATH="$ROOT/.kube/azure-platform.kubeconfig"
NAMESPACE=cloud-ai
DEPLOYMENT=cloud-ai
SERVICE=cloud-ai
LOCAL_PORT="${AZURE_APP_LOCAL_PORT:-18089}"

[[ -r "$KUBECONFIG_PATH" ]] || { echo "Missing $KUBECONFIG_PATH" >&2; exit 1; }
kubectl --kubeconfig "$KUBECONFIG_PATH" -n "$NAMESPACE" rollout status \
  "deployment/$DEPLOYMENT" --timeout=180s
kubectl --kubeconfig "$KUBECONFIG_PATH" -n "$NAMESPACE" get \
  serviceaccount/cloud-ai -o jsonpath='{.metadata.annotations.azure\.workload\.identity/client-id}' |
  grep -Fx '020a3a13-4e2a-4995-859c-d11462581ed2' >/dev/null
kubectl --kubeconfig "$KUBECONFIG_PATH" -n "$NAMESPACE" get \
  deployment "$DEPLOYMENT" -o json | python3 -c '
import json,sys
d=json.load(sys.stdin); p=d["spec"]["template"]
assert p["spec"]["serviceAccountName"] == "cloud-ai"
assert p["metadata"]["labels"]["azure.workload.identity/use"] == "true"
assert p["spec"].get("automountServiceAccountToken") is False
'

kubectl --kubeconfig "$KUBECONFIG_PATH" -n "$NAMESPACE" port-forward \
  "service/$SERVICE" "$LOCAL_PORT:80" >/tmp/rs-azure-app-port-forward.log 2>&1 &
PF_PID=$!
cleanup() { kill "$PF_PID" 2>/dev/null || true; wait "$PF_PID" 2>/dev/null || true; }
trap cleanup EXIT

base="http://127.0.0.1:$LOCAL_PORT"
for attempt in {1..30}; do
  if curl -fsS "$base/healthz" >/dev/null; then break; fi
  sleep 1
done
curl -fsS "$base/healthz" | python3 -c 'import json,sys; assert json.load(sys.stdin)["status"] == "healthy"'
curl -fsS "$base/readyz" | python3 -c 'import json,sys; assert json.load(sys.stdin)["status"] == "ready"'
curl -fsS "$base/api/info" | python3 -c 'import json,sys; d=json.load(sys.stdin); assert d["ai_status"] == "configured" and d["ai_deployment"] == "gpt-4.1-mini"; print("AI configuration verified")'

curl -fsS --max-time 30 -H 'Content-Type: application/json' \
  -d '{"message":"Reply with exactly: Azure AI acceptance passed"}' \
  "$base/api/chat" | python3 -c '
import json,sys
d=json.load(sys.stdin); answer=d.get("response", "")
assert isinstance(answer,str) and answer.strip(), "Model response was empty"
print("Inference succeeded; nonempty model response received.")
'
