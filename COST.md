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
