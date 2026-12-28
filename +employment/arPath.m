function [path, order] = arPath(history, h, criterion)
%ARPATH Choose an autoregression of order 1 to 4 and iterate it h months.
%   [PATH, P] = employment.arPath(Y, H) selects P by BIC on the most recent
%   monthly observations Y, then returns H monthly forecasts. Average PATH
%   for growth targets. Take its last element for an end-of-period level.
%   CRITERION can be "AIC" for comparison with the research driver.
%   Requires Econometrics Toolbox.
%
%   Example
%       [path, p] = employment.arPath(randn(48, 1), 6);
%       growth = mean(path);
%
%   See also employment.response, run_study

    arguments
        history (:,1) double {mustBeFinite, mustBeReal}
        h (1,1) double {mustBePositive, mustBeInteger}
        criterion (1,1) string {mustBeMember(criterion, ["BIC","AIC"])} = "BIC"
    end

    n = numel(history);
    if n < 10
        error("employment:ARHistory", "Provide at least ten monthly observations.")
    end

    penalty = log(n);
    if criterion == "AIC"
        penalty = 2;
    end
    scores = inf(1, 4);
    models = cell(1, 4);
    for p = 1:4
        try
            model = arima(ARLags=1:p);
            [models{p}, ~, logL] = estimate(model, history, Display="off");
            % The variance adds the same penalty to every candidate.
            scores(p) = -2 * logL + penalty * (p + 1);
        catch problem
            warning("employment:ARFit", "Could not estimate AR(%d). %s", p, problem.message)
        end
    end

    [best, order] = min(scores);
    if ~isfinite(best)
        error("employment:ARFitFailed", "No autoregression could be estimated.")
    end
    path = forecast(models{order}, h, Y0=history);
end
