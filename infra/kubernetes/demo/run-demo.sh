#!/usr/bin/env bash
set -euo pipefail

mode="${1:-staging}"
if [[ "$mode" != staging && "$mode" != production ]]; then
  echo 'Usage: bash run-demo.sh staging|production' >&2
  exit 2
fi
namespace="bloodlink-${mode}-demo"
manifest="$(cd "$(dirname "$0")" && pwd)/api-gateway.yaml"
deployment=bloodlink-api-gateway

kubectl create namespace "$namespace" --dry-run=client -o yaml | kubectl apply -f -
kubectl -n "$namespace" apply -f "$manifest"
kubectl -n "$namespace" rollout status "deployment/$deployment" --timeout=180s

smoke_test() {
  kubectl -n "$namespace" exec "deployment/$deployment" -- node -e '
    fetch("http://bloodlink-api-gateway:3000/health")
      .then(async r => { if (!r.ok) throw Error(`HTTP ${r.status}`); console.log(await r.text()); })
      .catch(e => { console.error(e.message); process.exit(1); });'
}
smoke_test
kubectl -n "$namespace" get deployments,pods,services

if [[ "$mode" == production ]]; then
  echo 'Validation de la version de production de démonstration.'
  kubectl -n "$namespace" set env "deployment/$deployment" BLOODLINK_RELEASE=demo-v2
  kubectl -n "$namespace" rollout status "deployment/$deployment" --timeout=180s
  smoke_test
  echo 'Retour arrière vers demo-v1.'
  start=$(date +%s%3N)
  kubectl -n "$namespace" rollout undo "deployment/$deployment"
  kubectl -n "$namespace" rollout status "deployment/$deployment" --timeout=180s
  smoke_test
  release=$(kubectl -n "$namespace" get deployment "$deployment" -o jsonpath='{.spec.template.spec.containers[0].env[?(@.name=="BLOODLINK_RELEASE")].value}')
  [[ "$release" == demo-v1 ]] || { echo "Version inattendue : $release" >&2; exit 1; }
  end=$(date +%s%3N)
  echo "Rollback vérifié : $release, durée $((end-start)) ms (rollout et contrôle HTTP inclus)."
fi
