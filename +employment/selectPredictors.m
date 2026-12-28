function [indices, lambda, refined] = selectPredictors(x, y, count, mode)
%SELECTPREDICTORS Target a panel using a training-sample elastic net.
%   IDX = employment.selectPredictors(X, Y) aims for ten nonzero slopes,
%   excluding the intercept. If MATLAB's penalty path skips ten, the paper
%   mode refines the interval. Use MODE="archive" as the fourth argument to
%   keep the first grid point with at most COUNT nonzero slopes.
%
%   [IDX, LAMBDA, REFINED] also reports the penalty and whether a finer
%   search was needed. A constant response or design gives an empty set.
%
%   Example
%       [idx, lambda] = employment.selectPredictors(randn(48, 30), randn(48, 1));
%
%   See also employment.prepareGoogle, employment.subsetForecast

    arguments
        x (:,:) double {mustBeFinite, mustBeReal}
        y (:,1) double {mustBeFinite, mustBeReal}
        count (1,1) double {mustBeInteger, mustBePositive} = 10
        mode (1,1) string {mustBeMember(mode, ["paper","archive"])} = "paper"
    end

    if size(x, 1) ~= numel(y) || isempty(y)
        error("employment:Dimensions", "Training predictors and outcomes must align.")
    end
    refined = false;
    if isempty(x) || all(y == y(1)) || all(all(x == x(1, :)))
        indices = zeros(1, 0);
        lambda = NaN;
        return
    end

    [coeff, info] = lasso(x, y, Alpha=0.5);
    index = find(info.DF <= count, 1);
    if isempty(index)
        error("employment:Selection", "The elastic-net path never reached the requested limit.")
    end
    indices = find(coeff(:, index) ~= 0)';
    lambda = info.Lambda(index);
    if mode == "archive" || numel(indices) == count
        return
    end

    % Refine a skipped size, without changing any exact grid selection.
    % Independent fits at tight tolerance can place the transition just
    % outside the original interval. Retry the full path in that case.
    refined = true;
    lower = 0;
    if index > 1
        lower = info.Lambda(index-1);
    end
    bounds = [lower, lambda; 0, info.Lambda(end)];
    for j = 1:size(bounds, 1)
        [indices, lambda] = refine(x, y, count, bounds(j, :), indices, lambda);
        if numel(indices) == count
            return
        end
    end

    % Tied entries can skip a size even on a fine path. Do not select
    % arbitrarily among tied variables or pad the set with zero slopes.
    warning("employment:TargetCount", ...
        "The penalty search found %d of %d requested predictors.", numel(indices), count)
end

function [best, penalty] = refine(x, y, count, bounds, best, penalty)
%REFINE Bisect a penalty interval, retaining the largest admissible support.

    for step = 1:32
        trial = mean(bounds);
        slopes = lasso(x, y, Alpha=0.5, Lambda=trial, RelTol=1e-8, MaxIter=1e5);
        active = find(slopes ~= 0)';
        if numel(active) > count
            bounds(1) = trial;
        else
            bounds(2) = trial;
            if numel(active) >= numel(best)
                best = active;
                penalty = trial;
            end
            if numel(best) == count
                return
            end
        end
    end
end
