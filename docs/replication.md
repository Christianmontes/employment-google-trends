# Replication note for Table 1

The [national results](results.md) are new estimates from the [released inputs](data.md). This note connects them to [Borup and Schütte (2022), Table 1](https://doi.org/10.1080/07350015.2020.1791133). The Google Trends forest has the smallest mean squared forecast error at each horizon in both the article and the new estimates.

## Compare a run with the article

With a complete national run in `study`, use the following commands. The [national example](../examples/table_one.m) saves the same comparison to `table-one.csv`.

```matlab
comparison = employment.compareTable1(study);
disp(comparison(:, ["Panel","Model","Horizon","Paper","Rerun","Gap"]))
```

`Gap` is the new estimate minus the published one. It is measured in percentage points for Panel A and ratio units for Panel B. The helper accepts a subset of models or horizons with complete evaluation periods. Short demonstrations cannot be used for this comparison.

<details>
<summary>Panel A · All 40 national R² scores, in percent</summary>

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

The largest absolute difference for the Google forest is 0.913 percentage points. The five single-query estimates match the printed percentages to two decimals. These are the five exact matches at that precision among the 40 new scores. See [estimation settings](changes.md) for the numerical choices and [random draws](methods.md#random-draws) for the role of seed and horizon order.

</details>

## Autoregressive benchmark

The 2019 calculation ended the 48-month AR history **h − 1 months early**. It used the last training index for the averaged response as the cutoff for the monthly series. For the forecast dated March 2008 at a three-month horizon, it fitted through January and predicted February–April. The outcome it scored was April–June. At one month the two calendars coincide.

The 2020 program moved the cutoff to the forecast month. We verified the two calendars against all 613 dated predictions from 2019 and the corresponding errors from 2020. Reconstructing the earlier dates with AIC reproduces every printed AR percentage. Changing only the dates reproduces the later results. The present code uses the aligned dates in both modes. The default selects the lag order by BIC as specified in Section 3 and iterates the monthly forecasts as described in footnote 15.

| AR specification · out-of-sample R² (%) | 1 month | 3 months | 6 months | 9 months | 12 months |
| --- | ---: | ---: | ---: | ---: | ---: |
| 2019 · early cutoff, AIC · printed | 17.16 | 9.40 | −12.44 | −67.41 | −108.13 |
| 2020 · aligned, AIC · `archive` | 17.16 | 32.99 | 28.00 | 27.29 | −5.03 |
| Current · aligned, BIC · `paper` | 17.44 | 27.88 | 21.97 | 22.64 | −3.76 |

The aligned AR improves on the rolling mean through nine months. This revises the interpretation of the AR benchmark at six and nine months. The other models use their own forecasts and the rolling mean as their common benchmark, so the AR timing change leaves their scores unchanged.

<details>
<summary>Reconstruct both historical AR calendars using the public inputs</summary>

Run `employment.fetchData()` first. The calculation holds the data, lag criterion, target dates and rolling mean fixed. Each monthly forecast path is fitted once and then used for both calendars. Only the diagnostic below uses the early cutoff.

```matlab
d = employment.readData();
y = d.Targets.Employment_growth;
paths = nan(numel(y), 12);
for t = 49:numel(y)-1
    monthly = employment.arPath(y(t-47:t), 12, "AIC");
    paths(t, :) = monthly';
end

for h = [1 3 6 9 12]
    calendar = employment.windows(numel(y), h);
    t = calendar.Origin;
    z = employment.response(y, h);
    baseline = mean(z(calendar.FirstTrain + (0:47)), 2);
    early = mean(paths(t-h+1, 1:h), 2);
    current = mean(paths(t, 1:h), 2);
    score = @(p) 100 * (1 - sum((z(t)-p).^2) / sum((z(t)-baseline).^2));
    fprintf("%2d months   2019 %.2f%%   2020 %.2f%%\n", h, score(early), score(current))
end
```

</details>

## Forest comparisons

Panel B compares the RMSFE of the Google Trends forest to the forest using only *jobs*. When both forests share dates and the rolling mean, their ratio equals $\sqrt{(100-G)/(100-J)}$, where $G$ and $J$ are the respective Panel A percentages.

| RMSFE ratio | 1 month | 3 months | 6 months | 9 months | 12 months |
| --- | ---: | ---: | ---: | ---: | ---: |
| Printed Panel B | 0.858 | 0.791 | 0.781 | 0.660 | 0.615 |
| Implied by printed Panel A | 0.861 | 0.763 | 0.764 | 0.657 | 0.623 |
| Retained 2020 errors | 0.861 | 0.763 | 0.764 | 0.657 | 0.623 |
| Current estimates | 0.862 | 0.770 | 0.760 | 0.653 | 0.618 |

The five printed Panel B ratios fall outside the rounding intervals implied by Panel A. For example, 48.01 and 10.72 imply a three-month ratio between 0.76304 and 0.76317 when allowing for rounding. The [new forecasts](results.md#inspect-the-forecasts-behind-a-score) satisfy the identity with unrounded scores.

We also checked the eight retained 2020 score sheets against their dated errors and the rolling mean reconstructed from the public employment series. They agree on all 40 Panel A scores. Of those, 35 match the printed table. Four are explained by AR timing. The remaining entry is the three-month macro forest, with 38.92% in print and 36.14% from the retained errors. The source of that entry and of the printed Panel B ratios remains unresolved. The original score and error workbooks are separate from the public inputs.

## Estimation details

The [implementation notes](changes.md) describe the two settings. In the national run, refining the elastic-net grid yielded ten predictors in all 1,226 selections. The original grid selected ten in 757 cases and fewer in 221 Google and 248 macro windows. With all other settings held fixed, the refinement changed Google forest R² by at most 0.81 percentage points. The largest change across methods was 3.15 percentage points for twelve-month macro CSR.

<details>
<summary>Historical settings for bagging, subset regressions and the single-query forest</summary>

The original bagging rule selects a bootstrap block length using outcomes that were incomplete at the forecast date. Use archive mode only to study the original computation. The default estimates the block length from completed responses.

```matlab
historical = run_study(Mode="archive", ...
    Models=["Bagging-Google","Bagging-Macro","CSR-Google","CSR-Macro"]);
check = employment.compareTable1(historical);
disp(check(:, ["Model","Horizon","Paper","Rerun","Match"]))
```

In MATLAB R2025a Update 1 the historical settings reproduce all 20 printed bagging and subset regression scores. The original public *jobs* driver runs eight trees. The research driver and default configuration run 800. The eight-tree results differ at all five horizons.

</details>

[Study overview](../README.md) · [National forecasts](results.md) · [Methods](methods.md) · [Estimation settings](changes.md)
