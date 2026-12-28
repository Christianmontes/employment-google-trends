function fig = plotResults(results, options)
%PLOTRESULTS Compare Google, macro and survey forecasts by method.
%   FIG = employment.plotResults(R) draws one panel per estimated method.
%   Points above zero beat the rolling mean. Supply results from run_study
%   containing at least one RF, bagging or CSR model from either panel.
%   Use Visible="off" in batch sessions and exportgraphics to save a figure.
%
%   Example
%       r = run_study(Models=["CSR-Google","CSR-Macro"]);
%       f = employment.plotResults(r);
%       exportgraphics(f, "csr.png", Resolution=160)
%
%   See also run_study, employment.score

    arguments
        results (1,1) struct
        options.Visible (1,1) string {mustBeMember(options.Visible, ["on","off"])} = "on"
    end

    scores = results.Scores;
    methods = ["RF","Bagging","CSR"];
    titles = ["Random forest","Bagging","Complete subset regression"];
    available = ismember(methods+"-Google", scores.Model) | ismember(methods+"-Macro", scores.Model);
    if ~any(available)
        error("employment:PlotModels", "Include a Google or macro panel model in the run.")
    end

    blue = [0.05 0.33 0.61];
    orange = [0.76 0.30 0.09];
    ink = [0.10 0.16 0.22];
    fig = figure(Color="white", Visible=options.Visible, ...
        Position=[100 100 max(600, 375*nnz(available)) 380]);
    layout = tiledlayout(fig, 1, nnz(available), TileSpacing="compact", Padding="compact");
    h = unique(scores.Horizon);
    series = scores.R2Percent(endsWith(scores.Model, ["-Google","-Macro"]));
    finite = series(isfinite(series));
    if isempty(finite)
        close(fig)
        error("employment:PlotScores", "No finite panel scores are available.")
    end
    low = min(0, min(finite));
    high = max(0, max(finite));
    pad = max(1, (high - low) * 0.06);
    selected = find(available);
    axesList = gobjects(size(selected));
    for panel = 1:numel(selected)
        j = selected(panel);
        ax = nexttile(layout);
        axesList(panel) = ax;
        hold(ax, "on")
        yline(ax, 0, ":", Color=ink, HandleVisibility="off")
        plotSeries(ax, scores, methods(j)+"-Google", "-o", blue)
        plotSeries(ax, scores, methods(j)+"-Macro", "--s", orange)
        title(ax, titles(j), Color=ink, FontSize=12)
        set(ax, Color="white", XColor=ink, YColor=ink, Box="off", ...
            TickDir="out", XTick=h, XLim=[min(h)-0.6, max(h)+0.6], YGrid="on")
        ylim(ax, [low - pad, high + pad])
        if panel > 1
            ax.YTickLabel = [];
        end
    end
    % Use a single legend, even if a panel contains only one of the inputs.
    first = axesList(1);
    if any(endsWith(scores.Model, "-Google"))
        plot(first, NaN, NaN, "-o", Color=blue, DisplayName="Google Trends", ...
            MarkerFaceColor="white", MarkerSize=6, LineWidth=1.8)
    end
    if any(endsWith(scores.Model, "-Macro"))
        plot(first, NaN, NaN, "--s", Color=orange, DisplayName="Macro and surveys", ...
            MarkerFaceColor="white", MarkerSize=6, LineWidth=1.8)
    end
    key = legend(first, Orientation="horizontal", Box="off", TextColor=ink, Color="white");
    key.Layout.Tile = "north";
    linkaxes(axesList, "y")
    ylabel(layout, "Out-of-sample R^2 (%)", Color=ink)
    xlabel(layout, "Forecast horizon (months)", Color=ink)
end

function plotSeries(ax, scores, model, style, color)
%PLOTSERIES Draw one observed series in increasing horizon order.

    sub = sortrows(scores(scores.Model == model, :), "Horizon");
    if ~isempty(sub)
        plot(ax, sub.Horizon, sub.R2Percent, style, HandleVisibility="off", ...
            Color=color, MarkerFaceColor="white", MarkerSize=6, LineWidth=1.8)
    end
end
