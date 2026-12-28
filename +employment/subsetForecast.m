function [value, number] = subsetForecast(x, y, next, k)
%SUBSETFORECAST Average predictions from every fixed-size subset regression.
%   F = employment.subsetForecast(X, Y, NEXT, K) fits a constant and K
%   slopes for each subset of the targeted columns in X. NEXT is one row.
%   If fewer than K columns survive selection, all available columns enter.
%   With no selected predictors, the forecast is the sample mean.
%   [F, NUMBER] also returns the number of regressions averaged.
%
%   Example
%       [f, n] = employment.subsetForecast(randn(48, 10), randn(48, 1), zeros(1, 10));
%       % n = nchoosek(10, 3) = 120
%
%   See also employment.selectPredictors, employment.baggedForecast

    arguments
        x (:,:) double {mustBeFinite, mustBeReal}
        y (:,1) double {mustBeFinite, mustBeReal}
        next (1,:) double {mustBeFinite, mustBeReal}
        k (1,1) double {mustBeInteger, mustBePositive} = 3
    end
    if size(x, 1) ~= numel(y) || size(x, 2) ~= numel(next) || isempty(y)
        error("employment:Dimensions", "Check the sizes of X, Y and the prediction row.")
    end
    p = size(x, 2);
    if p == 0
        value = mean(y);
        number = 1;
        return
    end

    % Enumerate the required size directly. Other subset sizes get no weight.
    subsets = nchoosek(1:p, min(k, p));
    number = size(subsets, 1);
    forecasts = zeros(number, 1);
    for i = 1:number
        columns = subsets(i, :);
        forecasts(i) = olsPrediction(x(:, columns), y, next(columns));
    end
    value = mean(forecasts);
end
