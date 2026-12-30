function candidate = CalQuality(candidate, Archive)
    % 删除candidate中相同的个体
    candidate = unique(candidate,"rows");

    % 检查candidate中是否有已经评估的样本
    Decs = Archive.decs;
    containsMem = ~ismember(candidate,Decs,"rows");
    candidate = candidate(containsMem,:);

    % 检查每一列是否包含 NaN
    containsNaN = any(~isnan(candidate), 2);
    candidate = candidate(containsNaN,:);

    % %% 删除数量级很小的个体
    %
    % % 设置阈值
    % threshold = realmin;
    %
    % % 初始化一个逻辑索引向量，用于标记需要保留的向量
    % keep_rows = true(size(candidate, 1), 1);
    %
    % % 遍历矩阵的每一行
    % for i = 1:size(candidate, 1)
    %     if contains_majority_small_elements(candidate(i, :), threshold)
    %         keep_rows(i) = false;
    %     end
    % end
    %
    % % 仅保留不包含数量级很小元素的向量
    % candidate = candidate(keep_rows, :);

    % % 比较相似性
    % correlation = corr(candidate', candidate',"Rows","all");
    % % correlation(1,1) = 0;
    % max_corr = min(correlation,[],2);
    % [~,rank1] = sort(max_corr,"ascend");
    % candidate = candidate(rank1(1:end-1),:);
    % % disp(['Pearson Correlation Coefficient: ', num2str(correlation)]);
    % % a = pdist2(Decs,candidate);
    % % % 首先比较候选集自身的相似性
    % % self_dist = pdist2(candidate,candidate);
    % % b = candidate;
    % %
    % % for i = 1:size(candidate,1)
    % %     S = candidate(i,:);
    % %     dist = repmat(S,size(candidate,1),1) - candidate;
    % %     a = sum(dist,2);
    % %     % E(i) = sum(dist(dist>0));
    % % end
    %
    %
    % % 其次比较和Archive的相似性
    %
    % max_dist = max(pdist2(Decs,candidate),[],1);
    % [~,rank] = sort(max_dist,'descend');
    %
    % % evan = ceil(size(candidate,1)/2);
    % candidate = candidate(rank(1:end-1),:);



end

% 检测向量中数量级很小的元素是否占比超过一半的函数
function exceeds_half = contains_majority_small_elements(vec, threshold)
    num_small_elements = sum(abs(vec) < threshold);
    exceeds_half = (num_small_elements > length(vec) / 10);
end
