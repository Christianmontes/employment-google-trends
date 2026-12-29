# Estimation settings and implementation notes

The default configuration implements the forecasting rules described in [Borup and Schütte (2022)](https://doi.org/10.1080/07350015.2020.1791133). Use [specification.m](../+employment/specification.m) to inspect the effective settings. The optional archive mode supports historical checks with the [original inputs](data.md). The [replication note](replication.md) documents the national estimates and the original calculations.

## Estimator settings

| Decision | Default `Mode="paper"` | Comparison `Mode="archive"` |
| --- | --- | --- |
| Elastic-net selection, Section 3.1 | Aim for ten nonzero slopes. Refine the interval if the default grid skips ten. | First point on MATLAB’s ascending grid with at most ten slopes. |
| Bootstrap block length, Section 3.2 | Estimate from the 48 completed responses available at the origin. | Use the original 48 + h response vector. The last h outcomes are incomplete at the origin. |
| Threshold t statistics, footnote 17 | Newey–West with h − 1 lags. | Heteroskedasticity adjustment with zero lags. |
| Complete subset regressions, Section 3.3 | Average models with three predictors plus a constant. | Average two-predictor models. The released helper counts the intercept-only model in position one, so position three corresponds to two slopes. |
| Forest for `jobs`, Section 3.4 | 800 trees, as in the research driver. | Eight trees, as in the public single-query driver. |
| Autoregressive order, Section 3 | BIC over orders one through four. | AIC as in the 2020 driver. Both modes use monthly data through the forecast origin. See [AR timing](replication.md#autoregressive-benchmark). |
| Diebold–Mariano statistic, Section 3.5 | Centered loss gains with Bartlett weights through lag h − 1. | Sample variance plus twice the unweighted raw lag products divided by the sample size, as in the public helper. |

**Archive bagging uses future information to set the block length.** Use it only to study the behavior of the old programs. Both modes fit the predictor screen and the bootstrap regressions on completed outcomes. The block length affects which rows are drawn together.

The article specifies the target size for the elastic net. It does not prescribe a numerical search between grid points. The bisection in [selectPredictors.m](../+employment/selectPredictors.m) is an implementation choice. The search first brackets the skipped count locally. It uses a relative tolerance of 10⁻⁸ and can widen the bracket if a boundary shifts when a penalty is fit in isolation. The `Refined` column shows where it was used. The article also leaves some software choices open. We keep the original `log(1+x)` transformation, the ADF cutoffs, the order of transformations, the path defaults, seed 7 and the circular block rule.

## Mapping the old programs

| Original file or group | New command or function |
| --- | --- |
| `RF_Xg.m` and `RF_jobs.m` | `run_study(Models=["RF-Google","RF-jobs"])` |
| `Bagging_Xg.m` and `Bagging_Xm.m` | `run_study(Models=["Bagging-Google","Bagging-Macro"])` |
| `CSR_Xg.m` and `CSR_Xm.m` | `run_study(Models=["CSR-Google","CSR-Macro"])` |
| Two Google forest drivers for alternative targets | [One example with a named target](../examples/alternative_targets.m) |
| Macro forest and AR research drivers | `run_study(Models=["RF-Macro","AR"])` |
| `detr`, `ADF_IC` and `deseas` | [prepareGoogle](../+employment/prepareGoogle.m) |
| `lngrowth` and repeated time indexing | [response](../+employment/response.m) and [windows](../+employment/windows.m) |
| `soft_threshold` and estimator helpers | [selectPredictors](../+employment/selectPredictors.m) and [fitWindow](../+employment/fitWindow.m) |
| `dmtest` and `CSSEDf` | [score](../+employment/score.m) |

The two public alternative-target scripts contain the same executable steps. Select each outcome by its column name. An individual call starts a fresh random stream for that target. The original loop carried its stream from one target to the next.

## Engineering changes

- One calendar replaces five copies of the rolling loop per driver. Every output row carries both the forecast origin and the end of the prediction interval.
- The data loader checks all four calendars, including the unusual date encoding in the macro workbook. See [data notes](data.md).
- Forecasts, settings and scores have distinct outputs. A run never clears the workspace, suppresses all warnings, installs dependencies or overwrites an earlier results directory.
- Every error is actual minus forecast. The stored benchmark RMSFE is the square root of **mean** squared error. The original variable named `RMSE_rollmean` held the square root of the **sum**. The common sample size cancels in a ratio.
- Complete subset regression enumerates only the size it needs. The bootstrap slope tests use centered columns, avoiding repeated matrix inversions. Degenerate samples and unavailable inference are handled explicitly.
- Each model has its own seeded stream. The calling session’s stream is restored on exit. Tree construction and elastic-net paths can still depend on MATLAB and toolbox versions.

Archive mode follows the released scripts where available and the 2020 research driver for the AR benchmark. This project implements the methods in new functions. The old bundle includes work on covariance estimation and automatic block selection credited to Kevin Sheppard and Andrew Patton. The statistical methods and further references are described in Sections 2–3 of the article.

[Methods](methods.md) · [Measured results](results.md) · [Study overview](../README.md)
