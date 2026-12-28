# Running and extending the study

Open the project root in MATLAB. The `+employment` folder is a MATLAB namespace. Add only its parent to the path if you are working elsewhere. No global installation is necessary. To execute the scripts by name, run `addpath(fullfile(pwd,"examples"))` from the root for the current MATLAB session. Then type `quick_start`, `one_origin`, `alternative_targets`, `table_one` or `table_five`.

## Start small

```matlab
employment.fetchData()
trial = run_study(Models=["RF-Google","RF-jobs"], ...
    Horizons=1, MaxOrigins=4, Repetitions=25);
disp(trial.Forecasts(:, ["Model","Origin","TargetDate","Forecast","Actual"]))
```

This tests the workflow. The small sample and 25-tree override make the scores unsuitable for comparison with the article. To see the individual steps, open [one_origin.m](../examples/one_origin.m).

## Choose an experiment

| Option | Default | Effect |
| --- | --- | --- |
| `DataFolder` | `"data"` | Directory with the four [input files](data.md). |
| `OutputFolder` | Empty | Return results in memory. A supplied folder must be new. |
| `Target` | `"Employment_growth"` | One named target, such as `"UNRATE"` or `"MANEMP"`. |
| `Models` | All eight | One model name or an array of names from the table below. |
| `Horizons` | `[1 3 6 9 12]` | Distinct integers from one to twelve in the order to run them. |
| `Mode` | `"paper"` | [Paper or archive settings](changes.md). |
| `Seed` | `7` | Starting seed for each model’s independent random stream. |
| `Repetitions` | `0` | Zero keeps the preset. A positive integer overrides both tree counts and bootstrap draws. |
| `MaxOrigins` | `Inf` | First N origins of each horizon. Omit for complete samples. |
| `Verbose` | `true` | Print progress while preparing histories and forecasting. |

| Method | Search panel | Macro and survey panel |
| --- | --- | --- |
| Random forest | `"RF-Google"` | `"RF-Macro"` |
| Hard-threshold bagging | `"Bagging-Google"` | `"Bagging-Macro"` |
| Complete subset regression | `"CSR-Google"` | `"CSR-Macro"` |

The two remaining models are `"RF-jobs"` for the single query and `"AR"` for the autoregression. Every model is compared with the same rolling mean at a given horizon.

## Reproduce the national comparisons

```matlab
study = run_study(OutputFolder=fullfile("runs","national"));
tableOne = employment.compareTable1(study);
disp(tableOne(:, ["Panel","Model","Horizon","Paper","Rerun","Gap"]))
employment.plotResults(study);
```

Use [table_one.m](../examples/table_one.m) for a version that also saves the comparison and plot. The full run estimates 4,904 dated forecasts. It can take substantial time on a laptop. Use a new directory for each run.

## Read the output

| MATLAB field | Output file | Contents |
| --- | --- | --- |
| `Forecasts` | `forecasts.csv` | One row per model, horizon and forecast origin. Includes the outcome, forecasts, errors, cumulative loss gains, selected predictors, elastic-net penalty, refinement flag, draws, subset counts, block length and AR order where applicable. |
| `Scores` | `scores.csv` | One row per model and horizon relative to the rolling mean. |
| `VsJobs` | `vs-jobs.csv` | Direct comparison of `RF-Google` and `RF-jobs`, written only when both are present. |
| `Settings` | `settings.csv` | Mode, effective settings, seed, target, sample limit and MATLAB version. |

To recompute the comparison or figure later, read the two aggregate files. Preserve text as strings.

```matlab
folder = fullfile("runs","national");
saved.Scores = readtable(fullfile(folder,"scores.csv"), TextType="string");
saved.VsJobs = readtable(fullfile(folder,"vs-jobs.csv"), TextType="string");
disp(employment.compareTable1(saved))
employment.plotResults(saved);
```

If the single-query comparison was omitted, use `saved.VsJobs = table();`. A blank numeric diagnostic in a CSV means it does not apply or cannot be estimated. See the [score definitions](methods.md).

## Change a target

```matlab
industry = run_study(Target="MANEMP", Models="RF-Google", Horizons=[1 3 6]);
disp(industry.Scores)
```

The same interface works for all [released outcomes](data.md). For a complete industry run, use [table_five.m](../examples/table_five.m). It fits 613 forecasts in each of twelve industries, saves each series separately and compares all 60 out-of-sample R² values with Table 5. Use `employment.compareTable5(industry)` for the manufacturing sample above. Applying additional estimators or horizons to an alternative target is an extension when the article does not report that combination.

## Tests

```matlab
tests = runtests("tests");
assertSuccess(tests)
```

Core tests use small deterministic samples. Integration tests run when the data are present in `data/` or `EMPLOYMENT_DATA` points to their directory. They never download inputs. Check the incomplete count if you expect the complete suite.

[Study overview](../README.md) · [Results](results.md)
