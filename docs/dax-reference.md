# DAX measure reference

## Verification and scope

The nine measures below were retrieved directly from the existing Power BI model using a successful read-only `INFO.VIEW.MEASURES()` query in Power BI Desktop on 23 December 2026. The project owner supplied the complete tab-delimited result. Expressions are reproduced as exported, with the measure name added before the expression and outer blank lines removed. Format strings are preserved. No measures were modified.

The reporting table is `vw_CustomerChurn`, with one row per customer. Expected unfiltered results below are independently calculated from the project data; the four dashboard KPI values also matched the supplied report screenshot. The remaining measure outputs and filter combinations were not independently executed in Power BI.

## Measure inventory

| Measure | Format string | Expected unfiltered result |
| --- | --- | --- |
| Age Group Colour | Blank (text output) | 50 to 59: rose; other groups: teal. |
| Churn Rate | `0.00%;-0.00%;0.00%` | 20.37% |
| Churned Customer Balance | `0.00` | 185,588,094.63 |
| Churned Customers | `#,0` | 2,037 |
| Country Colour | Blank (text output) | Germany: rose; France and Spain: teal. |
| Product Colour | Blank (text output) | Three and four products: rose; one and two: teal. |
| Retained Customers | `0` | 7,963 |
| Retention Rate | `0.00%;-0.00%;0.00%` | 79.63% |
| Total Customers | `#,0` | 10,000 |

## Exact measure definitions

### Age Group Colour

Highlights the age group or tied groups with the highest churn rate among selected groups. Includes the sort column when evaluating groups.

```dax
Age Group Colour =
VAR HighestRate =
    MAXX(
        ALLSELECTED(
            'vw_CustomerChurn'[AgeGroup],
            'vw_CustomerChurn'[AgeGroupSort]
        ),
        CALCULATE([Churn Rate])
    )
RETURN
    IF(
        [Churn Rate] = HighestRate,
        "#FB7185",
        "#2DD4BF"
    )
```

Format string: blank (text output).

### Churn Rate

Divides churned customers by total customers; returns zero when the denominator is zero.

```dax
Churn Rate = DIVIDE([Churned Customers], [Total Customers], 0)
```

Format string: `0.00%;-0.00%;0.00%`

### Churned Customer Balance

Sums recorded balances for customers with Exited = 1. This is not a measure of realised financial loss.

```dax
Churned Customer Balance =
CALCULATE(
    SUM('vw_CustomerChurn'[Balance]),
    'vw_CustomerChurn'[Exited] = 1
)
```

Format string: `0.00`

### Churned Customers

Sums the binary Exited flag at the reporting grain of one row per customer.

```dax
Churned Customers = SUM('vw_CustomerChurn'[Exited])
```

Format string: `#,0`

### Country Colour

Highlights the country or tied countries with the highest churn rate among selected countries.

```dax
Country Colour =
VAR HighestRate =
    MAXX(
        ALLSELECTED('vw_CustomerChurn'[Geography]),
        CALCULATE([Churn Rate])
    )
RETURN
    IF(
        [Churn Rate] = HighestRate,
        "#FB7185",
        "#2DD4BF"
    )
```

Format string: blank (text output).

### Product Colour

Highlights product groups with churn rates at or above 50%; all other groups use teal.

```dax
Product Colour =
IF(
    [Churn Rate] >= 0.5,
    "#FB7185",
    "#2DD4BF"
)
```

Format string: blank (text output).

### Retained Customers

Subtracts churned customers from total customers.

```dax
Retained Customers = [Total Customers] - [Churned Customers]
```

Format string: `0`

### Retention Rate

Divides retained customers by total customers; returns zero when the denominator is zero.

```dax
Retention Rate = DIVIDE([Retained Customers], [Total Customers], 0)
```

Format string: `0.00%;-0.00%;0.00%`

### Total Customers

Counts distinct customer IDs in the current filter context.

```dax
Total Customers = DISTINCTCOUNT('vw_CustomerChurn'[CustomerId])
```

Format string: `#,0`

## Conditional formatting behaviour

Country and age charts use a relative maximum within the selected categories. Product ownership uses a fixed 50% threshold. Rose is `#FB7185`; teal is `#2DD4BF`. Tied maxima can highlight multiple categories. The age measure includes `AgeGroupSort` so the maximum is evaluated across age groups rather than being restricted by the visual sort context.

## Reproduce the metadata export

Run the following query in Power BI Desktop DAX Query View. It reads measure metadata and does not change model measures.

```dax
EVALUATE
SELECTCOLUMNS(
    INFO.VIEW.MEASURES(),
    "Measure Name", [Name],
    "DAX Formula", [Expression],
    "Format String", [FormatString]
)
ORDER BY [Measure Name]
```

Select Copy > Entire table to retain full expressions. See [Microsoft Learn: INFO.VIEW.MEASURES](https://learn.microsoft.com/dax/info-view-measures-function-dax).
