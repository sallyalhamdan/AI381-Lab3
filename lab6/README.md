# Lab 6 · Wadi Telecom

Use the lab6 branch. Keep the terminal and temporary Docker storage available.
A Codespace rebuild can discard /tmp. Leave llm/.env and virtual environments untracked.

## Option B

The llm-image workflow builds qwen2.5:3b from llm/Dockerfile. Use the exact GHCR
tag shown by a successful publish. The workflow also measures the built image on
the GitHub runner, even if publication fails. Check the publish step separately.
This supplementary run does not establish that the laptop requirement is met.

For the instructor's local run, stop the Part 1 Compose services on their own
daemon to free RAM. Use a Linux Docker host with cgroup v2 and CPU and memory
enforcement. From the repository root, set IMAGE to the published tag and run
`bash llm/cloud-size.sh "$IMAGE"`. The script checks the limits inside the
container before collecting results and leaves the endpoint on localhost:8003.
It declines to benchmark an unverified allocation. The Codespaces rootless
daemon reported no cgroup driver. An empty cgroup cannot enforce its limits.
Record the table and startup time in COST.md. Stop only the ai381-llm container
after capturing the endpoint. Resume Part 1 before running the demo.

## Agent, traces and evaluation

Run `bash lab6/demo.sh` from the root with the gateway at localhost:8001.
It checks the active, sibling, project and default Python environments.
With `bash lab6/demo.sh --setup` it installs pinned dependencies in a new
private temporary environment only if none pass the import check. Activate
the printed path to reuse it in future terminals. The script prefers a temporary port-forward to the
Minikube churn service. If the service is absent, the local API uses the saved
Lab 5 model. Check the log to see which served the request. The script stops
only the API process or port-forward it starts. It leaves the cluster unchanged.

Results go to a new directory under reports. The MLflow SQLite database is
reports/lab6.db. Use the printed UI command from a second terminal with the
same Python environment. Keep the forwarded port private. In lab6-agent open
the newest successful churn trace, expand retrieval, LLM and tool spans, and
record the prompt and completion counts. A missing tool call or an error is
not a successful prediction. Compare the returned probability to the API result.

Review the draft question set against llm/docs and revise it in your own words.
There are 16 retrieval questions, two churn cases and two refusals. CI runs 18
cases because it has no route to Minikube. The local report covers all 20.
The starter threshold is 0.70 for both exact and normalized judge scores.
Check the actual scores before deciding whether that threshold is appropriate.
Substring matches can reward accidental numbers. The judge can share the
answering model's errors. Review individual failures and language scores.

For the negative gate demonstration, use a separate test PR with MIN_QUALITY
set to 0.99 after establishing a passing baseline. Capture the actual quality
failure. Infrastructure errors do not demonstrate the threshold. Do not merge
the demonstration change.

## Monitoring

The dashboard JSON retains the original four panels. For manual Grafana
import choose the Prometheus datasource. The optional sidecar ConfigMap uses
a distinct UID and assumes the Prometheus UID is prometheus. Review the
current release values and confirm host.minikube.internal:8001 is reachable
from Minikube before following the LMS Helm step. The rootless network may
require a different route. Neither the demo nor CI changes the cluster.
Generate traffic across multiple 15-second scrapes. Check that the target is
UP and both panels have samples. Export the live dashboard after verification.

## Recording

Show identity, the CPU answer and throughput table, the published image and
limited endpoint, the tool trace, evaluation and negative gate, both refusal
types, the dashboard and cost comparison. Explain one observed trade-off and
one failure. Regex patterns miss paraphrases and may reject innocent questions.
Use your own voice and screen, and disclose the Codespaces and runner setup.

To capture a local comparison run, use
`bash llm/cloud-size.sh "$IMAGE" | tee /tmp/lab6-size.log` and, after success,
`python3 lab6/compare.py /tmp/lab6-size.log "Laptop"`. Use the actual host
label if different. Review the result before committing. Do not use the
Part 1 table as the constrained benchmark.
