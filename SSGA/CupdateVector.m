function W = CupdateVector(W, Archive, N, r)
    % 获取当前Archive中的非支配解，用这些非支配解去对w计数
    fitness = FitnessCal(Archive,r);
    A_OBJ = Archive(fitness>mean(fitness)).objs;

    % calculate distance
    % score = ones(1,size(W,1))-1; %得分值
    score = zeros(1,size(W,1));
    distance = pdist2(A_OBJ,W,'euclidean'); %计算欧氏距离
    for i = 1:size(distance,1)
        indices = 1 : size(distance,2);
        [~,index] = sort(distance(i,:),'ascend');
        condition = index(indices) < N;
        temp=index(condition);
        for j =1:length(temp)
            score(temp(j)) = score(temp(j))+1;
        end
    end

    [~,vindex] = sort(score,'descend');
    W = W(vindex(1:N),:);

end
