# Forecasting US employment growth

The national experiment asks whether job searches add information beyond a simple historical average, macroeconomic indicators and a single search for *jobs*. We evaluated eight models on the same dates at each horizon. The Google Trends forest had the lowest mean squared forecast error at all five horizons.

These are estimates from this repository. The [replication note](replication.md) connects them to Table 1 of the article and the retained historical estimates.

## What does the wider set of searches add?

Both random forests grow 800 trees. One selects ten predictors from 172 search terms at each forecast date. The other always uses *jobs*. The ratio below divides the first forest’s root mean squared forecast error (RMSFE) by the second’s. **A ratio below one favors the wider search panel.**

| Horizon | Forecasts | RMSFE ratio | Reduction in RMSFE | Dates with smaller absolute error |
| --- | ---: | ---: | ---: | ---: |
| 1 month | 133 | 0.862 | 13.8% | 72 |
| 3 months | 129 | 0.770 | 23.0% | 69 |
| 6 months | 123 | 0.760 | 24.0% | 69 |
| 9 months | 117 | 0.653 | 34.7% | 78 |
| 12 months | 111 | 0.618 | 38.2% | 70 |

At twelve months, the wider panel gave a closer forecast on **70 of 111 dates**. The count gives each date equal weight. RMSFE gives large misses more weight. The counts are an additional description of this run. They are calculated directly from the dated forecasts, and the reductions use unrounded ratios.

## How do the methods compare?

The table reports out-of-sample R² in percent relative to the rolling mean. Higher is better. A value of 25 means 25% less squared error than the mean. A negative value means the mean did better. At each horizon the eight models share the same forecast dates.

| Model | 1 month | 3 months | 6 months | 9 months | 12 months |
| --- | ---: | ---: | ---: | ---: | ---: |
| **Google Trends forest** | **28.59** | **47.10** | **49.78** | **58.35** | **63.00** |
| Google Trends bagging | 14.30 | 38.22 | 42.95 | 49.33 | 46.94 |
| Google Trends CSR | 24.79 | 46.08 | 47.42 | 55.65 | 52.85 |
| Macro forest | 19.71 | 35.58 | 28.34 | 18.16 | −10.46 |
| Macro bagging | 18.64 | 38.92 | 38.20 | −20.33 | −65.76 |
| Macro CSR | 22.63 | 34.13 | 28.37 | −15.89 | −79.04 |
| Forest for *jobs* | 3.84 | 10.72 | 12.96 | 2.38 | 3.09 |
| Autoregression | 17.44 | 27.88 | 21.97 | 22.64 | −3.76 |

CSR means complete subset regression. The macro panel includes survey indicators. The autoregression uses the most recent 48 monthly growth observations, with lag order selected by BIC.

![Out-of-sample R-squared by forecast horizon for Google Trends and macroeconomic predictors, with one panel each for random forest, bagging and complete subset regression.](accuracy.png)

At three months, both sets of predictors give similar results for bagging. At twelve months, all three Google Trends models improve on the rolling mean and all three macro models trail it. The evaluation period starts later for longer horizons, and the growth averages overlap. [See the forecast calendar and score definitions](methods.md).

## Inspect the forecasts behind a score

After [running the national study](usage.md#run-the-national-study), use the dated predictions to check the twelve-month comparison. The join matches the two forests by forecast month and by the last month of the outcome.

```matlab
f = study.Forecasts;
g = f(f.Model == "RF-Google" & f.Horizon == 12, ["Origin","TargetDate","Error"]);
j = f(f.Model == "RF-jobs" & f.Horizon == 12, ["Origin","TargetDate","Error"]);
g = renamevars(g, "Error", "PanelError");
j = renamevars(j, "Error", "JobsError");
pairs = innerjoin(g, j, Keys=["Origin","TargetDate"]);
assert(height(pairs) == height(g) && height(pairs) == height(j))
closer = sum(abs(pairs.PanelError) < abs(pairs.JobsError));
ratio = norm(pairs.PanelError) / norm(pairs.JobsError);
fprintf("Closer on %d of %d dates. RMSFE reduction %.1f%%.\n", ...
    closer, height(pairs), 100 * (1 - ratio))
```

## Run details

We used [the national example](../examples/table_one.m) with the [public inputs](data.md), MATLAB R2025a Update 1, `Mode="paper"` and seed 7. Each model produces 613 forecasts, for 4,904 in total. The first one-month forecast origin is January 2008. The final outcomes for all horizons end in February 2019. These are historical forecasts evaluated with the released data vintage.

The [industry example](../examples/table_five.m) covers 12 sectors and five horizons. We checked one forecast with three trees in each of the 60 combinations. The results on this page cover the national exercise only.

[Study overview](../README.md) · [Run your own experiment](usage.md) · [Methods](methods.md) · [Replication note](replication.md)
