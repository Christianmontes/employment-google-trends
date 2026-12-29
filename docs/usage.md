# Running and extending the study

Open the repository root in MATLAB. The `+employment` folder is a MATLAB namespace. Add only its parent to the path if you work elsewhere. For scripts, run `addpath(fullfile(pwd,"examples"))` in the project root. Then type `quick_start`, `one_origin`, `alternative_targets`, `table_one` or `table_five`.

## Follow one prediction

```matlab
employment.fetchData()
trial = run_study(Models=["RF-Google","RF-jobs"], Horizons=3, ...
    MaxOrigins=1, Repetitions=25, Verbose=false);
f = trial.Forecasts;
disp(f(:, ["Model","Origin","TargetDate","Forecast","MeanForecast","Actual"]))
disp(split(f.Predictors(f.Model == "RF-Google"), " | "))
```

Read one row from left to right. `Origin` is March 2008. `TargetDate` is June 2008, the final month of the three-month growth average. `Forecast` is the model prediction and `MeanForecast` is the rolling mean. `Actual` is the outcome observed over April–June. The last line prints the queries the model selected for this date.

The [quick example](../examples/quick_start.m) uses just one date and 25 trees. To follow the transformations, selection and estimation steps individually, open [one_origin.m](../examples/one_origin.m). It uses the same dates with complete subset regression and checks the result against `run_study`.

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

## Run the national study

```matlab
study = run_study(OutputFolder=fullfile("runs","national"));
disp(study.Scores(:, ["Model","Horizon","N","R2Percent","RMSFE"]))
disp(study.VsJobs(:, ["Horizon","N","Ratio"]))
employment.plotResults(study);
```

Use a new directory for each run. The [national example](../examples/table_one.m) writes to `runs/table-one` and also saves the figure and a separate Table 1 comparison. For a smaller experiment, set `Models=["RF-Google","RF-jobs"]` and `Horizons=3`. The [methods guide](methods.md#random-draws) explains how horizon order affects the random draws.

## Read the output

| MATLAB field | Output file | Contents |
| --- | --- | --- |
| `Forecasts` | `forecasts.csv` | One row per model, horizon and forecast origin. Includes the outcome, forecasts, errors, cumulative loss gains, selected predictors, elastic-net penalty, refinement flag, draws, subset counts, block length and AR order where applicable. |
| `Scores` | `scores.csv` | One row per model and horizon relative to the rolling mean. |
| `VsJobs` | `vs-jobs.csv` | Direct comparison of `RF-Google` and `RF-jobs`, written only when both are present. |
| `Settings` | `settings.csv` | Mode, effective settings, seed, target, sample limit and MATLAB version. |

To explore the national results without fitting the models again, load the saved tables. Preserve text as strings.

```matlab
folder = fullfile("runs","national");
saved.Scores = readtable(fullfile(folder,"scores.csv"), TextType="string");
saved.VsJobs = readtable(fullfile(folder,"vs-jobs.csv"), TextType="string");
saved.Forecasts = readtable(fullfile(folder,"forecasts.csv"), TextType="string");
disp(saved.Scores(saved.Scores.Model == "RF-Google", ["Horizon","N","R2Percent"]))
employment.plotResults(saved);
```

If you ran `table_one`, set `folder = fullfile("runs","table-one")` instead. For runs without the single-query comparison, replace the `vs-jobs.csv` line with `saved.VsJobs = table();`. A blank numeric diagnostic in a CSV means it does not apply or cannot be estimated. See the [score definitions](methods.md).

## When did the forecasts improve?

The following example uses the national output loaded above. It shows the cumulative gain in squared error over the rolling mean for the three-month Google Trends forest.

```matlab
f = saved.Forecasts;
pathRows = f(f.Model == "RF-Google" & f.Horizon == 3, :);
pathRows = sortrows(pathRows, "TargetDate");
plot(pathRows.TargetDate, pathRows.CSSED, LineWidth=1.5)
yline(0, ":")
xlabel("End of forecast period")
ylabel("Cumulative reduction in squared error")
```

A rising line means the forest made smaller errors over that stretch. A falling line means the rolling mean did better. A positive final value means the forest improved on the mean over the entire period. The [results page](results.md#inspect-the-forecasts-behind-a-score) also shows how to compare two forests directly. Set `study = saved` to use its example with these files.

## Change a target

```matlab
industry = run_study(Target="MANEMP", Models="RF-Google", Horizons=[1 3 6]);
disp(industry.Scores)
```

The same interface works for all [released outcomes](data.md). For a complete industry run, use [table_five.m](../examples/table_five.m). It fits 613 forecasts in each of twelve industries, saves each series separately and compares all 60 out-of-sample R² values with Table 5. For published scores, use `employment.compareTable5(industry)` on the manufacturing sample above. Applying additional estimators or horizons to an alternative target is an extension when the article does not report that combination.

## Tests

```matlab
tests = runtests("tests");
assertSuccess(tests)
```

Core tests use small deterministic samples. Integration tests run when the data are present in `data/` or `EMPLOYMENT_DATA` points to their directory. They never download inputs. Check the incomplete count if you expect the complete suite.

[Study overview](../README.md) · [Results](results.md) · [Replication note](replication.md)
