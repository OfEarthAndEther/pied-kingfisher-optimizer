%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  Pied Kingfisher Optimizer (PKO) source codes version 1.0
%
%  Developed in:  MATLAB 9.13 (R2022b)
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function [Best_fitness, Best_position, Convergence_curve] = PKO(Popsize, Maxiteration, LB, UB, Dim, Fobj)
    tic;
    BF = 8; % beating Factor
    Crest_angles = 2 * pi * rand;

    X = Initialization(Popsize, Dim, UB, LB);
    Fitness = zeros(1, Popsize);
    Convergence_curve = zeros(1, Maxiteration);

    for i = 1:Popsize
        Fitness(i) = Fobj(X(i,:));
    end

    % Calculate the fitness values of initial PKO.
    [~, sorted_indexes] = sort(Fitness);
    Best_position = X(sorted_indexes(1), :);
    Best_fitness  = Fitness(sorted_indexes(1));
    Convergence_curve(1) = Best_fitness;

    t = 1;
    PEmax = 0.5;
    PEmin = 0;

    while t < Maxiteration + 1
        o = exp(-t / Maxiteration)^2;

        for i = 1:Popsize
            if rand < 0.8  % exploration
                j = i;
                while i == j
                    seed = randperm(Popsize);
                    j = seed(1);
                end
                beatingRate = rand * (Fitness(j)) / (Fitness(i));
                alpha = 2 * randn(1, Dim) - 1;
                if rand < 0.5
                    T = beatingRate - ((t)^(1/BF) / (Maxiteration)^(1/BF));
                    X_1(i,:) = X(i,:) + alpha .* T .* (X(j,:) - X(i,:));
                else
                    T = (exp(1) - exp(((t-1)/Maxiteration)^(1/BF))) * (cos(Crest_angles));
                    X_1(i,:) = X(i,:) + alpha .* T .* (X(j,:) - X(i,:));
                end
            else % exploitation
                alpha = 2 * randn(1, Dim) - 1;
                b = X(i,:) + o^2 * randn .* Best_position;
                HuntingAbility = rand * (Fitness(i)) / (Best_fitness);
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

        % Commensal association of the pied kingfisher with foraging Eurasian otters
        PE = PEmax - (PEmax - PEmin) * (t / Maxiteration); % Predatory Efficiency

        for i = 1:Popsize
            alpha = 2 * randn(1, Dim) - 1;
            if rand > (1 - PE)
                X_1(i,:) = X(randi([1,Popsize]),:) + o * alpha .* abs(X(i,:) - X(randi([1,Popsize]),:));
            else
                X_1(i,:) = X(i,:);  % original: agent stays put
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
