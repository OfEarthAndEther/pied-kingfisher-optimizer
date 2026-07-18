%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Pied Kingfisher Optimizer (PKO) – Initialization
%  Adapted for CEC2020 (supports scalar or vector lb/ub)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function X = Initialization(N, dim, ub, lb)
% Returns X  [N × dim] initial population uniformly sampled in [lb, ub].
% Accepts scalar lb/ub (same bound for all dims) or vectors of length dim.

num_bounds = numel(ub);   % 1  →  uniform bounds;  dim  →  per-variable

if num_bounds == 1
    % ── Scalar bounds (standard CEC case: lb=-100, ub=100) ───────
    X = rand(N, dim) .* (ub - lb) + lb;

else
    % ── Per-variable bounds ───────────────────────────────────────
    X = zeros(N, dim);
    for j = 1:dim
        X(:, j) = rand(N, 1) .* (ub(j) - lb(j)) + lb(j);
    end
end

end