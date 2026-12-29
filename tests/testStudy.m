function tests = testStudy
%TESTSTUDY Exercise the full workflow when the four public files are present.
%   Use the default data folder or set EMPLOYMENT_DATA to a local copy.
%   These tests never download files or modify any source workbook.

    tests = functiontests(localfunctions);
end

function setupOnce(testCase)
%SETUPONCE Resolve data from the project root and skip data tests if absent.

    root = fileparts(fileparts(mfilename("fullpath")));
    testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
    folder = string(getenv("EMPLOYMENT_DATA"));
    if folder == ""
        folder = fullfile(root, "data");
    end
    assumeTrue(testCase, isfile(fullfile(folder, "Employment_growth.xlsx")), ...
        "Run employment.fetchData before the integration tests.")
    testCase.TestData.Folder = folder;
end

function testInputDimensions(testCase)
%TESTINPUTDIMENSIONS Verify alignment of dates and named columns.

    d = employment.readData(testCase.TestData.Folder);
    verifySize(testCase, d.Google, [181 172])
    verifySize(testCase, d.Macro, [181 135])
    verifySize(testCase, d.Targets, [182 16])
    verifyEqual(testCase, d.Dates([1 end]), [datetime(2004,1,1); datetime(2019,2,1)])
    verifyEqual(testCase, d.Terms(1), "jobs")
end

function testReproducibleOutputs(testCase)
%TESTREPRODUCIBLEOUTPUTS A model has the same seed alone or inside the suite.

    context = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
    out = fullfile(context.Folder, "small");
    folder = testCase.TestData.Folder;
    starting = rng;
    r = run_study(DataFolder=folder, OutputFolder=out, Horizons=[1 3], ...
        MaxOrigins=2, Repetitions=6, Verbose=false);
    verifyEqual(testCase, rng, starting)
    verifySize(testCase, r.Scores, [16 11])
    verifyEqual(testCase, height(r.Forecasts), 32)
    verifyEqual(testCase, height(r.VsJobs), 2)

    % On the same dates the rolling-mean denominator cancels. Panel B
    % must therefore agree with the two unrounded Panel A forest scores.
    google = r.Scores(r.Scores.Model == "RF-Google", :);
    jobs = r.Scores(r.Scores.Model == "RF-jobs", :);
    verifyEqual(testCase, google.Horizon, r.VsJobs.Horizon)
    verifyEqual(testCase, jobs.Horizon, r.VsJobs.Horizon)
    verifyEqual(testCase, google.BenchmarkRMSFE, jobs.BenchmarkRMSFE)
    implied = sqrt((100 - google.R2Percent) ./ (100 - jobs.R2Percent));
    verifyEqual(testCase, r.VsJobs.Ratio, implied, AbsTol=1e-12)

    verifyTrue(testCase, all(isfinite(r.Forecasts.Forecast)))
    verifyEqual(testCase, r.Forecasts.Origin(1), datetime(2008,1,1))
    verifyEqual(testCase, r.Forecasts.TargetDate(1), datetime(2008,2,1))
    for file = ["forecasts.csv","scores.csv","settings.csv","vs-jobs.csv"]
        verifyTrue(testCase, isfile(fullfile(out, file)))
    end
    single = run_study(DataFolder=folder, Models="RF-Google", Horizons=[1 3], ...
        MaxOrigins=2, Repetitions=6, Verbose=false);
    mask = r.Forecasts.Model == "RF-Google";
    verifyEqual(testCase, r.Forecasts.Forecast(mask), single.Forecasts.Forecast, AbsTol=1e-12)
end

function testARForecastMonth(testCase)
%TESTARFORECASTMONTH The March 2008 forecast uses growth through March.
%   Its three monthly predictions cover April, May and June. The dates
%   below are independent of the rolling-window and response helpers.

    folder = testCase.TestData.Folder;
    d = employment.readData(folder);
    growth = d.Targets.Employment_growth;
    history = growth(d.Dates >= datetime(2004,4,1) & d.Dates <= datetime(2008,3,1));
    realized = growth(d.Dates >= datetime(2008,4,1) & d.Dates <= datetime(2008,6,1));
    verifyNumElements(testCase, history, 48)
    verifyNumElements(testCase, realized, 3)

    modes = ["paper","archive"];
    criteria = ["BIC","AIC"];
    for k = 1:numel(modes)
        r = run_study(DataFolder=folder, Models="AR", Horizons=3, ...
            Mode=modes(k), MaxOrigins=1, Verbose=false);
        [months, order] = employment.arPath(history, 3, criteria(k));
        f = r.Forecasts;
        verifyEqual(testCase, f.Origin, datetime(2008,3,1))
        verifyEqual(testCase, f.TargetDate, datetime(2008,6,1))
        verifyEqual(testCase, f.Actual, mean(realized), AbsTol=1e-12)
        verifyEqual(testCase, f.Forecast, mean(months), AbsTol=1e-10)
        verifyEqual(testCase, f.AROrder, order)
    end
end

function testAlternativeLevel(testCase)
%TESTALTERNATIVELEVEL Verify that the UNRATE outcome is the end-of-window level.

    folder = testCase.TestData.Folder;
    d = employment.readData(folder);
    r = run_study(DataFolder=folder, Target="UNRATE", Models="RF-Google", ...
        Horizons=6, MaxOrigins=1, Repetitions=5, Verbose=false);
    verifyEqual(testCase, r.Forecasts.Actual, d.Targets.UNRATE(60))
    verifyEqual(testCase, r.Forecasts.MeanForecast, mean(d.Targets.UNRATE(7:54)), AbsTol=1e-12)
end

function testGridRefinement(testCase)
%TESTGRIDREFINEMENT The paper asks for ten slopes even when a grid skips ten.

    d = employment.readData(testCase.TestData.Folder);
    x = employment.prepareGoogle(d.Google(1:49, :));
    y = d.Targets.Employment_growth(2:49);
    [paper, lambda, refined] = employment.selectPredictors(x(1:48, :), y);
    [historical, grid] = employment.selectPredictors(x(1:48, :), y, 10, "archive");
    verifyEqual(testCase, numel(paper), 10)
    verifyLessThanOrEqual(testCase, numel(historical), 10)
    verifyEqual(testCase, refined, numel(historical) < 10)
    verifyLessThanOrEqual(testCase, lambda, grid)
end

function testEveryIndustry(testCase)
%TESTEVERYINDUSTRY Fit a small forest at each of the 60 industry-horizon pairs.

    targets = ["USGOOD","USCONS","USFIRE","MANEMP","DMANEMP","NDMANEMP", ...
        "SRVPRD","USTPU","USWTRADE","CES1021000001","USTRADE","USGOVT"];
    folder = testCase.TestData.Folder;
    for target = targets
        r = run_study(DataFolder=folder, Target=target, Models="RF-Google", ...
            MaxOrigins=1, Repetitions=3, Verbose=false);
        verifyEqual(testCase, r.Scores.Horizon, [1;3;6;9;12])
        verifyTrue(testCase, all(isfinite(r.Forecasts.Forecast)))
        verifyError(testCase, @() employment.compareTable5(r), "employment:Table5Sample")
    end
end
