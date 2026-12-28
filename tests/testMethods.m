function tests = testMethods
%TESTMETHODS Exercise estimators and scoring on deterministic small samples.

    tests = functiontests(localfunctions);
end

function setupOnce(testCase)
%SETUPONCE Make the repository root available during this test file only.

    root = fileparts(fileparts(mfilename("fullpath")));
    testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
end

function setup(testCase)
%SETUP Isolate the random draws in each test from the caller and other tests.

    prior = rng;
    addTeardown(testCase, @() rng(prior))
    rng(26, "twister")
end

function testPresets(testCase)
%TESTPRESETS Keep all historical choices explicit, including the jobs driver.

    a = employment.specification();
    b = employment.specification("archive");
    verifyTrue(testCase, a.TrainingOnly && a.OverlapAdjustment)
    verifyFalse(testCase, b.TrainingOnly || b.OverlapAdjustment)
    verifyEqual(testCase, [a.SubsetSize, a.JobsTrees, a.Draws], [3 800 800])
    verifyEqual(testCase, [b.SubsetSize, b.JobsTrees, b.Draws], [2 8 800])
    verifyEqual(testCase, [a.ARCriterion, b.ARCriterion], ["BIC","AIC"])
end

function testMonthlyAdjustment(testCase)
%TESTMONTHLYADJUSTMENT Check every calendar month and the constant-series case.

    raw = [rand(60, 3), ones(60, 1)];
    [x, method, lags] = employment.prepareGoogle(raw);
    for m = 1:12
        verifyEqual(testCase, mean(x(m:12:end, :)), zeros(1, 4), AbsTol=1e-12)
    end
    verifyEqual(testCase, method(end), "constant")
    verifyTrue(testCase, all(ismember(lags, 0:2)))
end

function testFixedSubsetSize(testCase)
%TESTFIXEDSUBSETSIZE Compare with four explicitly enumerated regressions.

    x = randn(48, 4);
    y = x * [1;2;-1;4] + randn(48, 1);
    next = [3 0 -2 1];
    f = zeros(4, 1);
    for j = 1:4
        keep = (1:4) ~= j;
        b = [ones(48, 1), x(:, keep)] \ y;
        f(j) = [1, next(keep)] * b;
    end
    [value, number] = employment.subsetForecast(x, y, next);
    verifyEqual(testCase, number, 4)
    verifyEqual(testCase, value, mean(f), AbsTol=1e-12)
    [~, pairs] = employment.subsetForecast(x, y, next, 2);
    verifyEqual(testCase, pairs, 6)
end

function testTargetingAndFallback(testCase)
%TESTTARGETINGANDFALLBACK Verify the elastic-net cap and intercept-only case.

    x = randn(48, 34);
    y = randn(48, 1);
    [idx, lambda] = employment.selectPredictors(x, y);
    verifyLessThanOrEqual(testCase, numel(idx), 10)
    verifyGreaterThanOrEqual(testCase, lambda, 0)
    none = employment.selectPredictors(ones(48, 2), y);
    verifyEmpty(testCase, none)
    fit = employment.fitWindow("CSR", x(:, []), y, zeros(1, 0), 1, employment.specification());
    verifyEqual(testCase, fit.Value, mean(y))
end

function testBootstrapBoundaries(testCase)
%TESTBOOTSTRAPBOUNDARIES Reject future outcomes and check the archive branch.

    x = randn(48, 5);
    y = cumsum(randn(48, 1));
    next = randn(1, 5);
    a = employment.specification("paper", 20);
    b = employment.specification("archive", 20);
    extended = [y; 500; 500; 500];
    verifyError(testCase, @() employment.fitWindow("Bagging", x, y, next, 3, a, extended), ...
        "employment:FutureData")
    verifyError(testCase, @() employment.fitWindow("Bagging", x, y, next, 3, b), ...
        "employment:ArchiveWindow")
    fit = employment.fitWindow("Bagging", x, y, next, 3, a);
    verifyEqual(testCase, fit.BlockLength, employment.blockLength(y))
    old = employment.fitWindow("Bagging", x, y, next, 3, b, extended);
    verifyEqual(testCase, old.BlockLength, employment.blockLength(extended))
    verifyEqual(testCase, employment.blockLength(ones(48, 1)), 1)
end

function testScoringAndLongRunVariance(testCase)
%TESTSCORINGANDLONGRUNVARIANCE Compute the Bartlett variance independently.

    actual = [0;1;2;3;4;5];
    prediction = [0;0;2;2;5;4];
    baseline = [0;2;0;0;5;3];
    d = (actual - baseline).^2 - (actual - prediction).^2;
    n = numel(d);
    centered = d - mean(d);
    kernel = max(0, 1 - abs((1:n)' - (1:n)) / 3);
    variance = (centered' * kernel * centered) / n;
    [m, gains] = employment.score(actual, prediction, baseline, 3);
    verifyEqual(testCase, m.DM, mean(d) / sqrt(variance / n), AbsTol=1e-12)
    verifyEqual(testCase, m.RMSFE, sqrt(4/6), AbsTol=1e-12)
    verifyEqual(testCase, m.R2Percent, 100 * (1-m.Ratio^2), AbsTol=1e-12)
    verifyEqual(testCase, gains, cumsum(d))
    raw = var(d) + 2 * (d(2:end)'*d(1:end-1) + d(3:end)'*d(1:end-2)) / n;
    old = employment.score(actual, prediction, baseline, 3, "archive");
    verifyEqual(testCase, old.DM, mean(d) / sqrt(raw / n), AbsTol=1e-12)
end

function testDegenerateScores(testCase)
%TESTDEGENERATESCORES Do not report spurious inference for a single forecast.

    m = employment.score(1, 1, 1, 1);
    verifyTrue(testCase, isnan(m.DM) && isnan(m.Ratio) && isnan(m.R2Percent))
    verifyError(testCase, @() employment.score([1;2], 0, [0;0], 1), "employment:Dimensions")
end
