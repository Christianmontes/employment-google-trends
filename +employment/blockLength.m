function width = blockLength(y)
%BLOCKLENGTH Estimate the circular bootstrap block length for a series.
%   W = employment.blockLength(Y) implements the Politis–White flat-top
%   rule used in the replication bundle. Y must contain only the responses
%   known at the forecast origin for a real-time simulation. W is rounded
%   to a whole row and bounded between one and the sample-dependent cap.
%
%   Example
%       w = employment.blockLength(randn(48, 1));
%
%   See also employment.baggedForecast

    arguments
        y (:,1) double {mustBeFinite, mustBeReal}
    end

    n = numel(y);
    if n < 20
        error("employment:BlockSample", "At least 20 responses are needed for block selection.")
    end
    if all(y == y(1))
        width = 1;
        return
    end

    % Search for five consecutive small correlations on a common sample.
    upper = ceil(sqrt(n)) + 5;
    corr = corrcoef(y((upper+1:n)' - (0:upper)));
    rho = abs(corr(2:end, 1));
    cutoff = 2 * sqrt(log10(n) / n);
    quiet = conv(double(rho < cutoff), ones(5, 1), "valid");
    first = find(quiet == 5, 1);
    if isempty(first)
        first = find(rho > cutoff, 1, "last");
    end
    if isempty(first)
        width = 1;
        return
    end

    % Symmetry allows positive lags to enter with twice their weight.
    m = min(2 * first, upper);
    covariance = cov(y((m+1:n)' - (0:m)));
    lags = (1:m)';
    weights = min(1, 2 * (1 - lags / m));
    weighted = weights .* covariance(2:end, 1);
    spectrum = covariance(1, 1) + 2 * sum(weighted);
    moment = 2 * sum(lags .* weighted);
    cap = ceil(min(3 * sqrt(n), n / 3));

    if spectrum == 0
        width = 1 + (cap - 1) * (moment ~= 0);
    else
        optimal = (1.5 * n * (moment / spectrum)^2)^(1/3);
        width = max(1, round(min(optimal, cap)));
    end
end
