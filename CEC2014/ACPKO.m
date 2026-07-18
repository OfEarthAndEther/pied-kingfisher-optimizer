%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  Adaptive Crest PKO (ACPKO) - Changes 1 & 2 applied
%
%  Change 1: Adaptive Crest Angle - sweeps linearly from 0 to 2pi
%            with Gaussian jitter per iteration (Dim-dimensional vector)
%
%  Change 2a: Clamped Beating Rate  -> min(rand * Fitness(j)/Fitness(i), 2.0)
%  Change 2b: Clamped Hunting Ability -> min(rand * Fitness(i)/Best_fitness, 2.0)
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function [Best_fitness, Best_position, Convergence_curve] = ACPKO(Popsize, Maxiteration, LB, UB, Dim, Fobj)
    tic;
    BF = 8; % beating Factor

    % Change 1: Crest angle will be computed per iteration (no fixed init needed)
    % Initialised here as placeholder; overwritten each iteration
    Crest_angles = 2 * pi * rand(1, Dim);

    X = Initialization(Popsize, Dim, UB, LB);
    Fitness = zeros(1, Popsize);
    Convergence_curve = zeros(1, Maxiteration);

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
        %   crest_base    = 2*pi * t/MaxIter          (linear sweep 0->2pi)
        %   crest_perturb = 0.1*pi * randn(1,Dim)     (stochastic jitter)
        %   Crest_angles  = mod(crest_base + crest_perturb, 2*pi)
        % At t=1   : crest_base ~ 0   -> cos ~ +1 (max exploration)
        % At t=T/2 : crest_base ~ pi  -> cos ~ -1 (direction reversal)
        % At t=T   : crest_base ~ 2pi -> cos ~ +1 (fine-tuning)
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
                    % Change 1 applied: T is now element-wise (Crest_angles is Dim-vector)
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

        % Commensal association (original, unchanged)
        PE = PEmax - (PEmax - PEmin) * (t / Maxiteration);

        for i = 1:Popsize
            alpha = 2 * randn(1, Dim) - 1;
            if rand > (1 - PE)
                X_1(i,:) = X(randi([1,Popsize]),:) + o * alpha .* abs(X(i,:) - X(randi([1,Popsize]),:));
            else
                X_1(i,:) = X(i,:);  % unchanged in ACPKO (Change 3 not applied here)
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
