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
