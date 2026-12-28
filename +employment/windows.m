function plan = windows(n, h, width)
%WINDOWS Build a rolling calendar with only fully observed training outcomes.
%   PLAN = employment.windows(N, H, WIDTH) indexes N monthly observations.
%   Each row describes WIDTH training origins, a forecast origin and the
%   month in which its outcome is complete. At origin t the last eligible
%   training origin is t-H because its outcome ends exactly at t.
%
%   Example
%       plan = employment.windows(182, 3);
%       disp(plan(1,:))    % Train at 1:48, predict at 51, score at 54.
%
%   See also employment.response, run_study

    arguments
        n (1,1) double {mustBeInteger, mustBePositive}
        h (1,1) double {mustBeInteger, mustBePositive}
        width (1,1) double {mustBeInteger, mustBePositive} = 48
    end

    Origin = (width+h:n-h)';
    if isempty(Origin)
        error("employment:ShortSeries", ...
            "Need at least %d observations for this window and horizon.", width + 2*h)
    end
    LastTrain = Origin - h;
    FirstTrain = LastTrain - width + 1;
    TargetEnd = Origin + h;
    plan = table(FirstTrain, LastTrain, Origin, TargetEnd);
end
