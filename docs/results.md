# Checking the employment forecasts

Table 1 in the [article](https://doi.org/10.1080/07350015.2020.1791133) reports out-of-sample R² in percent against a rolling mean and a comparison of the Google Trends forest with the single-query forest. Each forecast uses 48 completed responses. We distinguish the numbers in print, scores from the authors’ retained errors and new fits to the public inputs.

## National forecasts with the paper settings

The Google Trends forest ranked first at all five horizons in both the paper and this rerun. Twelve months ahead, it cut squared error by **63.00%** relative to the rolling mean. Relative to a forest using only *jobs*, its root mean squared forecast error fell by **38.2%**.

![Out-of-sample R-squared by horizon for Google Trends and macroeconomic predictors, with one panel per estimator.](accuracy.png)

We ran [the national example](../examples/table_one.m) in MATLAB R2025a Update 1 with seed 7. Each method covers 613 forecasts, with 133, 129, 123, 117 and 111 outcomes at the five horizons. The 4,904 dated predictions use the [four public inputs](data.md). An independent calculation from the dated forecasts and the monthly employment series checks all 45 scores, including the rolling-mean denominator.

### Panel A · Out-of-sample R² (%)

Positive values mean a reduction in squared error relative to the rolling mean. Higher is better. CSR denotes complete subset regression. The macro panel includes survey indicators.

| Model and source | 1 month | 3 months | 6 months | 9 months | 12 months |
| --- | ---: | ---: | ---: | ---: | ---: |
| Google forest · article | 28.72 | 48.01 | 49.20 | 57.82 | 62.36 |
| **Google forest · rerun** | 28.59 | 47.10 | 49.78 | 58.35 | 63.00 |
| Google bagging · article | 17.07 | 38.92 | 41.70 | 46.22 | 40.67 |
| **Google bagging · rerun** | 14.30 | 38.22 | 42.95 | 49.33 | 46.94 |
| Google CSR · article | 26.64 | 46.55 | 46.15 | 51.39 | 50.09 |
| **Google CSR · rerun** | 24.79 | 46.08 | 47.42 | 55.65 | 52.85 |
| Macro forest · article | 20.01 | 38.92 | 28.66 | 17.92 | −10.99 |
| **Macro forest · rerun** | 19.71 | 35.58 | 28.34 | 18.16 | −10.46 |
| Macro bagging · article | 18.23 | 39.21 | 39.13 | −18.21 | −63.97 |
| **Macro bagging · rerun** | 18.64 | 38.92 | 38.20 | −20.33 | −65.76 |
| Macro CSR · article | 23.07 | 33.02 | 28.20 | −9.99 | −67.23 |
| **Macro CSR · rerun** | 22.63 | 34.13 | 28.37 | −15.89 | −79.04 |
| Forest for *jobs* · article | 3.84 | 10.72 | 12.96 | 2.38 | 3.09 |
| **Forest for *jobs* · rerun** | 3.84 | 10.72 | 12.96 | 2.38 | 3.09 |
| Autoregression · article | 17.16 | 9.40 | −12.44 | −67.41 | −108.13 |
| **Autoregression · rerun** | 17.44 | 27.88 | 21.97 | 22.64 | −3.76 |

### Panel B · Forest RMSFE ratio

Each number is the root mean squared forecast error (RMSFE) of the Google Trends forest divided by the RMSFE of the forest using only *jobs*. Values below one favor the full search panel.

| RF-Google / RF-jobs | 1 month | 3 months | 6 months | 9 months | 12 months |
| --- | ---: | ---: | ---: | ---: | ---: |
| Article | 0.858 | 0.791 | 0.781 | 0.660 | 0.615 |
| **Rerun** | 0.862 | 0.770 | 0.760 | 0.653 | 0.618 |
| Implied by printed Panel A | 0.861 | 0.763 | 0.764 | 0.657 | 0.623 |

When both forests use the same dates and rolling mean, the Panel B ratio equals $\sqrt{(100-G)/(100-J)}$, where $G$ and $J$ are their Panel A percentages. For example, the three-month values 48.01 and 10.72 imply 0.763. Even allowing ±0.005 percentage points for each printed score, the ratio lies between 0.76304 and 0.76317. Panel B prints 0.791. The rounding intervals are disjoint at all five horizons. The implied values agree with the saved errors below to three decimals. The new forecasts pass this identity using unrounded scores.

### Differences from the article

The fresh fits match **5 of 40** article values in Panel A to two decimals and **0 of 5** in Panel B to three decimals. A difference in Panel A is measured in percentage points. A difference in Panel B is in ratio units.

All five matches at published precision are for the single query *jobs*. For the Google Trends forest, the largest absolute gap is 0.913 percentage points at three months. The largest discrepancy overall is the twelve-month autoregression. The article reports −108.13%, the archived errors imply −5.03%, and the new BIC fit gives −3.76%. The new BIC and archived AIC results both beat the rolling mean through nine months. The article reports gains only at one and three months.

The new implementation uses ten predictors in each panel, three slopes per subset, 800 trees in each forest and BIC for the autoregression. It selects the bootstrap block length using completed outcomes only. The [implementation notes](changes.md) document these decisions. Historical software versions and random draws can also matter. The surviving files do not establish the cause of every gap.

In a separate check, we held the seed and every other setting fixed and reran Table 1 with the original elastic-net grid. Refining the search to reach ten predictors changed the Google forest’s R² by at most 0.81 percentage points. The largest change among all eight models was 3.15 percentage points for the twelve-month macro CSR. Changing the number of selected variables can alter how many random draws a forest consumes, which can affect later fits in the same stream.

### Repeat this comparison

```matlab
employment.fetchData()
study = run_study();
comparison = employment.compareTable1(study);
disp(comparison(:, ["Panel","Model","Horizon","Paper","Rerun","Gap"]))
employment.plotResults(study);
```

The [usage guide](usage.md) also explains how to save the results and read them back without fitting the models again.

## What the original files establish

We checked the eight national score sheets retained with the research project. We then read each model’s dated forecast errors, matched the dates to the published employment series and reconstructed the rolling-mean denominator for each horizon. The two calculations agree on all 40 Panel A scores. **35 of 40** match the printed percentages to two decimals.

| Panel A model and horizon | Article (%) | Saved errors (%) |
| --- | ---: | ---: |
| Macro forest, 3 months | 38.92 | 36.14 |
| Autoregression, 3 months | 9.40 | 32.99 |
| Autoregression, 6 months | −12.44 | 28.00 |
| Autoregression, 9 months | −67.41 | 27.29 |
| Autoregression, 12 months | −108.13 | −5.03 |

For Panel B we formed the ratio directly from the Google forest and single-query forest errors for the same dates. None of the five ratios round to the printed values.

| Panel B RMSFE ratio | 1 month | 3 months | 6 months | 9 months | 12 months |
| --- | ---: | ---: | ---: | ---: | ---: |
| Article | 0.858 | 0.791 | 0.781 | 0.660 | 0.615 |
| Saved errors | 0.861 | 0.763 | 0.764 | 0.657 | 0.623 |

These are checks of retained estimates. The discrepancies predate this rewrite. The files do not establish which run, specification or transcription produced the different entries. The original score and error workbooks are outside the public download. The [four public inputs](data.md) suffice for a new estimation.

## What changes under the original settings?

The public elastic-net grid selected exactly ten predictors in 757 of 1,226 national panel selections. In 221 Google and 248 macro windows it kept fewer. The refined paper search reached ten in every case. The model still learns which columns enter from that window’s training observations.

With the historical screen and archive settings, the two bagging and two subset regressions reproduce all **20 of 20** printed percentages across the five horizons in MATLAB R2025a Update 1. This is a historical check only. The original bootstrap rule uses held-out outcomes to determine block length. Its forecasts cannot serve as a real-time simulation.

```matlab
historical = run_study(Mode="archive", ...
    Models=["Bagging-Google","Bagging-Macro","CSR-Google","CSR-Macro"]);
check = employment.compareTable1(historical);
disp(check(:, ["Model","Horizon","Paper","Rerun","Match"]))
```

The eight-tree public `jobs` driver differs from the 800-tree research driver. With eight trees the rerun differs from all five printed single-query scores. The research driver’s AIC autoregression reproduces the saved AR scores, including the four differences above. More than one methodological choice can change an estimate. See the [complete list](changes.md).

## Industry forecasts

The [Table 5 script](../examples/table_five.m) covers the 12 industry targets and five horizons. The integration test fits one three-tree forest in each of these 60 combinations. The repository reports no new full-sample industry estimates. The [comparison helper](../+employment/compareTable5.m) rejects shortened samples.

[Study overview](../README.md) · [Evaluation method](methods.md) · [Options and output fields](usage.md)
