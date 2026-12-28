function [x, method, lags] = prepareGoogle(raw)
%PREPAREGOOGLE Transform monthly search intensity using one origin's history.
%   X = employment.prepareGoogle(RAW) accepts nonnegative search data from
%   the first month through the forecast origin. Pass no later observations.
%   It applies log(1+x), selects a stationary representation by ADF tests
%   and removes calendar-month means. The first row is the first month.
%
%   [X, METHOD, LAGS] also returns one transformation label per column
%   and the BIC-selected number of lagged differences (0, 1 or 2).
%
%   Example
%       d = employment.readData("data");
%       [x, method] = employment.prepareGoogle(d.Google(1:49,:));
%
%   See also employment.selectPredictors, employment.windows

    arguments
        raw (:,:) double {mustBeFinite, mustBeNonnegative, mustBeReal}
    end

    n = size(raw, 1);
    if n < 24
        error("employment:ShortHistory", "Provide at least two years of monthly searches.")
    end
    logged = log(1 + raw);
    x = zeros(size(raw));
    method = strings(1, size(raw, 2));
    lags = zeros(size(method));
    time = (1:n)';

    for j = 1:size(raw, 2)
        y = logged(:, j);
        if all(y == y(1))
            method(j) = "constant";
            continue
        end

        % Use the same BIC lag for all three 1% test specifications.
        p = chooseLag(y);
        lags(j) = p;
        if adf(y, p, 0) < -3.55
            method(j) = "level";
            x(:, j) = y;
        elseif adf(y, p, 1) < -3.83
            method(j) = "linear";
            x(:, j) = detrend(y);
        elseif adf(y, p, 2) < -4.37
            method(j) = "quadratic";
            [coeff, ~, scale] = polyfit(time, y, 2);
            x(:, j) = y - polyval(coeff, time, [], scale);
        else
            method(j) = "difference";
            x(:, j) = [0; diff(y)];
        end
    end

    % Equivalent to residualizing each series on twelve monthly indicators.
    months = eye(12);
    seasonal = months(mod(time-1, 12) + 1, :);
    x = x - seasonal * (seasonal \ x);
end

function p = chooseLag(y)
%CHOOSELAG Minimize BIC over a common sample of demeaned ADF regressions.

    u = y - mean(y);
    delta = diff(u);
    rows = (3:numel(delta))';
    x = [u(rows), delta(rows-1), delta(rows-2)];
    n = numel(rows);
    bic = inf(1, 3);
    for k = 1:3
        design = x(:, 1:k);
        residual = delta(rows) - design * (design \ delta(rows));
        bic(k) = log((residual' * residual) / n) + k * log(n) / n;
    end
    [~, best] = min(bic);
    p = best - 1;
end

function statistic = adf(y, p, degree)
%ADF Return the t statistic for the lagged level with a polynomial trend.

    delta = diff(y);
    rows = (1+p:numel(delta))';
    terms = rows .^ (0:degree);
    if p > 0
        terms = [terms, delta(rows - (1:p))];
    end

    % Partial out nuisance regressors. The scalar regression gives the
    % level coefficient's t statistic without inverting a normal matrix.
    pair = [y(rows), delta(rows)];
    residuals = pair - terms * (terms \ pair);
    level = residuals(:, 1);
    change = residuals(:, 2);
    denom = level' * level;
    if denom <= eps * max(1, y' * y)
        statistic = NaN;
        return
    end
    slope = (level' * change) / denom;
    err = change - slope * level;
    df = numel(rows) - size(terms, 2) - 1;
    statistic = slope / sqrt((err' * err) / (df * denom));
end
