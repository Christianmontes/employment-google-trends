%% Does a wider set of search terms help?
% Run employment.fetchData once from the repository root. Start with two
% small forests. Each predicts average growth in April through June 2008.
% A single date illustrates the forecast. Use the full study for accuracy.

trial = run_study(Models=["RF-Google","RF-jobs"], Horizons=3, ...
    MaxOrigins=1, Repetitions=25, Verbose=false);
f = trial.Forecasts;
disp(f(:, ["Model","Origin","TargetDate","Forecast","MeanForecast","Actual"]))

%% Which queries did the model select in March?
% RF-Google screens the search panel using 48 completed responses.
% RF-jobs always uses the same query. Each model sees the same outcome.

disp(split(f.Predictors(f.Model == "RF-Google"), " | "))
