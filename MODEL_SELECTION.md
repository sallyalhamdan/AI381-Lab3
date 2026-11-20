# Model selection

Fill this in after you have trained your candidates in MLflow. Short sentences are fine. Use numbers from your runs.

## The question
What does this model decide, and who is hurt by a wrong answer? (One or two sentences.)
This model predicts whether a customer is likely to churn. A wrong prediction can cause the company to lose customers who were likely to leave or spend money retaining customers who would have stayed.
## Candidates
| Candidate | Why I tried it | AUC | F1 | F1 per slice (lowest) | p95 latency (ms) | Size (KB) | MLflow run ID |
 Logistic Regression | Baseline linear model with fast inference and simple interpretation 
 | 0.798 | 0.495 | 0.250 | 12.3 | 3.5 | logreg | | Random Forest | Ensemble model to test whether more trees improve prediction quality 
 | 0.759 | 0.454 | 0.222 | 72.64 | 3160.1 | random_forest | 
 | Gradient Boosting | 
 Boosting model to compare sequential learning against the baseline 
 | 0.748 | 0.417 | 0.222 | 14.77 | 141.7 | gradient_boosting |

## The champion
Which one did I pick, and what decided it? (Name the numbers that mattered and the ones I accepted losing.)
 selected Logistic Regression as the champion. It achieved the highest AUC (0.798), the highest F1 score (0.495), the lowest p95 latency (12.3 ms), and the smallest model size (3.5 KB). Random Forest had much higher latency (72.64 ms) and a much larger size (3160.1 KB). Gradient Boosting had lower F1 and AUC than Logistic Regression.

## My promotion rules
- Latency budget (p95): ___ ms, because ___
- Minimum gain to replace the champion (F1 points): ___, because ___

## What I would check next
One thing that could make this choice wrong in production (for example a slice with few customers, or data that changes).
