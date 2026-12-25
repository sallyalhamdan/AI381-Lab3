#!/usr/bin/env bash
# Resume the existing Codespaces installation after a stop.
set -Eeuo pipefail
cd "$(dirname "$0")/.."
unset DOCKER_HOST DOCKER_CONTEXT
k() { kubectl --context minikube -n monitoring --request-timeout=10s "$@"; }
trap 'echo "Stopped at line $LINENO"; k get pods || true' ERR
retry() {
  local n=$1
  shift
  for ((i=1;i<=n;i++)); do
    if "$@"; then return 0; fi
    echo "Waiting for $1 ($i/$n)"
    sleep 5
  done
  return 1
}
echo '1/4 Checking existing Minikube'
docker inspect --type container minikube >/dev/null
if ! timeout 15 minikube status -p minikube; then
  timeout 420 minikube start -p minikube
fi
k get svc monitoring-grafana
pod=prometheus-monitoring-kube-prometheus-prometheus-0
k get pod "$pod"
k apply -f monitoring/dashboard-configmap.yaml
echo '2/4 Restoring Ollama on private storage'
LLM_PARALLEL=1 bash lab6/restore.sh
echo '3/4 Checking Prometheus and generating short requests'
query() {
  local expr
  expr=$(python3 -c 'import urllib.parse,sys;print(urllib.parse.quote(sys.argv[1],safe=""))' "$1") || return 1
  k get --raw "/api/v1/namespaces/monitoring/pods/http:$pod:9090/proxy/api/v1/query?query=$expr" |
    python3 -c 'import json,sys,math
rows=json.load(sys.stdin)["data"]["result"]
v=[float(row["value"][1]) for row in rows]
print(sys.argv[1],v)
sys.exit(not any(math.isfinite(x) and x>0 for x in v))' "$1"
}
retry 30 query 'up{job="llm-gateway"}'
request() {
  curl -fsS --max-time 150 http://127.0.0.1:8001/v1/chat/completions \
    -H 'Content-Type: application/json' \
    -d '{"model":"qwen2.5:3b","messages":[{"role":"user","content":"Say hello in English."}],"max_tokens":8,"stream":false}' |
    python3 -c 'import json,sys; print(json.load(sys.stdin)["choices"][0]["message"]["content"])'
}
samples() {
  query 'sum(rate(llm_generation_tokens_total[1m]))' &&
  query 'histogram_quantile(0.95,sum by (le)(rate(llm_request_latency_seconds_bucket[5m])))'
}
for round in 1 2 3 4; do
  echo "Request $round/4"
  request
  sleep 16
done
retry 4 samples
echo '4/4 Connecting to Grafana'
kubectl --context minikube -n monitoring rollout status deployment/monitoring-grafana --timeout=120s
log=$(mktemp /tmp/lab6-forward.XXXXXXXX)
kubectl --context minikube -n monitoring port-forward svc/monitoring-grafana 3001:80 >"$log" 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
healthy() {
  kill -0 "$pid" && grep -q 'Forwarding from 127.0.0.1' "$log" &&
    curl -fsS --max-time 4 http://127.0.0.1:3001/api/health | grep -Eq '"database":[[:space:]]*"ok"'
}
retry 5 healthy || { cat "$log"; exit 1; }
base=http://127.0.0.1:3001
if [[ -n ${CODESPACE_NAME:-} ]]; then
  base="https://$CODESPACE_NAME-3001.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-app.github.dev}"
fi
echo "READY - leave this terminal open. Ctrl+C ends forwarding."
echo "$base/d/ai381-lab6/churn-api-and-lab-6-llm?from=now-15m&to=now&refresh=10s"
wait "$pid" || { cat "$log"; exit 1; }
