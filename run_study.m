function results = run_study(options)
%RUN_STUDY Forecast US employment growth from searches and economic indicators.
%   RESULTS = run_study() runs eight specifications at h = 1, 3, 6, 9 and
%   12 months. First run employment.fetchData or supply a local DataFolder.
%   The default follows Borup and Schütte (2022). No files are written unless
%   OutputFolder is supplied. The caller's random stream is restored on exit.
%
%   Name-value options
%       DataFolder     Folder containing the four original files ("data").
%       OutputFolder   New output directory for CSVs (default in memory).
%       Target         Employment_growth, UNRATE, DUNRATE or a sector code.
%       Models         RF-Google, Bagging-Google, CSR-Google, RF-Macro,
%                      Bagging-Macro, CSR-Macro, RF-jobs and AR.
%       Horizons       Distinct positive horizons in months, up to 12.
%       Mode           "paper" or "archive" for historical comparisons.
%       Seed           Random seed for each model, default 7.
%       MaxOrigins     First N forecasts per horizon, default all.
%       Repetitions    Override trees and bootstrap draws, 0 uses the preset.
%       Verbose        Print progress, default true.
%
%   Outputs
%       Forecasts      Dated predictions, realized outcomes and diagnostics.
%       Scores         Out-of-sample R-squared, RMSFE, ratio and DM test.
%       VsJobs         RF-Google scored against RF-jobs when both are run.
%       Settings       Effective specification and sampling parameters.
%
%   Example
%       r = run_study(Models=["CSR-Google","CSR-Macro"], Horizons=[1 3]);
%       disp(r.Scores)
%
%   See also employment.fetchData, employment.compareTable1, employment.plotResults

    arguments
        options.DataFolder (1,1) string = "data"
        options.OutputFolder (1,1) string = ""
        options.Target (1,1) string = "Employment_growth"
        options.Models (1,:) string = ["RF-Google","Bagging-Google","CSR-Google", ...
            "RF-Macro","Bagging-Macro","CSR-Macro","RF-jobs","AR"]
        options.Horizons (1,:) double {mustBeInteger, mustBeInRange(options.Horizons,1,12)} = [1 3 6 9 12]
        options.Mode (1,1) string {mustBeMember(options.Mode, ["paper","archive"])} = "paper"
        options.Seed (1,1) double {mustBeInteger, mustBeInRange(options.Seed,0,4294967295)} = 7
        options.MaxOrigins (1,1) double {mustBePositive} = Inf
        options.Repetitions (1,1) double {mustBeInteger, mustBeNonnegative} = 0
        options.Verbose (1,1) logical = true
    end

    checkRequest(options)
    spec = employment.specification(options.Mode, options.Repetitions);
    if options.Mode == "archive" && any(startsWith(options.Models, "Bagging-"))
        warning("employment:ArchiveBagging", ...
            "Archive bagging uses held-out outcomes to select block length. For comparison only.")
    end
    data = employment.readData(options.DataFolder);
    if ~ismember(options.Target, string(data.Targets.Properties.VariableNames))
        error("employment:Target", "Unknown target %s. See docs/data.md for names.", options.Target)
    end

    % A separate stream per driver makes any model reproducible in isolation.
    previous = RandStream.getGlobalStream();
    restore = onCleanup(@() RandStream.setGlobalStream(previous));
    streams = cell(size(options.Models));
    for m = 1:numel(streams)
        streams{m} = RandStream('mt19937ar', 'Seed', options.Seed);
    end

    plans = cell(size(options.Horizons));
    for j = 1:numel(plans)
        plan = employment.windows(numel(data.Dates), options.Horizons(j), spec.Window);
        plans{j} = plan(1:min(height(plan), options.MaxOrigins), :);
    end
    info = prepareHistories(data, plans, options, spec);

    records = cell(numel(options.Models), numel(plans));
    scores = cell(size(records));
    againstJobs = cell(numel(plans), 1);
    for j = 1:numel(plans)
        h = options.Horizons(j);
        actual = employment.response(data.Targets.(options.Target), h, options.Target);
        paths = runHorizon(data, info, actual, plans{j}, h, streams, options, spec);
        for m = 1:numel(options.Models)
            path = paths{m};
            [summary, path.CSSED] = summarize(path, path.MeanForecast, "Rolling mean");
            records{m, j} = path;
            scores{m, j} = summary;
        end
        if all(ismember(["RF-Google","RF-jobs"], options.Models))
            google = paths{options.Models == "RF-Google"};
            jobs = paths{options.Models == "RF-jobs"};
            againstJobs{j} = summarize(google, jobs.Forecast, "RF-jobs");
        end
    end

    results.Forecasts = vertcat(records{:});
    results.Scores = vertcat(scores{:});
    results.VsJobs = table();
    if ~isempty(againstJobs{1})
        results.VsJobs = vertcat(againstJobs{:});
    end
    results.Settings = struct2table(spec);
    results.Settings.Seed = options.Seed;
    results.Settings.Target = options.Target;
    results.Settings.MaxOrigins = options.MaxOrigins;
    results.Settings.MATLAB = string(version);
    if options.OutputFolder ~= ""
        writeResults(results, options.OutputFolder)
    end
