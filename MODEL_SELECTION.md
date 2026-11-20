# Model selection

Fill this in after you have trained your candidates in MLflow. Short sentences are fine. Use numbers from your runs.

## The question
What does this model decide, and who is hurt by a wrong answer? (One or two sentences.)
This model predicts whether a customer is likely to churn. A wrong prediction can cause the company to lose customers who were likely to leave or spend money retaining customers who would have stayed.
## Candidates
| Candidate | Why I tried it | AUC | F1 | F1 per slice (lowest) | p95 latency (ms) | Size (KB) | MLflow run ID |
|---|---|---|---|---|---|---|---|
| Logistic Regression | Fast and interpretable baseline | 0.798 | 0.495 | 0.250 | 12.3 | 3.5 | ea694188af4b44c598367350e893bf6e |
| Random Forest | Test whether an ensemble improves predictions | 0.759 | 0.454 | 0.222 | 72.64 | 3160.1 | 5da9bfb2be084a2796fcf934223426ec |
| Gradient Boosting | Compare sequential boosting with the baseline | 0.748 | 0.417 | 0.222 | 14.77 | 141.7 | Pending |

## The champion
Which one did I pick, and what decided it? (Name the numbers that mattered and the ones I accepted losing.)
 selected Logistic Regression as the champion. It achieved the highest AUC (0.798), the highest F1 score (0.495), the lowest p95 latency (12.3 ms), and the smallest model size (3.5 KB). Random Forest had much higher latency (72.64 ms) and a much larger size (3160.1 KB). Gradient Boosting had lower F1 and AUC than Logistic Regression.

## My promotion rules
- Latency budget (p95): 25 ms, because the model must respond quickly enough for real-time predictions.
- Minimum gain to replace the champion (F1 points): 0.005, because a new model should show a measurable improvement before replacing the current champion.


## What I would check next
I would monitor changes in customer data over time because data drift could reduce the model's prediction accuracy and F1 score in production.