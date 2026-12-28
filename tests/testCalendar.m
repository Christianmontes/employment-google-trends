function tests = testCalendar
%TESTCALENDAR Check horizon alignment, window counts and data boundaries.

    tests = functiontests(localfunctions);
end

function setupOnce(testCase)
%SETUPONCE Make the repository root available during this test file only.

    root = fileparts(fileparts(mfilename("fullpath")));
    testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
end

function testCountsAndBoundaries(testCase)
%TESTCOUNTSANDBOUNDARIES Match the 182 target months and 48 training pairs.

    horizons = [1 3 6 9 12];
    expected = [133 129 123 117 111];
    for j = 1:numel(horizons)
        h = horizons(j);
        p = employment.windows(182, h);
        verifyEqual(testCase, height(p), expected(j))
        verifyEqual(testCase, p.FirstTrain(1), 1)
        verifyEqual(testCase, p.LastTrain - p.FirstTrain + 1, repmat(48, height(p), 1))
        verifyEqual(testCase, p.LastTrain + h, p.Origin)
        verifyEqual(testCase, p.Origin + h, p.TargetEnd)
        verifyEqual(testCase, p.TargetEnd(end), 182)
    end
end

function testLevelAndAverage(testCase)
%TESTLEVELANDAVERAGE Distinguish the unemployment rate from growth outcomes.

    y = [30; 1; 8; 3; 7; 2];
    verifyEqual(testCase, employment.response(y, 3), [4;6;4], AbsTol=1e-14)
    verifyEqual(testCase, employment.response(y, 3, "UNRATE"), [3;7;2])
    verifyEqual(testCase, employment.response(y, 1, "DUNRATE"), y(2:end))
end

function testFutureOutcomesDoNotEnterTraining(testCase)
%TESTFUTUREOUTCOMESDONOTENTERTRAINING Shock every month after the first origin.

    h = 12;
    p = employment.windows(182, h);
    t = p.Origin(1);
    raw = sin((1:182)' / 9);
    first = employment.response(raw, h);
    raw(t+1:end) = raw(t+1:end) + 1e4;
    second = employment.response(raw, h);
    rows = p.FirstTrain(1):p.LastTrain(1);
    verifyEqual(testCase, first(rows), second(rows))
    verifyNotEqual(testCase, first(t), second(t))
end

function testEmptyWindowsFailClearly(testCase)
%TESTEMPTYWINDOWSFAILCLEARLY Reject a calendar without a forecastable outcome.

    verifyError(testCase, @() employment.windows(71, 12), "employment:ShortSeries")
    verifyError(testCase, @() employment.response(ones(3,1), 3), "employment:Horizon")
end

function testInvalidRequestsFailBeforeLoadingData(testCase)
%TESTINVALIDREQUESTSFAILBEFORELOADINGDATA Guard costly runs against typos.

    verifyError(testCase, @() run_study(Models="Lasso"), "employment:Models")
    verifyError(testCase, @() run_study(Horizons=[1 1]), "employment:Horizons")
    verifyError(testCase, @() run_study(MaxOrigins=1.5), "employment:MaxOrigins")
    verifyError(testCase, @() run_study(OutputFolder=pwd), "employment:ExistingOutput")
end
