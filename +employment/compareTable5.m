function comparison = compareTable5(results)
%COMPARETABLE5 Match industry forest forecasts to Table 5 of the article.
%   C = employment.compareTable5(R) takes results from run_study for one or
%   more industry targets. R.Scores must contain complete evaluation periods
%   for RF-Google relative to the rolling mean. Values and gaps are measured
%   in percentage points of out-of-sample R-squared.
%
%   Example
%       r = run_study(Target="MANEMP", Models="RF-Google", Horizons=1);
%       disp(employment.compareTable5(r))
%
%   See also employment.compareTable1, run_study

    arguments
        results (1,1) struct
    end

    % Borup and Schütte (2022), Table 5, p. 198. Preserve article order.
    targets = ["USGOOD","USCONS","USFIRE","MANEMP","DMANEMP","NDMANEMP", ...
        "SRVPRD","USTPU","USWTRADE","CES1021000001","USTRADE","USGOVT"];
    industries = ["Goods"; "Construction"; "Financial"; "Manufacturing"; ...
        "Durable goods"; "Nondurable goods"; "Service"; ...
        "Trade, transportation and utilities"; "Wholesale trade"; "Mining"; ...
        "Retail trade"; "Government"];
    horizons = [1 3 6 9 12];
    printed = [
        70.60  65.38  55.00  59.15  63.71
        61.66  69.00  68.07  71.11  75.38
        67.42  71.71  59.58  56.76  60.68
        65.30  56.14  43.57  50.74  51.24
        64.38  57.07  44.54  49.22  50.95
        48.18  41.06  38.61  48.72  47.02
        58.92  63.21  61.23  69.33  69.13
        56.73  60.53  64.55  70.90  62.31
        69.84  68.56  65.92  69.92  75.88
        45.40  35.43  19.30   8.13   3.63
        36.08  49.45  54.69  60.76  44.28
       -10.46 -11.68   5.16  25.31  20.65
    ];

    scores = results.Scores;
    [knownTarget, row] = ismember(scores.Target, targets);
    [knownHorizon, column] = ismember(scores.Horizon, horizons);
    valid = knownTarget & knownHorizon & scores.Model == "RF-Google" ...
        & scores.Benchmark == "Rolling mean" & scores.N == 135 - 2 * scores.Horizon;
    if isempty(scores) || ~all(valid)
        error("employment:Table5Sample", ...
            "Table 5 requires complete industry samples with RF-Google at published horizons.")
    end

    comparison = scores(:, ["Target","Horizon","Mode","N"]);
    comparison.Industry = industries(row);
    comparison.Paper = printed(sub2ind(size(printed), row, column));
    comparison.Rerun = scores.R2Percent;
    comparison.Gap = comparison.Rerun - comparison.Paper;
    comparison.Match = round(comparison.Rerun, 2) == comparison.Paper;
end
