# Azure Monthly Cost Comparison

Region: West US
Pricing: Pay as you go
Currency: USD

| Component | Estimated monthly cost |
|---|---:|
| AKS - 2 D2 v3 Linux nodes and OS disks | $173.89 |
| Standard Load Balancer - 1 rule, 10 GB | $18.30 |
| Azure Monitor - approximately 1 GB logs | $0.00* |
| Total AKS | $192.19 |
| Azure Container Apps (Consumption) | $0.00* |

Container Apps assumptions:
- 0.5 vCPU and 1 GiB memory.
- 100,000 requests per month.
- Minimum replicas: 0 (scale to zero).
- Execution time: 100 ms per request.

AKS is suitable for continuous workloads requiring Kubernetes control.
Azure Container Apps is better for small or intermittent workloads.
Scale to zero reduces idle compute costs but may introduce cold starts.

Source: https://azure.microsoft.com/en-us/pricing/calculator/

* Estimated under available free allowances.
Monitoring and Container Apps final calculator totals
were not independently confirmed.
Actual costs depend on usage, logging and network traffic.

## Lab 6 - LLM Serving and Cost Analysis

### Part 1 - CPU Benchmark

- Model: qwen2.5:3b
- Environment: GitHub Codespaces
- Hardware: CPU, 8 GB RAM
- Serving: Ollama with Docker Compose
- Gateway: http://localhost:8001/v1

| Concurrency | Median TTFT (s) | Worst TTFT (s) | Tokens/s | Cost per 1M tokens |
|---|---:|---:|---:|---:|
| 1 | 0.21 | 0.40 | 4.9 | N/A |
| 4 | 33.29 | 42.64 | 5.3 | N/A |

### Performance Analysis

Increasing concurrency from 1 to 4 improved aggregate throughput
by approximately 8.16%, from 4.9 to 5.3 tokens per second.
However, median time to first token increased from 0.21 to
33.29 seconds.

The results suggest CPU resource contention and request queuing.
Concurrency 1 provided better responsiveness, while concurrency 4
slightly improved overall throughput at the expense of latency.

### Part 2 — Option B pricing

The comparison target is qwen2.5:3b with 2 vCPUs and 4 GiB. The lab supplies
an Azure Container Apps active rate of USD 0.216/hour for this size
([pricing reference](https://azure.microsoft.com/en-us/pricing/details/container-apps/)).
This is a reference price, not an Azure invoice or a Codespaces charge.
Estimated USD per million generated tokens = 60 / aggregate tokens per second.
Use the unrounded rate for each concurrency level. The Part 1 run used a
different memory budget, so it cannot supply the limited run's price.

Cold start is measured from container launch to the first successful model
listing after pulling the image. Generating the first response may take longer.
Scaling to zero avoids idle replica compute but the next request waits for startup.
A hosted API can cost less for intermittent traffic when per-token charges are
below the cost of maintaining a ready replica between requests.

### Part 2 measurement — GitHub Actions runner (supplementary)

qwen2.5:3b on 2 vCPU and 4 GiB reached /v1/models after 4 seconds.

| Parallel requests | Part 1 tokens/s | Limited tokens/s | Median TTFT (s) | Worst TTFT (s) | USD/1M |
|---:|---:|---:|---:|---:|---:|
| 1 | 4.9 | 12.7 | 0.08 | 0.10 | 4.74 |
| 4 | 5.3 | 15.1 | 13.37 | 13.67 | 3.98 |

[Runner log](https://github.com/sallyalhamdan/AI381-Lab3/actions/runs/51790603862)
for image `ghcr.io/sallyalhamdan/ai381-lab3-llm:287526e`. At four concurrent
requests the estimated unit cost fell while median time to first token rose
from 0.08 to 13.37 seconds. The two environments differ in hardware and
serving path, so resource limits alone cannot explain their speed difference.
