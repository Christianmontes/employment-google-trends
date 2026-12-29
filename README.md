# In Search of a Job

**Can searches for jobs help forecast US employment growth?** This MATLAB project compares 172 Google Trends queries with 135 macroeconomic and survey indicators, a single search for *jobs*, and an autoregression. Forecasts range from one month to a year ahead.

Daniel Borup and Erik Christian Montes Schütte (2022), [*In Search of a Job: Forecasting Employment Growth Using Google Trends*](https://doi.org/10.1080/07350015.2020.1791133), *Journal of Business & Economic Statistics*, 40(1), 186–200.

[Quick start](#quick-start) · [Results](docs/results.md) · [Methods](docs/methods.md) · [Data](docs/data.md) · [Implementation notes](docs/changes.md)

## Quick start

Use MATLAB with Statistics and Machine Learning Toolbox. The `AR` benchmark also needs Econometrics Toolbox. The project was tested with MATLAB R2025a Update 1. The downloader uses MATLAB’s JVM.

[Download the repository](https://github.com/Christianmontes/employment-google-trends/archive/refs/heads/main.zip) or clone it, open its root in MATLAB and run the following commands.

```matlab
employment.fetchData()
trial = run_study(Models=["RF-Google","RF-jobs"], ...
    Horizons=1, MaxOrigins=4, Repetitions=25);
disp(trial.Forecasts(:, ["Model","Origin","TargetDate","Forecast","Actual"]))
```

This short run makes four one-month forecasts for each model with 25 trees. The downloader verifies the four original files and keeps them outside Git. [Offline instructions](docs/data.md) are available if you already have the replication archive.

## Reproduce the main experiment

```matlab
study = run_study();
comparison = employment.compareTable1(study);
disp(comparison(:, ["Panel","Model","Horizon","Paper","Rerun","Gap"]))
employment.plotResults(study);
```

The complete run fits **eight models at five horizons**, covering 613 origin–horizon pairs and 4,904 dated forecasts. It can take over an hour. Pass `OutputFolder=fullfile("runs","national")` to save a new set of CSV files.

**The Google Trends forest had the lowest forecast error at all five horizons.** Compared with the rolling mean, it reduced squared error by 28.59% one month ahead and 63.00% twelve months ahead. Its five R² scores are within 0.92 percentage points of the article. The largest differences are in the autoregression.

![Out-of-sample R-squared by forecast horizon for Google Trends and macroeconomic predictors, with one panel each for random forest, bagging and complete subset regression.](docs/accuracy.png)

Each panel compares the same method with different predictors. A value above zero means less squared error than the rolling mean. The chart uses fresh estimates with the paper settings. [See the numerical comparison](docs/results.md) for all 45 entries of Table 1, including the forest against the single search term.

## How a forecast works

A forecast made in March 2008 at a three-month horizon predicts average growth in April–June. The last training example uses December 2007 predictors and growth in January–March 2008. The same timing rule holds throughout the sample.

1. Transform each search history through the forecast month. Keep the macroeconomic series as supplied.
2. Select ten predictors with an elastic net on the latest 48 completed responses.
3. Fit a random forest, average hard-threshold bootstrap regressions, or average all three-predictor regressions.
4. Evaluate the dated predictions against the rolling mean. Compare the Google forest directly with the single-query forest as well.

The default `Mode="paper"` follows the article. The historical programs use different settings in several places. `Mode="archive"` is provided for comparison, with a warning for historical bagging because it used future outcomes for block selection. [Read the differences](docs/changes.md) before interpreting a rerun.

## Explore the code

| I want to… | Start here |
| --- | --- |
| See the inputs, terms and fitted value for one forecast | [One forecast origin](examples/one_origin.m) |
| Try a small experiment | [Quick example](examples/quick_start.m) |
| Save the full comparison and chart | [Table 1](examples/table_one.m) |
| Forecast unemployment or an industry series | [Alternative targets](examples/alternative_targets.m) |
| Compare all twelve industries with Table 5 | [Industry forests](examples/table_five.m) |
| Change models, horizons, seed or repetitions | [Options and output fields](docs/usage.md) |
| Inspect the estimators | [MATLAB function index](+employment/Contents.m) |

Run `help run_study` or `help employment.prepareGoogle` for examples in MATLAB. After downloading the inputs, run the tests from the project root.

```matlab
tests = runtests("tests");
assertSuccess(tests)
```

## Check the industry forecasts

The 12 industry series in Table 5 use the same rolling design. Try one manufacturing forecast first.

```matlab
trial = run_study(Target="MANEMP", Models="RF-Google", ...
    Horizons=3, MaxOrigins=1, Repetitions=3);
disp(trial.Forecasts)
```

For the **full industry experiment**, run the following from the project root. It requests 7,356 forests, each with 800 trees. The results here cover only the short checks for all 60 industry and horizon combinations.

```matlab
addpath(fullfile(pwd, "examples"))
table_five
```

## Scope and citation

The focus is the national forecasting exercise in Table 1 and the alternative targets in the [original replication download](https://www.dropbox.com/sh/mmvsr5180zkxrnn/AADLShYnHdxz0Y79v6O1naWta?dl=1). The project does not recreate the state panels, original search collection, model confidence sets or every additional analysis in the paper.

Please cite the [article](https://doi.org/10.1080/07350015.2020.1791133) and record the commit, MATLAB release, mode and seed of your run. Citation metadata are in [CITATION.cff](CITATION.cff). The original data remain with their providers.
