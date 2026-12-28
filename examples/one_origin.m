%% Reconstruct the first three-month Google forecast from individual functions
% Open the repository root and run employment.fetchData once first.

d = employment.readData();
spec = employment.specification();
h = 3;
calendar = employment.windows(numel(d.Dates), h, spec.Window);
t = calendar.Origin(1);
training = calendar.FirstTrain(1):calendar.LastTrain(1);

%% Transform only the observed history and target the predictors
% Each of the 48 responses ends by the end of month t.

outcomes = employment.response(d.Targets.Employment_growth, h);
y = outcomes(training);
x = employment.prepareGoogle(d.Google(1:t, :));
[keep, lambda] = employment.selectPredictors(x(training, :), y);
disp(d.Terms(keep))
disp(lambda)

%% Compare all three-predictor regressions with the rolling mean
% If the selector keeps ten terms, 120 regressions contribute to this forecast.

fit = employment.fitWindow("CSR", x(training, keep), y, x(t, keep), h, spec);
disp(table(d.Dates(t), d.Dates(t+h), fit.Value, mean(y), outcomes(t), ...
    VariableNames=["Origin","TargetDate","Forecast","MeanForecast","Actual"]))

%% Check that the high-level entry point makes the same forecast

trial = run_study(Models="CSR-Google", Horizons=h, MaxOrigins=1, Verbose=false);
assert(abs(trial.Forecasts.Forecast - fit.Value) < 1e-10)
