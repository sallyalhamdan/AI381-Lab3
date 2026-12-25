#!/usr/bin/env bash
# Restore the Part 1 stack on a private rootless daemon. No system Docker changes.
set -euo pipefail
cd "$(dirname "$0")/.."
die() { echo "$*" >&2; exit 1; }
url=http://127.0.0.1:8001
ready() { curl -fsS --max-time 5 "$url/v1/models" 2>/dev/null | grep -Fq 'qwen2.5:3b'; }
check_gateway() {
  curl -fsS --max-time 10 "$url/v1/models"
  echo
  curl -fsS --max-time 10 "$url/metrics" >/dev/null
  echo 'Gateway ready on port 8001.'
  if docker -H unix:///var/run/docker.sock exec minikube curl -fsS --max-time 8 http://host.minikube.internal:8001/metrics >/dev/null; then
    echo 'Minikube node can reach /metrics. Prometheus scrape status still needs verification.'
  else
    echo 'Gateway is running but the Minikube node probe failed.'
  fi
}
df -h /tmp "$PWD"
if [[ -d reports ]]; then
  find reports -maxdepth 2 -type f \( -name lab6.db -o -name evaluation.json \) -print
fi
if ready; then check_gateway; exit 0; fi
[[ $EUID != 0 && $(uname -m) == x86_64 ]] || die "Use the unprivileged Codespaces terminal on x86_64."
unset DOCKER_HOST DOCKER_CONTEXT
for bin in dockerd docker newuidmap newgidmap slirp4netns flock; do
  command -v "$bin" >/dev/null || die "Missing $bin. No system packages were changed."
done
docker compose version
umask 077
root=/tmp/lab6-docker-$UID
if [[ -e "$root" || -L "$root" ]]; then
  [[ -d "$root" && ! -L "$root" && -O "$root" && $(stat -c %a "$root") == 700 ]] || die 'Unsafe temporary directory.'
else
  mkdir -m 700 "$root"
fi
exec 9>"$root/restore.lock"
flock -n 9 || die 'Recovery is already running.'
socket="unix://$root/run/docker.sock"
labdocker() { docker -H "$socket" "$@"; }
echo "Private storage: $root"
if ! labdocker info >/dev/null 2>&1; then
  if [[ ! -d "$root/data" ]]; then
    free_kb=$(df -Pk "$root" | awk 'END {print $4}')
    (( free_kb >= 16*1024*1024 )) || die 'Less than 16 GiB free in /tmp. No cleanup performed.'
  fi
  tools="$root/docker-rootless-extras"
  if [[ ! -x "$tools/dockerd-rootless.sh" || ! -x "$tools/rootlesskit" ]]; then
    version=$(dockerd --version | sed -nE 's/^Docker version ([0-9]+\.[0-9]+\.[0-9]+).*/\1/p')
    [[ -n "$version" ]] || die 'Unable to determine Docker version.'
    curl -fSL --retry 3 "https://download.docker.com/linux/static/stable/x86_64/docker-rootless-extras-$version.tgz" -o "$root/tools.tgz"
    tar -xzf "$root/tools.tgz" -C "$root" docker-rootless-extras/dockerd-rootless.sh docker-rootless-extras/rootlesskit
  fi
  mkdir -p "$root/run"
  (
    export HOME="$root" XDG_RUNTIME_DIR="$root/run" TMPDIR="$root" PATH="$tools:$PATH"
    nohup dockerd-rootless.sh --data-root="$root/data" --exec-root="$root/exec" \
      --host="$socket" --feature containerd-snapshotter=false --storage-driver=overlay2 \
      </dev/null >"$root/daemon.log" 2>&1 9>&- &
  )
  for i in {1..45}; do
    if labdocker info >/dev/null 2>&1; then break; fi
    sleep 1
  done
fi
[[ $(labdocker info --format '{{.DockerRootDir}}') == "$root/data" ]] || {
  tail -20 "$root/daemon.log" || true
  die 'Private daemon unavailable. Stopping without using system Docker.'
}
export LLM_MODEL=qwen2.5:3b
stack() { labdocker compose -p lab6-recovery -f llm/docker-compose.yml "$@"; }
stack up -d
echo 'Waiting for the model download. Repeated runs reuse this private volume.'
timeout 1800 docker -H "$socket" compose -p lab6-recovery -f llm/docker-compose.yml wait model-pull || {
  stack logs --tail=10 model-pull ollama
  exit 1
}
for i in {1..30}; do
  if ready; then check_gateway; exit 0; fi
  sleep 2
done
stack logs --tail=10 model-pull llm-gateway
die 'Model was not reported by the gateway.'
