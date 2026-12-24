# Business insights and recommendations

## Executive finding

2,037 of 10,000 customers churned (20.37%); 7,963 were retained (79.63%). The strongest immediate investigation opportunity combines a substantial observed churn rate and customer volume: inactive German customers, with 518 churned of 1,261 (41.08%). This is 25.43% of all observed churn cases. The analysis describes a snapshot, not an annual churn rate or a prediction of individual behaviour.

## Evidence and action plan

| Priority | Evidence | Recommended intervention | Evaluation approach |
| --- | --- | --- | --- |
| 1 | Germany inactive: 518/1,261, 41.08%; Germany active: 296/1,248, 23.72% | Investigate customer journeys and test a voluntary reactivation campaign for inactive German customers | Randomised holdout; incremental retention, response, opt-out and cost per retained customer |
| 2 | Inactive: 1,302/4,849, 26.85%; active: 735/5,151, 14.27%; gap 12.58 percentage points | Test engagement prompts and service support for inactive customers across markets | Activity recovery and retention over a newly defined observation window; guardrail complaints |
| 3 | Germany: 814/2,509, 32.44%; France 16.15%; Spain 16.67% | Investigate country-level service quality, product mix, pricing and customer feedback | Compare like-for-like segments; collect reasons for leaving; pilot local changes |
| 4 | Age 50–59: 487/869, 56.04%; age 40–49: 806/2,618, 30.79% | Investigate accessibility and product suitability using customer research | Test inclusive improvements; monitor outcomes across demographic groups without discriminatory treatment |
| 5 | One product: 1,409/5,084, 27.71%; two: 348/4,590, 7.58%; three: 220/266, 82.71%; four: 60/60, 100% | Audit product definitions and cohort quality; investigate service complexity, not blanket cross-selling | Validate small cohorts against new records; measure product suitability and customer satisfaction |

The 40–49 age group has more observed churn cases than 50–59 despite its lower rate. Prioritise both absolute volume and observed rates, not percentages alone. France accounts for 810 churn cases, nearly the same as Germany (814), despite a substantially lower rate.

## Balance context

Total recorded balances: €764,858,892.88. Recorded balance of churned customers: €185,588,094.63 (about 24.26% of total recorded balances). These are snapshot balances, not confirmed lost deposits, revenue or profit. Currency is inferred from the euro notation in the workbook.

## Measurement and limitations

Before implementing recommendations in a real bank, establish an observation window, define churn consistently, collect contact permissions and churn reasons, and validate data quality. Use controlled pilots and suitable governance; do not treat demographic attributes as evidence of cause or individual eligibility. No timestamp, churn reason, product type detail, profitability or intervention outcomes are supplied. No trend, predictive probability, causal effect or financial return is claimed. Recommendations are proposed, not implemented or tested.

See [segment results](../results/segment-results.csv) and [SQL queries](../sql/03_Business_Analysis.sql) for evidence.
