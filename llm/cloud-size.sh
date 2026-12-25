#!/usr/bin/env bash
# Run from the project root on a Docker host that enforces CPU and memory.
set -euo pipefail
image=${1:?Pass the image tag from the llm-image summary}
docker image inspect "$image" >/dev/null 2>&1 || docker pull "$image"
start=$(date +%s)
cid=$(docker run -d --name ai381-llm --cpus 2 --memory 4g -p 127.0.0.1:8003:11434 "$image")
echo "Container $cid"
limits=$(docker exec "$cid" sh -c 'cat /sys/fs/cgroup/cpu.max /sys/fs/cgroup/memory.max')
echo "$limits"
if [[ "$limits" != $'200000 100000\n4294967296' ]]; then
  echo "Cannot verify 2 vCPU and 4 GiB. No benchmark recorded." >&2
  docker stop "$cid"
  exit 1
fi
url=http://127.0.0.1:8003/v1
models=$(curl -fsS --retry 60 --retry-delay 2 --retry-all-errors --max-time 5 "$url/models")
echo "Cold start to /v1/models (seconds): $(( $(date +%s) - start ))"
echo "$models"
grep -q 'qwen2.5:3b' <<<"$models"
python3 -m llm.benchmark --base-url "$url" --model qwen2.5:3b --cost-per-hour 0.216
