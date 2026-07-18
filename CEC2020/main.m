%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  PKO on CEC2020 Benchmark Functions
%  dim=30 | pop=50 | MaxIter=1200 | runs=50
%  FEs per run ~ N x MaxIter x 2 phases = 120,000
%  (set MaxIter=600 if strict 60k FEs per phase is needed)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

close all; clear all; clc;

%% ── Parameters ──────────────────────────────────────────────────
dim      = 30;
N        = 50;       % population size
MaxIter  = 1200;     % iterations
runs     = 50;       % independent runs
lb       = -100;
ub       = 100;
num_funcs = 10;      % CEC2020 has 10 functions

%% ── Storage ─────────────────────────────────────────────────────
all_best   = zeros(runs, num_funcs);          % best fitness per run
all_curves = zeros(runs, MaxIter, num_funcs); % full convergence per run

%% ── Main Loop ───────────────────────────────────────────────────
for f = 1:num_funcs

    fprintf('=========================================\n');
    fprintf('Running F%d ...\n', f);

    % Wrap CEC20 mex: x is a 1×dim row vector inside PKO,
    % cec20_func expects a dim×1 column vector → transpose
    fitfun = @(x) cec20_func(x(:), f);

    run_best = zeros(runs, 1);

    for r = 1:runs
        [best_fit, ~, curve] = PKO(N, MaxIter, lb, ub, dim, fitfun);
        run_best(r)          = best_fit;
        all_curves(r, :, f)  = curve;
    end

    all_best(:, f) = run_best;

    mn = mean(run_best);
    sd = std(run_best);
    fprintf('F%d  →  Mean: %.6e  |  SD: %.6e\n', f, mn, sd);
end

%% ── Summary Table ───────────────────────────────────────────────
fprintf('\n=========================================\n');
fprintf('%-10s %-20s %-20s\n', 'Function', 'Mean', 'SD');
fprintf('%-10s %-20s %-20s\n', '--------', '----', '--');
means = mean(all_best, 1);
stds  = std(all_best,  0, 1);
for f = 1:num_funcs
    fprintf('F%-9d %-20.6e %-20.6e\n', f, means(f), stds(f));
end

%% ── Save Raw Results (for Wilcoxon later) ────────────────────────
PKO_raw = all_best;          % runs × num_funcs
save('PKO_raw_50runs.mat', 'PKO_raw', 'all_curves');
fprintf('\nRaw results saved  →  PKO_raw_50runs.mat\n');

%% ── Save CSV ────────────────────────────────────────────────────
func_names = arrayfun(@(x) sprintf('F%d', x), 1:num_funcs, 'UniformOutput', false)';
T = table(func_names, means', stds', ...
          'VariableNames', {'Function', 'Mean', 'SD'});
writetable(T, 'PKO_CEC2020_results.csv');
fprintf('CSV saved           →  PKO_CEC2020_results.csv\n');

%% ── Plot Average Convergence Curves ─────────────────────────────
fig = figure('Name', 'PKO CEC2020 Convergence', ...
             'Position', [50, 50, 1500, 700]);

colors = lines(num_funcs);
for f = 1:num_funcs
    avg_curve = mean(squeeze(all_curves(:, :, f)), 1);   % mean over 50 runs

    subplot(2, 5, f);
    semilogy(1:MaxIter, avg_curve, 'Color', colors(f,:), 'LineWidth', 1.8);
    title(sprintf('F%d', f), 'FontWeight', 'bold');
    xlabel('Iteration');
    ylabel('Best Fitness (log)');
    xlim([1 MaxIter]);
    grid on;
    box on;
end

sgtitle('PKO – CEC2020  |  Average Convergence Curves (50 runs, dim=30)', ...
        'FontSize', 13, 'FontWeight', 'bold');

saveas(fig, 'PKO_CEC2020_convergence.png');
fprintf('Convergence figure saved  →  PKO_CEC2020_convergence.png\n');
fprintf('=========================================\nDone.\n');