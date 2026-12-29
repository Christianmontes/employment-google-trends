# From monthly data to a forecast

[Run the worked example](../examples/one_origin.m) to follow one three-month prediction. The larger experiment repeats the same steps by origin and horizon.

## Rolling design

For growth series, the response attached to origin $t$ is

$$
y_t^{(h)} = \frac{1}{h}\sum_{j=1}^{h} y_{t+j}.
$$

At origin $t$, fit to the 48 pairs indexed by $s=t-h-47,\ldots,t-h$. Each pair contains $X_s$ and $y_s^{(h)}$. The newest training outcome ends at $t$. Forecast with the current row $X_t$. The rolling mean uses the same 48 training responses. The autoregression uses the last 48 individual monthly observations through $t$ to forecast months $t+1$ through $t+h$. [windows.m](../+employment/windows.m) and [response.m](../+employment/response.m) define that alignment.

| Horizon in months | First origin | First outcome ends | Final origin | Forecasts |
| ---: | --- | --- | --- | ---: |
| 1 | Jan 2008 | Feb 2008 | Jan 2019 | 133 |
| 3 | Mar 2008 | Jun 2008 | Nov 2018 | 129 |
| 6 | Jun 2008 | Dec 2008 | Aug 2018 | 123 |
| 9 | Sep 2008 | Jun 2009 | May 2018 | 117 |
| 12 | Dec 2008 | Dec 2009 | Feb 2018 | 111 |

All five horizons end in February 2019. Their evaluation periods differ at the beginning. Longer horizons also have more overlapping outcomes.

## Predictor preparation

1. **Google Trends.** [prepareGoogle.m](../+employment/prepareGoogle.m) uses the entire search history through the current origin. It applies $\log(1+x)$ so that zeros are allowed. For each term, BIC selects zero, one or two lagged differences on a common sample. A sequence of 1% augmented Dickey–Fuller tests chooses between levels, linear detrending, quadratic detrending and first differences. The critical values are −3.55, −3.83 and −4.37. The differenced history starts with zero. Residualizing against twelve calendar indicators removes seasonality. This calculation repeats when the origin advances.
2. **Macro and surveys.** The released panel enters in its supplied form. The search transformations apply only to Google data.
3. **Targeting.** [selectPredictors.m](../+employment/selectPredictors.m) fits a separate elastic-net path for each panel, origin and horizon, using only the 48 training pairs. The mixing parameter is 0.5. The target is ten nonzero slopes. If the ascending grid jumps from eleven directly to nine, paper mode searches between those penalties. It stops at a fit with ten active slopes. If tied entries prevent that, the code reports the smaller set it found. Archive mode takes the first grid point with at most ten. The `jobs` and AR benchmarks skip this step.

## Estimators

| Model | Forecast rule |
| --- | --- |
| Random forest | [fitWindow.m](../+employment/fitWindow.m) averages 800 regression trees with MATLAB `TreeBagger` defaults. `RF-jobs` follows the same procedure with the single transformed query. |
| Bagging | [blockLength.m](../+employment/blockLength.m) selects a circular block width using the training responses. [baggedForecast.m](../+employment/baggedForecast.m) resamples the 48 predictor–response pairs 800 times. Within each sample, keep individual slopes with absolute Newey–West t statistics above 2.58, fit a joint regression with a constant and predict the current row. Average the predictions. |
| Complete subset regression | [subsetForecast.m](../+employment/subsetForecast.m) fits every distinct triple of targeted predictors with an intercept and averages their forecasts. Ten available predictors yield 120 regressions. If fewer than three survive, use all available columns. |
| Autoregression | [arPath.m](../+employment/arPath.m) fits orders 1–4 to the last 48 observed **monthly** values, selects by BIC and iterates the chosen model. Average its first h predictions for growth or use its final prediction for a level. |

A threshold that selects nothing gives an intercept-only prediction. A rank-deficient regression uses the minimum-norm least-squares solution. If an AR candidate fails to fit, the routine reports the failure and considers the remaining orders. It stops if all orders fail.

## Forecast evaluation

Let $e_t$ denote the actual outcome minus the model forecast and $b_t$ the corresponding benchmark error. [score.m](../+employment/score.m) uses a common set of forecast dates.

| Field | Definition | Interpretation |
| --- | --- | --- |
| `RMSFE` | $\sqrt{\sum_t e_t^2 / n}$ | Typical error in the original outcome units |
| `Ratio` | $\sqrt{\sum_t e_t^2 / \sum_t b_t^2}$ | Below 1 favors the model |
| `R2Percent` | $100(1-\mathrm{Ratio}^2)$ | A value of 25 means 25% less squared error |
| `CSSED` | Running sum of $b_t^2-e_t^2$ | A rising path indicates periods of improvement |
| `DM` | Mean of $b_t^2-e_t^2$ divided by its estimated standard error | Positive values favor the model |

The paper setting estimates the long-run variance of the centered loss differential with Bartlett weights $1-j/h$ for lags $j=1,\ldots,h-1$. The hard-threshold regressions use the same bandwidth on their slope scores. Undefined ratios or test statistics are `NaN`. A short demonstration is unsuitable for inference.

`Scores` compares each model with the rolling mean. `VsJobs` directly compares the two forests when both are present. It uses their forecast errors on matching dates. [Explore the national estimates](results.md) or [calculate the comparison from dated errors](results.md#inspect-the-forecasts-behind-a-score).

## Random draws

Each model starts from its own Mersenne Twister stream with seed 7. A run consumes that stream in the requested horizon order and then in ascending origin order within a horizon. Selecting a subset of **models** preserves the random sequence for the others. Skipping **horizons** or shortening a sample changes which draws reach later horizons. The first three-month forecast in an isolated run can therefore differ from its counterpart after the complete one-month exercise.

Record the release, seed, model list, horizon order, sample size, repetition count and mode with any reported result. A seed alone cannot establish that two MATLAB versions or two implementations produce identical forests.

[Data](data.md) · [Implementation notes](changes.md) · [Study overview](../README.md)
