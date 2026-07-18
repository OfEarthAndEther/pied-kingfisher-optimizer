%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  Main runner: PKO vs ACPKO vs ACPKO2 on CEC2014 (F1-F30)
%
%  Settings:
%    - 30 independent runs per function per algorithm
%    - 50 search agents, 1000 iterations, Dim=30
%    - Saves convergence curves (PNG), summary CSV, raw scores MAT,
%      and Wilcoxon pairwise test results CSV
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
close all; clear all; clc;

%% ---- Experiment Settings ----
Popsize       = 50;
Maxiteration  = 1000;
Dim           = 30;
LB            = -100;
UB            =  100;
NumFuncs      = 30;
NumRuns       = 30;

% Output folder
outDir = 'Results';
if ~exist(outDir, 'dir'), mkdir(outDir); end
figDir = fullfile(outDir, 'Convergence_Curves');
if ~exist(figDir, 'dir'), mkdir(figDir); end

%% ---- Storage ----
% Raw scores: (NumRuns x NumFuncs) for each algorithm
scores_PKO    = zeros(NumRuns, NumFuncs);
scores_ACPKO  = zeros(NumRuns, NumFuncs);
scores_ACPKO2 = zeros(NumRuns, NumFuncs);

% Convergence curves: cell array {func}(run, iter) -- store mean across runs
conv_PKO    = zeros(NumFuncs, Maxiteration);
conv_ACPKO  = zeros(NumFuncs, Maxiteration);
conv_ACPKO2 = zeros(NumFuncs, Maxiteration);

