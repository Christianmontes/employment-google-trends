%% Re-estimate the national forecasts for Table 1
% Use the repository root as the working directory. Run employment.fetchData
% once first. Choose a new output directory for each run to retain past results.

folder = fullfile("runs", "table-one");
study = run_study(OutputFolder=folder);

%% Compare both panels against the printed scores
% Panel A gaps are percentage points. Panel B gaps are RMSFE ratio units.

comparison = employment.compareTable1(study);
disp(comparison)
writetable(comparison, fullfile(folder, "table-one.csv"))

%% Save a plot of the predictor panels

chart = employment.plotResults(study, Visible="off");
exportgraphics(chart, fullfile(folder, "accuracy.png"), Resolution=160)
close(chart)
