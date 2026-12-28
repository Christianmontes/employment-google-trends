% Employment growth forecasts with Google Trends
%
% Data and design
%   fetchData        - Download and verify the four public data files.
%   readData         - Read the monthly panels and validate their calendars.
%   specification    - Resolve the paper and archive settings.
%   windows          - Construct admissible forecast and training origins.
%   response         - Align growth averages or end-of-period levels.
%   prepareGoogle    - Transform and seasonally adjust search histories.
%   selectPredictors - Target columns on an elastic-net path.
%
% Estimation
%   fitWindow        - Estimate a single targeted design.
%   subsetForecast   - Average fixed-size subset regressions.
%   blockLength      - Choose a circular bootstrap block length.
%   baggedForecast   - Average hard-threshold regression forecasts.
%   arPath           - Fit and iterate an autoregression.
%
% Evaluation
%   score            - Compute loss, relative accuracy, DM and CSSED.
%   compareTable1    - Match reruns to published national scores.
%   compareTable5    - Match Google forest reruns to industry scores.
%   plotResults      - Contrast predictor panels by method and horizon.
%
% From the repository root, use help run_study for the complete experiment.