%% ---- Main Loop ----
for f = 1:NumFuncs
    fprintf('\n==============================\n');
    fprintf(' Running F%d\n', f);
    fprintf('==============================\n');

    Fobj = @(x) cec14_func(x', f);  % CEC2014 expects column vector input

    % Temporary storage for convergence averaging
    tmp_conv_PKO    = zeros(NumRuns, Maxiteration);
    tmp_conv_ACPKO  = zeros(NumRuns, Maxiteration);
    tmp_conv_ACPKO2 = zeros(NumRuns, Maxiteration);

    for r = 1:NumRuns
        fprintf('  F%d | Run %2d/%d ...\n', f, r, NumRuns);

        % -- PKO --
        [bf, ~, cc] = PKO(Popsize, Maxiteration, LB, UB, Dim, Fobj);
        scores_PKO(r, f)   = bf;
        tmp_conv_PKO(r, :) = cc;

        % -- ACPKO (Changes 1 & 2) --
        [bf, ~, cc] = ACPKO(Popsize, Maxiteration, LB, UB, Dim, Fobj);
        scores_ACPKO(r, f)   = bf;
        tmp_conv_ACPKO(r, :) = cc;

        % -- ACPKO2 (Changes 1, 2 & 3) --
        [bf, ~, cc] = ACPKO2(Popsize, Maxiteration, LB, UB, Dim, Fobj);
        scores_ACPKO2(r, f)   = bf;
        tmp_conv_ACPKO2(r, :) = cc;
    end

    % Mean convergence across runs
    conv_PKO(f, :)    = mean(tmp_conv_PKO,    1);
    conv_ACPKO(f, :)  = mean(tmp_conv_ACPKO,  1);
    conv_ACPKO2(f, :) = mean(tmp_conv_ACPKO2, 1);

    % ---- Print per-function stats ----
    fprintf('\n  --- F%d Results ---\n', f);
    fprintf('  PKO    : Mean = %.4e   SD = %.4e\n', ...
        mean(scores_PKO(:,f)),    std(scores_PKO(:,f)));
    fprintf('  ACPKO  : Mean = %.4e   SD = %.4e\n', ...
        mean(scores_ACPKO(:,f)),  std(scores_ACPKO(:,f)));
    fprintf('  ACPKO2 : Mean = %.4e   SD = %.4e\n', ...
        mean(scores_ACPKO2(:,f)), std(scores_ACPKO2(:,f)));

    % ---- Save convergence curve figure ----
    fig = figure('Visible', 'off');
    semilogy(conv_PKO(f,:),    'b-',  'LineWidth', 1.5); hold on;
    semilogy(conv_ACPKO(f,:),  'r--', 'LineWidth', 1.5);
    semilogy(conv_ACPKO2(f,:), 'g-',  'LineWidth', 1.5);
    legend('PKO', 'ACPKO', 'ACPKO2', 'Location', 'northeast');
    title(sprintf('Convergence Curve - F%d (mean over %d runs)', f, NumRuns));
    xlabel('Iteration');
    ylabel('Best Fitness (log scale)');
    xlim([1, Maxiteration]);
    grid on;
    saveas(fig, fullfile(figDir, sprintf('convergence_F%d.png', f)));
    close(fig);
end

%% ---- Summary Statistics ----
mean_PKO    = mean(scores_PKO,    1);  % 1x30
std_PKO     = std(scores_PKO,     0, 1);
mean_ACPKO  = mean(scores_ACPKO,  1);
std_ACPKO   = std(scores_ACPKO,   0, 1);
mean_ACPKO2 = mean(scores_ACPKO2, 1);
std_ACPKO2  = std(scores_ACPKO2,  0, 1);

%% ---- Ranking (per function, lower mean = better rank) ----
% Rank 1 = best algorithm for that function
Ranks = zeros(NumFuncs, 3);  % cols: PKO, ACPKO, ACPKO2
for f = 1:NumFuncs
    vals = [mean_PKO(f), mean_ACPKO(f), mean_ACPKO2(f)];
    [~, idx] = sort(vals);
    for k = 1:3
        Ranks(idx(k), f) = k;  % wrong orientation, fix below
    end
    ranked = zeros(1,3);
    [~, order] = sort(vals);
    for k = 1:3
        ranked(order(k)) = k;
    end
    Ranks(f, :) = ranked;
end
% Average rank across all functions
avg_rank_PKO    = mean(Ranks(:,1));
avg_rank_ACPKO  = mean(Ranks(:,2));
avg_rank_ACPKO2 = mean(Ranks(:,3));

fprintf('\n==============================\n');
fprintf(' Overall Average Ranks:\n');
fprintf('  PKO    : %.2f\n', avg_rank_PKO);
fprintf('  ACPKO  : %.2f\n', avg_rank_ACPKO);
fprintf('  ACPKO2 : %.2f\n', avg_rank_ACPKO2);
fprintf('==============================\n');

%% ---- Wilcoxon Signed-Rank Test (pairwise, per function) ----
% Pairs: (1) ACPKO vs PKO, (2) ACPKO2 vs PKO, (3) ACPKO2 vs ACPKO
p_ACPKO_vs_PKO    = zeros(1, NumFuncs);
p_ACPKO2_vs_PKO   = zeros(1, NumFuncs);
p_ACPKO2_vs_ACPKO = zeros(1, NumFuncs);
h_ACPKO_vs_PKO    = zeros(1, NumFuncs);
h_ACPKO2_vs_PKO   = zeros(1, NumFuncs);
h_ACPKO2_vs_ACPKO = zeros(1, NumFuncs);

better_ACPKO_vs_PKO    = cell(1, NumFuncs);
better_ACPKO2_vs_PKO   = cell(1, NumFuncs);
better_ACPKO2_vs_ACPKO = cell(1, NumFuncs);

for f = 1:NumFuncs
    a = scores_PKO(:,f);
    b = scores_ACPKO(:,f);
    c = scores_ACPKO2(:,f);

    % ACPKO vs PKO
    [p, h] = signrank(b, a);
    p_ACPKO_vs_PKO(f) = p;
    h_ACPKO_vs_PKO(f) = h;
    if h == 0
        better_ACPKO_vs_PKO{f} = 'No significant difference';
    elseif mean(b) < mean(a)
        better_ACPKO_vs_PKO{f} = 'ACPKO';
    else
        better_ACPKO_vs_PKO{f} = 'PKO';
    end

    % ACPKO2 vs PKO
    [p, h] = signrank(c, a);
    p_ACPKO2_vs_PKO(f) = p;
    h_ACPKO2_vs_PKO(f) = h;
    if h == 0
        better_ACPKO2_vs_PKO{f} = 'No significant difference';
    elseif mean(c) < mean(a)
        better_ACPKO2_vs_PKO{f} = 'ACPKO2';
    else
        better_ACPKO2_vs_PKO{f} = 'PKO';
    end

    % ACPKO2 vs ACPKO
    [p, h] = signrank(c, b);
    p_ACPKO2_vs_ACPKO(f) = p;
    h_ACPKO2_vs_ACPKO(f) = h;
    if h == 0
        better_ACPKO2_vs_ACPKO{f} = 'No significant difference';
    elseif mean(c) < mean(b)
        better_ACPKO2_vs_ACPKO{f} = 'ACPKO2';
    else
        better_ACPKO2_vs_ACPKO{f} = 'ACPKO';
    end
end

%% ---- Save Results Summary CSV ----
fid = fopen(fullfile(outDir, 'results_summary.csv'), 'w');
fprintf(fid, 'Function,PKO_Mean,PKO_SD,ACPKO_Mean,ACPKO_SD,ACPKO2_Mean,ACPKO2_SD,Rank_PKO,Rank_ACPKO,Rank_ACPKO2\n');
for f = 1:NumFuncs
    fprintf(fid, 'F%d,%.6e,%.6e,%.6e,%.6e,%.6e,%.6e,%d,%d,%d\n', ...
        f, ...
        mean_PKO(f),    std_PKO(f), ...
        mean_ACPKO(f),  std_ACPKO(f), ...
        mean_ACPKO2(f), std_ACPKO2(f), ...
        Ranks(f,1), Ranks(f,2), Ranks(f,3));
end
% Append average ranks
fprintf(fid, 'AvgRank,-,-,-,-,-,-,%.2f,%.2f,%.2f\n', ...
    avg_rank_PKO, avg_rank_ACPKO, avg_rank_ACPKO2);
fclose(fid);
fprintf('\nSaved: %s\n', fullfile(outDir, 'results_summary.csv'));

%% ---- Save Wilcoxon Results CSV ----
fid = fopen(fullfile(outDir, 'wilcoxon_results.csv'), 'w');
fprintf(fid, 'Function,');
fprintf(fid, 'p_ACPKO_vs_PKO,h_ACPKO_vs_PKO,Better_ACPKO_vs_PKO,');
fprintf(fid, 'p_ACPKO2_vs_PKO,h_ACPKO2_vs_PKO,Better_ACPKO2_vs_PKO,');
fprintf(fid, 'p_ACPKO2_vs_ACPKO,h_ACPKO2_vs_ACPKO,Better_ACPKO2_vs_ACPKO\n');
for f = 1:NumFuncs
    fprintf(fid, 'F%d,%.4f,%d,%s,%.4f,%d,%s,%.4f,%d,%s\n', ...
        f, ...
        p_ACPKO_vs_PKO(f),    h_ACPKO_vs_PKO(f),    better_ACPKO_vs_PKO{f}, ...
        p_ACPKO2_vs_PKO(f),   h_ACPKO2_vs_PKO(f),   better_ACPKO2_vs_PKO{f}, ...
        p_ACPKO2_vs_ACPKO(f), h_ACPKO2_vs_ACPKO(f), better_ACPKO2_vs_ACPKO{f});
end
fclose(fid);
fprintf('Saved: %s\n', fullfile(outDir, 'wilcoxon_results.csv'));

%% ---- Save Raw Scores MAT ----
save(fullfile(outDir, 'raw_scores.mat'), ...
    'scores_PKO', 'scores_ACPKO', 'scores_ACPKO2', ...
    'conv_PKO', 'conv_ACPKO', 'conv_ACPKO2');
fprintf('Saved: %s\n', fullfile(outDir, 'raw_scores.mat'));

%% ---- Summary Bar Chart: Mean Fitness across all 30 Functions ----
fig = figure('Visible', 'off', 'Position', [100, 100, 1400, 500]);
bar_data = [mean_PKO; mean_ACPKO; mean_ACPKO2]';  % 30x3
bar(bar_data);
set(gca, 'XTick', 1:NumFuncs, 'XTickLabel', ...
    arrayfun(@(x) sprintf('F%d',x), 1:NumFuncs, 'UniformOutput', false));
legend('PKO', 'ACPKO', 'ACPKO2', 'Location', 'northwest');
title('Mean Best Fitness over 30 Runs - CEC2014 F1 to F30');
xlabel('Function');
ylabel('Mean Best Fitness');
xtickangle(45);
grid on;
saveas(fig, fullfile(outDir, 'summary_mean_fitness.png'));
close(fig);
fprintf('Saved: %s\n', fullfile(outDir, 'summary_mean_fitness.png'));

%% ---- Final Console Summary ----
fprintf('\n========== FINAL SUMMARY ==========\n');
fprintf('%-10s %12s %12s %12s %12s %12s %12s\n', ...
    'Func', 'PKO_Mean', 'PKO_SD', 'ACPKO_Mean', 'ACPKO_SD', 'ACPKO2_Mean', 'ACPKO2_SD');
for f = 1:NumFuncs
    fprintf('F%-9d %12.4e %12.4e %12.4e %12.4e %12.4e %12.4e\n', ...
        f, mean_PKO(f), std_PKO(f), mean_ACPKO(f), std_ACPKO(f), mean_ACPKO2(f), std_ACPKO2(f));
end
fprintf('\n%-10s %12.2f %12s %12.2f %12s %12.2f\n', ...
    'Avg Rank', avg_rank_PKO, '', avg_rank_ACPKO, '', avg_rank_ACPKO2);
fprintf('====================================\n');
fprintf('\nAll results saved to: %s/\n', outDir);
