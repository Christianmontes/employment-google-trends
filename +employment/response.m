function values = response(series, h, target)
%RESPONSE Align an h-month outcome with the month the forecast was made.
%   V = employment.response(Y, H) returns a column of length numel(Y)-H.
%   V(t) is mean(Y(t+1:t+H)). Pass "UNRATE" as TARGET for the unemployment
%   rate in levels, where the outcome is Y(t+H). Growth rates in the files
%   are already transformed. No additional log or annualization is applied.
%
%   Example
%       employment.response((1:5)', 2)   % [2.5; 3.5; 4.5]
%
%   See also employment.windows

    arguments
        series (:,1) double {mustBeReal, mustBeFinite}
        h (1,1) double {mustBeInteger, mustBePositive}
        target (1,1) string = "Employment_growth"
    end

    if h >= numel(series)
        error("employment:Horizon", "The horizon must be shorter than the series.")
    end
    if target == "UNRATE"
        values = series(h+1:end);
    else
        rolling = movmean(series(2:end), [h-1, 0]);
        values = rolling(h:end);
    end
end