end

function checkRequest(opts)
%CHECKREQUEST Fail early on ambiguous model, horizon and output choices.

    valid = ["RF-Google","Bagging-Google","CSR-Google","RF-Macro", ...
        "Bagging-Macro","CSR-Macro","RF-jobs","AR"];
    if isempty(opts.Models) || any(~ismember(opts.Models, valid)) || ...
            numel(unique(opts.Models)) ~= numel(opts.Models)
        error("employment:Models", "Choose distinct model names from help run_study.")
    end
    if isempty(opts.Horizons) || numel(unique(opts.Horizons)) ~= numel(opts.Horizons)
        error("employment:Horizons", "Choose at least one horizon and omit duplicates.")
    end
    if isfinite(opts.MaxOrigins) && floor(opts.MaxOrigins) ~= opts.MaxOrigins
        error("employment:MaxOrigins", "MaxOrigins must be an integer or Inf.")
    end
    if opts.OutputFolder ~= "" && (isfolder(opts.OutputFolder) || isfile(opts.OutputFolder))
        error("employment:ExistingOutput", "Choose a new OutputFolder to preserve earlier runs.")
    end
end

function info = prepareHistories(data, plans, options, spec)
%PREPAREHISTORIES Reuse only quantities shared by horizons at the same origin.

    combined = vertcat(plans{:});
    origins = unique(combined.Origin)';
    n = numel(data.Dates);
    info.Google = cell(n, 1);
    info.Order = NaN(n, 1);
    info.AR = NaN(n, max(options.Horizons));
    includeGoogle = any(endsWith(options.Models, "-Google"));
    includeJobs = any(options.Models == "RF-jobs");
    includeAR = any(options.Models == "AR");
    if ~includeGoogle && ~includeJobs && ~includeAR
        return
    end
    columns = includeGoogle | (data.Terms == "jobs");
    info.JobsColumn = find(data.Terms(columns) == "jobs");
    series = data.Targets.(options.Target);

    for i = 1:numel(origins)
        t = origins(i);
        if includeGoogle || includeJobs
            info.Google{t} = employment.prepareGoogle(data.Google(1:t, columns));
        end
        if includeAR
            history = series(t-spec.Window+1:t);
            [path, info.Order(t)] = employment.arPath(history, size(info.AR, 2), spec.ARCriterion);
            info.AR(t, :) = path(:)';
        end
        if options.Verbose && (mod(i, 25) == 0 || i == numel(origins))
            fprintf("Prepared %d of %d origin histories.\n", i, numel(origins))
        end
    end
end

