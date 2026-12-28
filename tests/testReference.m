function tests = testReference
%TESTREFERENCE Keep units and matching keys for both panels of Table 1.

    tests = functiontests(localfunctions);
end

function setupOnce(testCase)
%SETUPONCE Make the repository root available during this test file only.

    root = fileparts(fileparts(mfilename("fullpath")));
    testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
end

function testShuffledRows(testCase)
%TESTSHUFFLEDROWS Match by name and horizon, regardless of output order.

    scores = referenceExample();
    result.Scores = scores(1:2, :);
    result.VsJobs = scores(3, :);
    c = employment.compareTable1(result);
    verifyEqual(testCase, c.Panel, ["A";"A";"B"])
    verifyEqual(testCase, c.Paper, [-67.23; 48.01; 0.791])
    verifyEqual(testCase, c.Match, [true; false; true])
    verifyEqual(testCase, c.Gap, [0; 1; -0.0004], AbsTol=1e-12)
end

function testShortRunsFail(testCase)
%TESTSHORTRUNSFAIL Prevent comparisons of smoke tests against full samples.

    scores = referenceExample();
    result.Scores = scores(1, :);
    result.VsJobs = table();
    result.Scores.N = 1;
    verifyError(testCase, @() employment.compareTable1(result), "employment:Table1Sample")
    result.Scores = scores(1, :);
    result.Scores.Target = "UNRATE";
    verifyError(testCase, @() employment.compareTable1(result), "employment:Table1Sample")
end

function scores = referenceExample()
%REFERENCEEXAMPLE Construct labeled rows with known published comparators.

    Model = ["CSR-Macro";"RF-Google";"RF-Google"];
    Horizon = [12;3;3];
    Mode = repmat("paper", 3, 1);
    Target = repmat("Employment_growth", 3, 1);
    Benchmark = ["Rolling mean";"Rolling mean";"RF-jobs"];
    N = [111;129;129];
    R2Percent = [-67.23;49.01;NaN];
    Ratio = [NaN;NaN;0.7906];
    scores = table(Model, Horizon, Mode, Target, Benchmark, N, R2Percent, Ratio);
end

function testIndustries(testCase)
%TESTINDUSTRIES Use the target code, including for negative published scores.

    result.Scores = referenceExample();
    result.Scores.Model(:) = "RF-Google";
    result.Scores.Benchmark(:) = "Rolling mean";
    result.Scores.Target = ["MANEMP";"USGOVT";"CES1021000001"];
    reference = employment.compareTable5(result);
    verifyEqual(testCase, reference.Paper, [51.24;-11.68;35.43])
    verifyEqual(testCase, reference.Industry, ["Manufacturing";"Government";"Mining"])
    result.Scores.Target(1) = "UNRATE";
    verifyError(testCase, @() employment.compareTable5(result), "employment:Table5Sample")
end
