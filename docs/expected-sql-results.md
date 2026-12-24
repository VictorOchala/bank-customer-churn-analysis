# Expected SQL results

Independent calculation from the uploaded files; the T-SQL itself must be executed in SSMS.

Total customers: 10,000; churned: 2,037; retained: 7,963; churn rate: 20.37%.

## Country

| Group | Customers | Churned | Churn rate |
|---|---:|---:|---:|
| France | 5,014 | 810 | 16.15% |
| Germany | 2,509 | 814 | 32.44% |
| Spain | 2,477 | 413 | 16.67% |

## Age

| Group | Customers | Churned | Churn rate |
|---|---:|---:|---:|
| 18-29 | 1,641 | 124 | 7.56% |
| 30-39 | 4,346 | 473 | 10.88% |
| 40-49 | 2,618 | 806 | 30.79% |
| 50-59 | 869 | 487 | 56.04% |
| 60+ | 526 | 147 | 27.95% |

## Activity

| Group | Customers | Churned | Churn rate |
|---|---:|---:|---:|
| Active | 5,151 | 735 | 14.27% |
| Inactive | 4,849 | 1,302 | 26.85% |

## Products

| Group | Customers | Churned | Churn rate |
|---|---:|---:|---:|
| 1 | 5,084 | 1,409 | 27.71% |
| 2 | 4,590 | 348 | 7.58% |
| 3 | 266 | 220 | 82.71% |
| 4 | 60 | 60 | 100.00% |

## Country / activity

| Group | Customers | Churned | Churn rate |
|---|---:|---:|---:|
| France / Active | 2,591 | 298 | 11.50% |
| France / Inactive | 2,423 | 512 | 21.13% |
| Germany / Active | 1,248 | 296 | 23.72% |
| Germany / Inactive | 1,261 | 518 | 41.08% |
| Spain / Active | 1,312 | 141 | 10.75% |
| Spain / Inactive | 1,165 | 272 | 23.35% |

Churned customer balance: €185,588,094.63. Total customer balance: €764,858,892.88. These are recorded balances, not measured revenue losses. Currency inferred from the euro symbols in the messy workbook.
