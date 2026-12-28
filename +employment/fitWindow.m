function fit = fitWindow(method, x, y, next, h, spec, archiveResponses)
%FITWINDOW Fit one targeted design and predict the current month's row.
%   FIT = employment.fitWindow(METHOD, X, Y, NEXT, H, SPEC) takes a numeric
%   training design, completed outcomes, a single prediction row and the
%   horizon. METHOD is "RF", "Bagging", "CSR" or "jobs". The last option
%   expects the single search term. FIT.Value is the point forecast.
%
%   For historical comparisons only, archive bagging requires the original
%   extended response vector as a seventh argument. The paper mode rejects
%   that argument to keep unseen outcomes out of the estimator.
%
%   Example
%       s = employment.specification("paper");
%       fit = employment.fitWindow("CSR", randn(48,5), randn(48,1), zeros(1,5), 3, s);
%
%   See also employment.selectPredictors, employment.specification

    arguments
        method (1,1) string {mustBeMember(method, ["RF","Bagging","CSR","jobs"])}
        x (:,:) double {mustBeFinite, mustBeReal}
        y (:,1) double {mustBeFinite, mustBeReal}
        next (1,:) double {mustBeFinite, mustBeReal}
        h (1,1) double {mustBeInteger, mustBePositive}
        spec (1,1) struct
        archiveResponses (:,1) double {mustBeFinite, mustBeReal} = zeros(0, 1)
    end

    if size(x, 1) ~= numel(y) || size(x, 2) ~= numel(next) || isempty(y)
        error("employment:Dimensions", "Training and prediction dimensions must agree.")
    end
    historical = method == "Bagging" && ~spec.TrainingOnly;
    if historical
        if numel(archiveResponses) ~= numel(y)+h || ~isequal(archiveResponses(1:end-h), y)
            error("employment:ArchiveWindow", "Expected training responses followed by h held-out rows.")
        end
    elseif ~isempty(archiveResponses)
        error("employment:FutureData", "This estimator accepts completed training responses only.")
    end

    fit = struct("Value", mean(y), "Draws", 0, "BlockLength", NaN, "Subsets", NaN);
    if isempty(x) || all(y == y(1))
        return
    end

    switch method
        case {"RF", "jobs"}
            fit.Draws = spec.Draws;
            if method == "jobs"
                if size(x, 2) ~= 1
                    error("employment:JobsTerm", "Pass a single column for the jobs benchmark.")
                end
                fit.Draws = spec.JobsTrees;
            end
            forest = TreeBagger(fit.Draws, x, y, Method="regression");
            fit.Value = predict(forest, next);
        case "CSR"
            [fit.Value, fit.Subsets] = employment.subsetForecast(x, y, next, spec.SubsetSize);
        case "Bagging"
            sample = y;
            if historical
                sample = archiveResponses;
            end
            fit.Draws = spec.Draws;
            fit.BlockLength = employment.blockLength(sample);
            bandwidth = (h-1) * spec.OverlapAdjustment;
            fit.Value = employment.baggedForecast(x, y, next, fit.BlockLength, bandwidth, fit.Draws);
    end
end
