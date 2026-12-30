function Neighbor_set = FindNeighbor2(Archive,MW,w_i,Z)
    %  寻找第i个子问题的作用空间，用角度计算他和周围的解
    % Calculate the smallest angle value between each vector and others
    % 计算当前权重向量和其他权重向量间的最小角度，这个角度称为gamma
    % cosine = 1 - pdist2(w_i,MW,'cosine');
    % tol = 1e-10;
    % cosine(abs(cosine-1)<tol) = 0;
    % WAngle = acos(cosine);
    % gamma  = min(WAngle,[],2);
    %
    % % Translate the population
    % PopObj = Archive.objs -repmat(Z,size(Archive,1),1);
    %
    % % 计算与wi之间的角度
    % Angle = acos(1-pdist2(PopObj,w_i,'cosine'));
    %
    % % 筛选该权重向量的临近解
    % Neighbor_set = Archive(Angle<gamma);
    %
    % set = findN(Archive,MW,Z);

    % [~,partition] = max(1-pdist2(Archive.objs,MW,'cosine'),[],2);
    [~,partition] = min(1-pdist2(Archive.objs,MW,'cosine'),[],2);
    for k = unique(partition)'
        NS{k} = [Archive(partition==k)];
    end

    Neighbor_set = NS;

end
