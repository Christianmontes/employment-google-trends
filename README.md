# In Search of a Job

**Can Google searches help forecast US employment growth?** This MATLAB project lets you compare a single search for *jobs* with a model that chooses from 172 search terms each month. You can also try 135 macroeconomic and survey indicators, forecast individual industries, or inspect a single prediction from start to finish.

[Read the paper](https://doi.org/10.1080/07350015.2020.1791133) · [Download the code](https://github.com/Christianmontes/employment-google-trends/archive/refs/heads/main.zip) · [National results](docs/results.md) · [Data](docs/data.md) · [Methods](docs/methods.md)

## Make a three-month forecast

Open the project root in MATLAB. You need Statistics and Machine Learning Toolbox. The full study also uses Econometrics Toolbox for the autoregression. We tested the code with MATLAB R2025a Update 1.

```matlab
employment.fetchData()
trial = run_study(Models=["RF-Google","RF-jobs"], Horizons=3, ...
    MaxOrigins=1, Repetitions=25, Verbose=false);
f = trial.Forecasts;
disp(f(:, ["Model","Origin","TargetDate","Forecast","MeanForecast","Actual"]))
disp(split(f.Predictors(f.Model == "RF-Google"), " | "))
```

Imagine it is **March 2008**. Both forests predict average monthly employment growth over April, May and June. The first selects ten search terms using the released series through March. The second uses only *jobs*. The last line shows which terms the first forest selected.

This example uses 25 trees and one forecast date so you can see how the models work. The [data guide](docs/data.md) covers the four verified inputs and offline setup.

## What did the forecasts show?

In the national run, the **Google Trends random forest had the lowest average squared forecast error at all five horizons**. Compared with the forest using only *jobs*, it reduced root mean squared forecast error by **13.8% one month ahead** and **38.2% twelve months ahead**.

![Out-of-sample R-squared by horizon for random forests, bagging and complete subset regression. The Google Trends models outperform their macroeconomic counterparts at the longer horizons.](docs/accuracy.png)

Each panel holds the forecasting method fixed and changes the predictors. Values above zero mean the model improved on a rolling mean. [Explore the eight models and their scores](docs/results.md).

## Run the national study

```matlab
study = run_study();
disp(study.Scores(:, ["Model","Horizon","N","R2Percent","RMSFE"]))
disp(study.VsJobs(:, ["Horizon","N","Ratio"]))
employment.plotResults(study);
```

This estimates 4,904 forecasts at horizons of 1, 3, 6, 9 and 12 months. Allow about an hour or more, depending on your machine. To keep the forecasts and settings, use `run_study(OutputFolder=fullfile("runs","national"))` with a new folder. [See how to read saved results](docs/usage.md#read-the-output).

## Explore the study

| Question | Starting point |
| --- | --- |
| Which search terms enter a forecast? | [Two small forests](examples/quick_start.m) |
| How do 48 completed outcomes become a prediction? | [One forecast step by step](examples/one_origin.m) |
| How do the methods perform at different horizons? | [National experiment and figure](examples/table_one.m) |
| Can I forecast manufacturing employment or the unemployment rate? | [Alternative targets](examples/alternative_targets.m) |
| How do I run all 12 industries? | [Industry forecasts](examples/table_five.m) |
| How do I change the model, sample size or seed? | [MATLAB options](docs/usage.md) · [Function index](+employment/Contents.m) |

For the underlying design, see [forecast timing and estimation](docs/methods.md). The [replication note](docs/replication.md) connects these estimates to Table 1 and documents the historical specifications. The [usage guide](docs/usage.md#tests) explains how to run the tests.

## Citation and scope

Daniel Borup and Erik Christian Montes Schütte (2022), [*In Search of a Job: Forecasting Employment Growth Using Google Trends*](https://doi.org/10.1080/07350015.2020.1791133), *Journal of Business & Economic Statistics*, 40(1), 186–200. [Citation metadata](CITATION.cff)

The code covers the national experiment and the alternative targets in the [public dataset](docs/data.md). It uses the released data vintage. State panels, original search collection and model confidence sets are outside its scope. Please cite the article and record your commit, MATLAB release, settings and seed.
