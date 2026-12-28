%% Inspect a small rolling forecast
% Open the repository root in MATLAB. Run employment.fetchData once first.
% Six forecast origins and 25 trees are a workflow check only.

trial = run_study(Models=["RF-Google","RF-jobs","CSR-Google"], ...
    Horizons=[1 3], MaxOrigins=6, Repetitions=25, Verbose=false);

disp(trial.Scores(:, ["Model","Horizon","N","R2Percent","Ratio"]))
disp(trial.VsJobs(:, ["Model","Benchmark","Horizon","Ratio"]))

%% Trace the first one-month prediction
% The target date is one month after the forecast origin. The model
% receives only outcomes that were complete at the origin.

first = trial.Forecasts(1, ["Origin","TargetDate","Forecast","MeanForecast","Actual"]);
disp(first)
disp(trial.Forecasts.Predictors(1))
