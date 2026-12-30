function can_set = EnvironmentalSelection(Problem, Archive, W ,epoch, r, delta,k)
    % 候选解
    candidateset = [];
    % 每个代理模型生成的精英解
    eliteset = [];

    % surrogate models
    d = 1;
    % Dropout思想，有计划的更改一些参考向量
    while isempty(candidateset)
        P = rand(size(W,1),1);
        MW = W(P<delta,:);
        Neighbor_set = FindNeighbor2(Archive,MW);
        for i = 1:length(Neighbor_set)
            if isempty((Neighbor_set{i}))
                continue;
            else
                [e,c_set,discriminator{d}] = GAND4(Neighbor_set{i},epoch,Problem,r,Problem.D,0,k);
                d = d+1;
                % 新精英解放到eliteset中
                eliteset = [eliteset;e];
                % 将新个体放到candidateset中
                candidateset = [candidateset; c_set];
            end
        end
    end

    %% 对eliteset进行操作
    % 移除相同的数据
    eliteset = unique(eliteset,"rows");
    % 如果大于5个就用代理模型去计分
    if size(eliteset,1)>=5
        % use discriminator as classification surrogate model to score all the
        % eliteset's solutions
        score = zeros(1,size(eliteset,1));

        for i = 1 : size(eliteset,1)
            for j = 1 : length(discriminator)
                temp = nnff(discriminator{j}, eliteset(i,:));
                count = temp.layers{temp.layers_count}.a;
                score(i) = score(i)+count;
            end
        end
        [~,index] = sort(score,'descend');
        eliteset = eliteset(index(1:5),:);
    end



    %% 对candidateset进行kmeans聚类
    % 移除相同的数据
    candidateset = unique(candidateset,"rows");

    % 确保 candidateset 不为空
    if isempty(candidateset)
        can_set = eliteset;
    else
        % 确定k值的范围
        size_a = ceil(size(candidateset,1)/2);
        size_b = ceil((Problem.N)/10);
        K_range = 1:min([size_a,size_b,5],[],"all");
        % K_range = 1:min(size_a,size_b);

        % 使用 evalclusters 函数来确定最佳的 K
        eva = evalclusters(candidateset,'kmeans','CalinskiHarabasz','KList',K_range);
        % 最佳的 K
        best_K = eva.OptimalK;
        % 剩余迭代次数
        last_eva = Problem.maxFE-Problem.FE;

        % 如果bestK小于剩余迭代次数，则令bestK为剩余迭代次数
        if last_eva < best_K
            best_K = last_eva;
        elseif isnan(best_K)
            best_K = 1;
        end
        % 进行Kmeans，然后输出聚类中心，准备真实评估
        [~,candidate] = kmeans(candidateset, best_K);

        can_set = [eliteset;candidate];
    end
end

function nn = nnff(nn, x)
    nn.layers{1}.a = x;
    for i = 2 : nn.layers_count
        input = nn.layers{i-1}.a;
        w = nn.layers{i}.w;
        b = nn.layers{i}.b;
        nn.layers{i}.z = input*w + repmat(b, size(input, 1), 1);
        if i ~= nn.layers_count
            % nn.layers{i}.a = relu(nn.layers{i}.z);
            nn.layers{i}.a = tanh(nn.layers{i}.z);
        else
            t = nn.layers{i}.z;
            nn.layers{i}.a = sigmoid(nn.layers{i}.z);
            % nn.layers{i}.z = exp(nn.layers{i}.z);
        end
    end
end

% sigmoid激活函数
function output = sigmoid(x)
    output =1./(1+exp(-x));
end
