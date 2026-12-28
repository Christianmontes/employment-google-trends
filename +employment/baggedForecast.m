function value = baggedForecast(x, y, next, width, lags, draws)
%BAGGEDFORECAST Average hard-threshold forecasts over circular block samples.
%   F = employment.baggedForecast(X, Y, NEXT, W, L, B) resamples aligned
%   rows of X and Y in circular blocks of width W. Each draw fits a joint
%   regression on predictors with absolute individual t statistics above
%   2.58. L is the Newey–West bandwidth (h-1 in the paper). B defaults to
%   800. NEXT is a single targeted row and is never resampled.
%
%   Example
%       y = randn(48, 1);
%       w = employment.blockLength(y);
%       f = employment.baggedForecast(randn(48, 5), y, zeros(1, 5), w, 2, 20);
%
%   See also employment.blockLength, employment.subsetForecast

    arguments
        x (:,:) double {mustBeFinite, mustBeReal}
        y (:,1) double {mustBeFinite, mustBeReal}
        next (1,:) double {mustBeFinite, mustBeReal}
        width (1,1) double {mustBePositive, mustBeInteger}
        lags (1,1) double {mustBeNonnegative, mustBeInteger}
        draws (1,1) double {mustBePositive, mustBeInteger} = 800
    end

    n = numel(y);
    if n ~= size(x, 1) || size(x, 2) ~= numel(next) || lags >= n || width > n
        error("employment:Dimensions", "Check the design, block width and HAC bandwidth.")
    end

    % Each column of starts consumes the same draws as one bootstrap sample.
    starts = floor(n * rand(ceil(n / width), draws));
    predictions = zeros(draws, 1);
    for b = 1:draws
        block = (0:width-1)' + starts(:, b)';
        rows = mod(block(1:n), n) + 1;
        sample = x(rows, :);
        outcomes = y(rows(:));
        t = slopeStatistics(sample, outcomes, lags);
        [sorted, order] = sort(t, "descend");
        keep = order(abs(sorted) > 2.58);
        predictions(b) = olsPrediction(sample(:, keep), outcomes, next(keep));
    end
    value = mean(predictions);
end

function t = slopeStatistics(x, y, lags)
%SLOPESTATISTICS Compute all univariate slope t statistics in one pass.
%   Centering removes the intercept. The slope's sum-of-squares denominator
%   cancels in its t statistic. The score products use Bartlett weights.

    z = x - mean(x, 1);
    centered = y - mean(y);
    numerator = centered' * z;
    scale = sum(z.^2, 1);
    usable = scale > 0;
    slope = zeros(size(scale));
    slope(usable) = numerator(usable) ./ scale(usable);
    scores = z .* (centered - z .* slope);
    variance = sum(scores.^2, 1);

    for j = 1:lags
        weight = 1 - j / (lags + 1);
        cross = sum(scores(1+j:end, :) .* scores(1:end-j, :), 1);
        variance = variance + 2 * weight * cross;
    end
    t = zeros(size(scale));
    valid = usable & variance > 0;
    t(valid) = numerator(valid) ./ sqrt(variance(valid));
end
