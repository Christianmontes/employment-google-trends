function comparison = compareTable1(results)
%COMPARETABLE1 Join complete national forecast scores to the article by name.
%   C = employment.compareTable1(RESULTS) compares the R-squared percentages
%   in Panel A and RMSFE ratios in Panel B with the printed Table 1 values.
%   Gap is rerun minus paper, in percentage points for A and ratio units for B.
%   A subset of models or paper horizons is allowed. A shortened evaluation
%   period or alternative target is rejected to avoid misleading comparisons.
%
%   Example
%       r = run_study(Models="CSR-Google", Horizons=3);
%       disp(employment.compareTable1(r))
%
%   See also run_study, employment.score

    arguments
        results (1,1) struct
    end

    % Borup and Schütte (2022), Table 1, p. 192. Columns are forecast horizons.
    horizons = [1 3 6 9 12];
    models = ["RF-Google","Bagging-Google","CSR-Google","RF-Macro", ...
        "Bagging-Macro","CSR-Macro","RF-jobs","AR"];
    panelA = [
        28.72  48.01   49.20   57.82    62.36
        17.07  38.92   41.70   46.22    40.67
        26.64  46.55   46.15   51.39    50.09
        20.01  38.92   28.66   17.92   -10.99
        18.23  39.21   39.13  -18.21   -63.97
        23.07  33.02   28.20   -9.99   -67.23
         3.84  10.72   12.96    2.38     3.09
        17.16   9.40  -12.44  -67.41  -108.13
    ];
    panelB = [0.858 0.791 0.781 0.660 0.615];

    scores = results.Scores;
    if ~isempty(results.VsJobs)
        scores = [scores; results.VsJobs];
    end
    [knownModel, row] = ismember(scores.Model, models);
    [knownHorizon, column] = ismember(scores.Horizon, horizons);
    vsJobs = scores.Benchmark == "RF-jobs";
    valid = knownModel & knownHorizon & scores.Target == "Employment_growth" ...
        & scores.N == 135 - 2 * scores.Horizon ...
        & (scores.Benchmark == "Rolling mean" | (vsJobs & scores.Model == "RF-Google"));
    if isempty(scores) || ~all(valid)
        error("employment:Table1Sample", ...
            "Table 1 requires complete national samples at the published horizons.")
    end

    comparison = scores(:, ["Model","Horizon","Mode","Benchmark","N"]);
    comparison.Panel = repmat("A", height(scores), 1);
    comparison.Panel(vsJobs) = "B";
    comparison.Paper = panelA(sub2ind(size(panelA), row, column));
    comparison.Paper(vsJobs) = panelB(column(vsJobs));
    comparison.Rerun = scores.R2Percent;
    comparison.Rerun(vsJobs) = scores.Ratio(vsJobs);
    comparison.Gap = comparison.Rerun - comparison.Paper;
    comparison.Match = round(comparison.Rerun, 2) == comparison.Paper;
    comparison.Match(vsJobs) = round(comparison.Rerun(vsJobs), 3) == comparison.Paper(vsJobs);
end
