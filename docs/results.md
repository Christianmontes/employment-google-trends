# Checking the employment forecasts

Table 1 in the [article](https://doi.org/10.1080/07350015.2020.1791133) reports out-of-sample R² in percent against a rolling mean and the RMSFE ratio of the two forests. Each forecast uses 48 completed responses. We distinguish the numbers in print, scores from the authors’ retained errors and new fits to the public inputs.

## A reproducible example with complete subset regression

These full-sample estimates use the paper setting in MATLAB R2025a Update 1. There are 133, 129, 123, 117 and 111 out-of-sample observations as the horizon increases. The two panels supply 1,226 forecasts in total.

| Complete subset regression | 1 month | 3 months | 6 months | 9 months | 12 months |
| --- | ---: | ---: | ---: | ---: | ---: |
| Google Trends, paper | 26.64 | 46.55 | 46.15 | 51.39 | 50.09 |
| Google Trends, rerun | 24.79 | 46.08 | 47.42 | 55.65 | 52.85 |
| Macro and surveys, paper | 23.07 | 33.02 | 28.20 | −9.99 | −67.23 |
| Macro and surveys, rerun | 22.63 | 34.13 | 28.37 | −15.89 | −79.04 |

The Google panel beats the rolling mean and the macro panel at every horizon in this comparison. The largest differences between published and new scores occur at the longer horizons for macro predictors. The default implements the ten-predictor target and three-slope subsets described in the article. The historical comparison below quantifies the results when the original code settings are used.

```matlab
r = run_study(Models=["CSR-Google","CSR-Macro"]);
disp(employment.compareTable1(r))
employment.plotResults(r);
```

[Run all eight models](../examples/table_one.m) for the complete 45-entry comparison with the article. Gaps in Panel A are percentage points. Gaps in Panel B are ratio units.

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