function paths = runHorizon(data, info, actual, plan, h, streams, options, spec)
%RUNHORIZON Share predictor selection across models for each panel and date.

    models = options.Models;
    paths = cell(size(models));
    for m = 1:numel(models)
        paths{m} = initializePath(data.Dates, plan, actual, models(m), h, options);
    end

    for i = 1:height(plan)
        t = plan.Origin(i);
        rows = plan.FirstTrain(i):plan.LastTrain(i);
        y = actual(rows);
        panels = struct();
        for m = 1:numel(models)
            name = models(m);
            if name == "AR"
                path = info.AR(t, 1:h);
                if options.Target == "UNRATE"
                    paths{m}.Forecast(i) = path(end);
                else
                    paths{m}.Forecast(i) = mean(path);
                end
                paths{m}.AROrder(i) = info.Order(t);
                continue
            end

            method = extractBefore(name, "-");
            panel = extractAfter(name, "-");
            if panel == "jobs"
                method = "jobs";
            end
            if ~isfield(panels, panel)
                panels.(panel) = targetPanel(panel, data, info, t, rows, y, spec);
            end
            design = panels.(panel);
            extended = zeros(0, 1);
            if method == "Bagging" && ~spec.TrainingOnly
                extended = actual(rows(1):t);
            end

            RandStream.setGlobalStream(streams{m})
            fit = employment.fitWindow(method, design.X, y, design.Next, h, spec, extended);
            paths{m}.Forecast(i) = fit.Value;
            paths{m}.BlockLength(i) = fit.BlockLength;
            paths{m}.Subsets(i) = fit.Subsets;
            paths{m}.Draws(i) = fit.Draws;
            paths{m}.Selected(i) = size(design.X, 2);
            paths{m}.Lambda(i) = design.Lambda;
            paths{m}.Refined(i) = design.Refined;
            paths{m}.Predictors(i) = design.Names;
        end
        if options.Verbose && (mod(i, 25) == 0 || i == height(plan))
            fprintf("h = %2d months, %d of %d forecasts per model.\n", h, i, height(plan))
        end
    end
    for m = 1:numel(models)
        paths{m}.Error = paths{m}.Actual - paths{m}.Forecast;
        paths{m}.MeanError = paths{m}.Actual - paths{m}.MeanForecast;
    end
end

function design = targetPanel(panel, data, info, t, rows, y, spec)
%TARGETPANEL Select on completed rows only, then slice the prediction row.

    switch panel
        case "Google"
            x = info.Google{t};
            names = data.Terms;
        case "Macro"
            x = data.Macro;
            names = data.MacroNames;
        case "jobs"
            x = info.Google{t}(:, info.JobsColumn);
            names = "jobs";
    end
    if panel == "jobs"
        index = 1;
        design.Lambda = NaN;
        design.Refined = false;
    else
        [index, design.Lambda, design.Refined] = employment.selectPredictors( ...
            x(rows, :), y, spec.PredictorCount, spec.Mode);
    end
    design.X = x(rows, index);
    design.Next = x(t, index);
    design.Names = "";
    if ~isempty(index)
        design.Names = join(names(index), " | ");
    end
end

function path = initializePath(dates, plan, actual, model, h, options)
%INITIALIZEPATH Allocate dated output rows and the matching rolling benchmark.

    n = height(plan);
    Model = repmat(model, n, 1);
    Horizon = repmat(h, n, 1);
    Mode = repmat(options.Mode, n, 1);
    Target = repmat(options.Target, n, 1);
    Origin = dates(plan.Origin);
    TargetDate = dates(plan.TargetEnd);
    Actual = actual(plan.Origin);
    Forecast = NaN(n, 1);
    MeanForecast = NaN(n, 1);
    for i = 1:n
        MeanForecast(i) = mean(actual(plan.FirstTrain(i):plan.LastTrain(i)));
    end
    Origin.Format = "yyyy-MM-dd";
    TargetDate.Format = "yyyy-MM-dd";
    path = table(Model, Horizon, Mode, Target, Origin, TargetDate, Actual, Forecast, MeanForecast);
    for name = ["Selected","Lambda","Draws","Subsets","BlockLength","AROrder"]
        path.(name) = NaN(n, 1);
    end
    path.Refined = false(n, 1);
    path.Predictors = strings(n, 1);
end

function [summary, cssed] = summarize(path, baseline, label)
%SUMMARIZE Score a dated series against an explicitly named competitor.

    [metrics, cssed] = employment.score(path.Actual, path.Forecast, baseline, ...
        path.Horizon(1), path.Mode(1));
    identifiers = path(1, ["Model","Horizon","Mode","Target"]);
    identifiers.Benchmark = label;
    summary = [identifiers, struct2table(metrics)];
end

function writeResults(results, folder)
%WRITERESULTS Save a run as tidy CSV files without replacing an earlier run.

    [ok, message, id] = mkdir(folder);
    if ~ok || strlength(id) > 0
        error("employment:Output", "Cannot create a new output folder. %s", message)
    end
    writetable(results.Forecasts, fullfile(folder, "forecasts.csv"))
    writetable(results.Scores, fullfile(folder, "scores.csv"))
    writetable(results.Settings, fullfile(folder, "settings.csv"))
    if ~isempty(results.VsJobs)
        writetable(results.VsJobs, fullfile(folder, "vs-jobs.csv"))
    end
end
