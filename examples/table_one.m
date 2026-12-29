%% Forecast national employment growth at five horizons
% Run employment.fetchData once from the repository root. Use a new folder
% for each full experiment. The eight models produce 4,904 dated forecasts.

folder = fullfile("runs", "table-one");
study = run_study(OutputFolder=folder);

%% How much do the search terms improve the forecasts?
% R2Percent measures the reduction in squared error over the rolling mean.
% VsJobs compares the two forests directly. A ratio below one favors the
% forest that selects from the full Google Trends panel.

disp(study.Scores(:, ["Model","Horizon","N","R2Percent","RMSFE"]))
disp(study.VsJobs(:, ["Horizon","N","Ratio"]))

%% Plot the two predictor panels for each estimator

chart = employment.plotResults(study, Visible="off");
exportgraphics(chart, fullfile(folder, "accuracy.png"), Resolution=160)
close(chart)

%% Save the article comparison alongside the forecasts for reference

comparison = employment.compareTable1(study);
writetable(comparison, fullfile(folder, "table-one.csv"))
