function [metrics, cssed] = score(actual, forecast, benchmark, h, mode)
%SCORE Compare aligned point forecasts under squared error loss.
%   [M, CSSED] = employment.score(Y, F, B, H) compares model F with benchmark
%   B for the same realized outcomes Y. M.R2Percent is 100*(1-SSE_F/SSE_B).
%   M.Ratio is RMSFE_F/RMSFE_B. A rising CSSED or a positive Diebold–Mariano
%   statistic favors F. The paper calculation uses a centered Newey–West
%   variance with bandwidth H-1. Set MODE to "archive" to use the released
%   helper's raw lag products. Undefined statistics are returned as NaN.
%
%   Example
%       [m, gains] = employment.score([1;2;3], [1;2;2], [0;1;2], 1);
%
%   See also employment.compareTable1, run_study

    arguments
        actual (:,1) double {mustBeFinite, mustBeReal}
        forecast (:,1) double {mustBeFinite, mustBeReal}
        benchmark (:,1) double {mustBeFinite, mustBeReal}
        h (1,1) double {mustBeInteger, mustBePositive}
        mode (1,1) string {mustBeMember(mode, ["paper","archive"])} = "paper"
    end

    n = numel(actual);
    if n == 0 || numel(forecast) ~= n || numel(benchmark) ~= n
        error("employment:Dimensions", "Use equally long, nonempty forecast and outcome vectors.")
    end

    modelLoss = (actual - forecast).^2;
    baseLoss = (actual - benchmark).^2;
    difference = baseLoss - modelLoss;
    cssed = cumsum(difference);
    metrics.N = n;
    metrics.RMSFE = sqrt(mean(modelLoss));
    metrics.BenchmarkRMSFE = sqrt(mean(baseLoss));
    metrics.Ratio = NaN;
    metrics.R2Percent = NaN;
    if sum(baseLoss) > 0
        ratioSquared = sum(modelLoss) / sum(baseLoss);
        metrics.Ratio = sqrt(ratioSquared);
        metrics.R2Percent = 100 * (1 - ratioSquared);
    end
    metrics.DM = dieboldMariano(difference, h, mode);
end

function statistic = dieboldMariano(d, h, mode)
%DIEBOLDMARIANO Studentize mean loss gains with the requested overlap rule.

    n = numel(d);
    statistic = NaN;
    if n <= h || all(d == d(1))
        return
    end
    if mode == "archive"
        series = d;
        variance = var(d);
        weights = ones(1, h-1);
    else
        series = d - mean(d);
        variance = mean(series.^2);
        weights = 1 - (1:h-1) / h;
    end
    for lag = 1:h-1
        covariance = (series(1+lag:end)' * series(1:end-lag)) / n;
        variance = variance + 2 * weights(lag) * covariance;
    end
    if variance > 0
        statistic = mean(d) / sqrt(variance / n);
    end
end
