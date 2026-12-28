%% Re-estimate the industry comparisons in Table 5
% Run from the repository root after employment.fetchData. This is a long
% experiment. For a single sector, set targets to one code, e.g. "MANEMP".
% Each industry gets a fresh seed and a separate output directory.

targets = ["USGOOD","USCONS","USFIRE","MANEMP","DMANEMP","NDMANEMP", ...
    "SRVPRD","USTPU","USWTRADE","CES1021000001","USTRADE","USGOVT"];
folder = fullfile("runs", "table-five");
if isfolder(folder)
    error("employment:ExistingOutput", "Choose a new directory for the industry experiment.")
end

rows = cell(size(targets));
for i = 1:numel(targets)
    fprintf("Industry %d of %d (%s)\n", i, numel(targets), targets(i))
    result = run_study(Target=targets(i), Models="RF-Google", ...
        OutputFolder=fullfile(folder, targets(i)));
    rows{i} = employment.compareTable5(result);
end
comparison = vertcat(rows{:});
disp(comparison)
writetable(comparison, fullfile(folder, "table-five.csv"))
