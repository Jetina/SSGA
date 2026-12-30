function fitness = FitnessCal2(set,r)
    PopObj = set.objs;
    %% 计算拥挤度值
    CrowdDis = CrowdingDistance(PopObj,inf);
    nonInfValues = CrowdDis(isfinite(CrowdDis));  % 选择所有非inf的值
    maxValue = max(nonInfValues);  % 计算最大值
    if isempty(nonInfValues)
        CrowdValue = 0;
    else
        % 将inf替换为1.1 * max
        CrowdDis(isinf(CrowdDis)) = 1.1 * maxValue;
        % 归一化
        CrowdDisNorm = normalize(CrowdDis, 'range', [0, 1]);
        CrowdValue = r*CrowdDisNorm;
    end


    %% 计算支配指数
    E = zeros(1,size(set,2));
    for i = 1:size(set,2)
        S = PopObj(i,:);
        dist = repmat(S,size(PopObj,1),1) - PopObj;
        E(i) = (1-r)*sum((dist(dist>0)));
        % E(i) = sum(dist(dist>0));
    end
    EliteValue = normalize(E, 'range', [0, 1]);
    fitness = CrowdValue+EliteValue;
    % fitness = EliteValue;
end
