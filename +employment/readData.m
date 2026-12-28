function data = readData(folder)
%READDATA Read and align the four monthly files in the replication archive.
%   DATA = employment.readData("data") loads all 182 target months and
%   181 forecast-origin months. DATA.Targets is a table with one column per
%   outcome. DATA.Google and DATA.Macro retain the original predictor order.
%   The last outcome month needs no predictors because h is at least one.
%
%   Example
%       d = employment.readData("data");
%       disp(d.Targets.Properties.VariableNames)
%
%   See also employment.fetchData, run_study

    arguments
        folder (1,1) string = "data"
    end

    main = readSheet(folder, "Employment_growth.xlsx", "Employment_growth", "A1:B183");
    other = readSheet(folder, "Alternative_target_variables.xlsx", "Emp_rel", "A1:P183");
    macro = readSheet(folder, "MacroandSurvey.xlsx", "current", "A1:EF182");
    csv = fullfile(folder, "Google_trends.csv");
    requireFile(csv)
    opts = detectImportOptions(csv, VariableNamingRule="preserve");
    opts = setvartype(opts, 1, "string");
    google = readtable(csv, opts);

    % Excel saved the month number as the day of January in the macro file.
    % Accept exactly that encoding or a conventional first-of-month sequence.
    dates = datetime(2004, 1, 1) + calmonths((0:181)');
    origins = dates(1:end-1);
    checkDates(main{:, 1}, dates, "Employment")
    checkDates(other{:, 1}, dates, "Alternative targets")
    checkDates(datetime(google{:, 1}, InputFormat="dd-MM-yyyy"), origins, "Google")
    macroDates = macro{:, 1};
    if isequal(macroDates, datetime(year(origins), 1, month(origins)))
        macroDates = datetime(year(macroDates), day(macroDates), 1);
    end
    checkDates(macroDates, origins, "Macro")

    data.Dates = dates;
    data.Targets = [main(:, 2), other(:, 2:end)];
    data.Google = google{:, 2:end};
    data.Terms = string(google.Properties.VariableNames(2:end));
    data.Macro = macro{:, 2:end};
    data.MacroNames = string(macro.Properties.VariableNames(2:end));

    validateattributes(data.Targets{:,:}, {'double'}, {'size', [182 16], 'finite'})
    validateattributes(data.Google, {'double'}, {'size', [181 172], 'finite', 'nonnegative'})
    validateattributes(data.Macro, {'double'}, {'size', [181 135], 'finite'})
    if nnz(data.Terms == "jobs") ~= 1
        error("employment:JobsTerm", "Expected one Google series named 'jobs'.")
    end
end

function tbl = readSheet(folder, name, sheet, range)
%READSHEET Select the data rectangle, ignoring formatted empty rows and tabs.

    file = fullfile(folder, name);
    requireFile(file)
    tbl = readtable(file, Sheet=sheet, Range=range, VariableNamingRule="preserve", ...
        ReadVariableNames=true, UseExcel=false);
end

function requireFile(file)
%REQUIREFILE Point users to the data download before MATLAB tries to import.

    if ~isfile(file)
        error("employment:MissingFile", ...
            "Missing %s. Run employment.fetchData or supply DataFolder.", file)
    end
end

function checkDates(actual, expected, label)
%CHECKDATES Reject gaps, permutations and duplicate months before estimation.

    if ~isequal(actual, expected)
        error("employment:Calendar", "%s dates do not match the monthly study calendar.", label)
    end
end
