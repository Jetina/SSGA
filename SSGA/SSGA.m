classdef SSGA < ALGORITHM
% <multi/many> <real/integer> <expensive>
% GAN-based synthetic solution generation for expensive many-objective optimization

    methods
        function main(Algorithm, Problem)
            %% Parameter setting
            [epoch, delta ,alpha,k] = Algorithm.ParameterSet(5,1,0.6,3);
            %% Generate the weight vectors
            [W, Problem.N] = UniformPoint(Problem.N, Problem.M);
            % [W, N] = UniformPoint(10, Problem.M);
            %% Initialize population
            PopDec     = UniformPoint(Problem.N, Problem.D, 'Latin');
            Population = Problem.Evaluation(repmat(Problem.upper - Problem.lower, Problem.N, 1) .* PopDec + repmat(Problem.lower, Problem.N, 1));
            % PopDec = SOIntilization(Problem.N, Problem.D);
            % Population = Problem.Evaluation(PopDec);

            Archive    = Population;
            % 参考点
            Z          = min(Population.objs, [], 1);
            %% Optimization
            while Algorithm.NotTerminated(Archive)

                if Problem.FE<alpha*Problem.maxFE
                    % 确定参数
                    r = Problem.FE/Problem.maxFE;

                    % 获取聚类中心，以聚类中心为候选解
                    candidate = EnvironmentalSelection(Problem,Archive,W,Problem.D/10,r,delta,k);
                    candidate = unique(candidate,"rows");

                    % 查看获得的候选解是否已经在Archive
                    label = ~ismember(candidate,Archive.decs,"rows");
                    candidate = candidate(label,:);


                    % 评估获得的聚类中心
                    candidate = CalQuality(candidate,Archive);
                    if isempty(candidate)
                        continue;
                    else
                        y_i = Problem.Evaluation(candidate);

                        % 更新Archive
                        Archive = [Archive, y_i];

                        % 更新参考点
                        % 将原始权重向量，候选权重向量放在一起
                        w_vector = [W;y_i.objs];
                        W = CupdateVector(w_vector, Archive, Problem.N, r);
                        Z = min(Archive.objs, [], 1);
                    end
                else
                    candidate = DiversityOP2(Archive,epoch,Problem,Problem.FE/Problem.maxFE,k);
                    candidate = unique(candidate,"rows");
                    if isempty(candidate) || size(candidate,2) ~= Problem.D
                        continue;
                    end

                    % 查看获得的候选解是否已经在Archive
                    label = ~ismember(candidate,Archive.decs,"rows");
                    candidate = candidate(label,:);
                    if isempty(candidate)
                        continue;
                    else
                        y_i = Problem.Evaluation(candidate);
                        Archive = [Archive, y_i];
                    end
                end
                Archive = [Archive, y_i];

                Z = min(Archive.objs, [], 1);
                reference = max(Archive.objs, [], 1);

                temp = length(y_i);
            end
        end
    end
end
