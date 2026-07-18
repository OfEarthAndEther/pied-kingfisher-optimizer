%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  Adaptive Crest PKO 2 (ACPKO2) - All three changes applied
%
%  Change 1: Adaptive Crest Angle - sweeps linearly from 0 to 2pi
%            with Gaussian jitter per iteration (Dim-dimensional vector)
%
%  Change 2a: Clamped Beating Rate  -> min(rand * Fitness(j)/Fitness(i), 2.0)
%  Change 2b: Clamped Hunting Ability -> min(rand * Fitness(i)/Best_fitness, 2.0)
%
%  Change 3: Adaptive Commensalism Restart
%            Replaces idle else-branch with:
%            - Global random restart  (if rand > 0.5)
%            - Guided perturbation near Xbest  (otherwise)
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function [Best_fitness, Best_position, Convergence_curve] = ACPKO2(Popsize, Maxiteration, LB, UB, Dim, Fobj)
    tic;
    BF = 8; % beating Factor

    % Change 1: Crest angle computed per iteration (Dim-vector)
    Crest_angles = 2 * pi * rand(1, Dim);

    X = Initialization(Popsize, Dim, UB, LB);
    Fitness = zeros(1, Popsize);
    Convergence_curve = zeros(1, Maxiteration);

    % Expand LB/UB to vectors if scalar
    if numel(LB) == 1
        LB_vec = LB * ones(1, Dim);
        UB_vec = UB * ones(1, Dim);
    else
        LB_vec = LB;
        UB_vec = UB;
    end

    for i = 1:Popsize
        Fitness(i) = Fobj(X(i,:));
    end

    [~, sorted_indexes] = sort(Fitness);
    Best_position = X(sorted_indexes(1), :);
    Best_fitness  = Fitness(sorted_indexes(1));
    Convergence_curve(1) = Best_fitness;

    t = 1;
    PEmax = 0.5;
    PEmin = 0;

    while t < Maxiteration + 1
        o = exp(-t / Maxiteration)^2;

        % ---------------------------------------------------------------
        % Change 1: Adaptive Crest Angle (updated every iteration)
        %   crest_base    = 2*pi * t/MaxIter
        %   crest_perturb = 0.1*pi * randn(1,Dim)
        %   Crest_angles  = mod(crest_base + crest_perturb, 2*pi)
        % ---------------------------------------------------------------
        crest_base    = 2 * pi * (t / Maxiteration);
        crest_perturb = 0.1 * pi * randn(1, Dim);
        Crest_angles  = mod(crest_base + crest_perturb, 2 * pi);

        for i = 1:Popsize
            if rand < 0.8  % exploration
                j = i;
                while i == j
                    seed = randperm(Popsize);
                    j = seed(1);
                end

                % Change 2a: Clamped beating rate
                beatingRate = min(rand * Fitness(j) / Fitness(i), 2.0);

                alpha = 2 * randn(1, Dim) - 1;
                if rand < 0.5
                    T = beatingRate - ((t)^(1/BF) / (Maxiteration)^(1/BF));
                    X_1(i,:) = X(i,:) + alpha .* T .* (X(j,:) - X(i,:));
                else
                    % Change 1: element-wise T with Dim-vector Crest_angles
                    T = (exp(1) - exp(((t-1)/Maxiteration)^(1/BF))) .* cos(Crest_angles);
                    X_1(i,:) = X(i,:) + alpha .* T .* (X(j,:) - X(i,:));
                end
            else % exploitation
                alpha = 2 * randn(1, Dim) - 1;
                b = X(i,:) + o^2 * randn .* Best_position;

                % Change 2b: Clamped hunting ability
                HuntingAbility = min(rand * Fitness(i) / Best_fitness, 2.0);

                X_1(i,:) = X(i,:) + HuntingAbility * o * alpha .* (b - Best_position);
            end
        end

        for i = 1:Popsize
            FU = X_1(i,:) > UB; FL = X_1(i,:) < LB;
            X_1(i,:) = (X_1(i,:) .* (~(FU + FL))) + UB .* FU + LB .* FL;
            fitnessn(i) = Fobj(X_1(i,:));
            if fitnessn(i) < Fitness(i)
                Fitness(i) = fitnessn(i);
                X(i,:) = X_1(i,:);
            end
            if Fitness(i) < Best_fitness
                Best_fitness  = Fitness(i);
                Best_position = X(i,:);
            end
        end

        % ---------------------------------------------------------------
        % Commensal association with Change 3 applied
        % PE = predatory efficiency, decreases from 0.5 -> 0
        % if-branch  (rand > 1-PE): original commensal move (unchanged)
        % else-branch (Change 3):
        %   sub-case A (rand > 0.5): global random restart
        %   sub-case B (otherwise) : guided perturbation near Xbest
        % ---------------------------------------------------------------
        PE = PEmax - (PEmax - PEmin) * (t / Maxiteration);

        for i = 1:Popsize
            alpha = 2 * randn(1, Dim) - 1;
            if rand > (1 - PE)
                % Original commensal move (if-branch, unchanged)
                r1 = randi([1, Popsize]);
                r2 = randi([1, Popsize]);
                X_1(i,:) = X(r1,:) + o * alpha .* abs(X(i,:) - X(r2,:));
            else
                % Change 3: Adaptive restart (replaces idle X_1(i,:) = X(i,:))
                if rand > 0.5
                    % Sub-case A: global random exploration
                    X_1(i,:) = LB_vec + rand(1, Dim) .* (UB_vec - LB_vec);
                else
                    % Sub-case B: guided perturbation near best solution
                    X_1(i,:) = Best_position + 0.1 * o * alpha .* (UB_vec - LB_vec);
                end
            end

            FU = X_1(i,:) > UB; FL = X_1(i,:) < LB;
            X_1(i,:) = (X_1(i,:) .* (~(FU + FL))) + UB .* FU + LB .* FL;
            fitnessn(i) = Fobj(X_1(i,:));
            if fitnessn(i) < Fitness(i)
                Fitness(i) = fitnessn(i);
                X(i,:) = X_1(i,:);
            end
            if Fitness(i) < Best_fitness
                Best_fitness  = Fitness(i);
                Best_position = X(i,:);
            end
        end

        Convergence_curve(t) = Best_fitness;
        t = t + 1;
    end

    time = toc;
end
