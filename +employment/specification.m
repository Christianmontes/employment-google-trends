function spec = specification(mode, repetitions)
%SPECIFICATION Resolve all choices that differ between paper and archive.
%   S = employment.specification("paper") uses Sections 3.1–3.5 of the
%   article. S = employment.specification("archive") reproduces the public
%   script settings for comparison, including the use of future outcomes
%   for bootstrap block selection. Never use that mode for live forecasting.
%   A positive REPETITIONS overrides both tree counts and bootstrap draws.
%
%   Example
%       disp(employment.specification("paper"))
%
%   See also run_study, employment.blockLength

    arguments
        mode (1,1) string {mustBeMember(mode, ["paper","archive"])} = "paper"
        repetitions (1,1) double {mustBeInteger, mustBeNonnegative} = 0
    end

    spec.Mode = mode;
    spec.Window = 48;
    spec.PredictorCount = 10;
    spec.SubsetSize = 3;
    spec.Draws = 800;
    spec.JobsTrees = 800;
    spec.ARCriterion = "BIC";
    spec.TrainingOnly = true;
    spec.OverlapAdjustment = true;

    if mode == "archive"
        spec.SubsetSize = 2;
        spec.JobsTrees = 8;
        spec.ARCriterion = "AIC";
        spec.TrainingOnly = false;
        spec.OverlapAdjustment = false;
    end
    if repetitions > 0
        spec.Draws = repetitions;
        spec.JobsTrees = repetitions;
    end
end
