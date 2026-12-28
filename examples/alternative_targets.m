%% Forecast an unemployment rate and a sector growth series
% Change MaxOrigins and Repetitions, or omit both for full samples.
% Use the repository root and run employment.fetchData before this example.

for target = ["UNRATE", "MANEMP"]
    result = run_study(Target=target, Models="RF-Google", Horizons=[1 6], ...
        MaxOrigins=3, Repetitions=20, Verbose=false);
    disp(result.Forecasts(:, ["Target","Horizon","Origin","TargetDate","Forecast","Actual"]))
end
