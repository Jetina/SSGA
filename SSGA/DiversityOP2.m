function candidate = DiversityOP2(Population,epoch,Problem,r,k)

PopDec = Population.decs;
[N,D]       = size(PopDec);
[FrontNo,MaxFN]  = NDSort(Population.objs,N);

if MaxFN>5
    PopDec1 = [PopDec(FrontNo==1,:);PopDec(FrontNo==2,:)];
    PopDec2 = [PopDec(FrontNo==MaxFN-1,:);PopDec(FrontNo==MaxFN,:)];
else
    PopDec1 = PopDec(FrontNo==1,:);
    PopDec2 = PopDec(FrontNo==MaxFN,:);
end

mean1 = mean(PopDec1,1);
mean2 = mean(PopDec2,1);
diff = abs(mean1-mean2);
% if cov(diff)<0.01
if std(diff)<0.01
    noise = mean(diff)+std(diff)*rand(1,D);
    % noise = unifrnd(min(diff), max(diff), 1, D);
    diff = diff+noise;
end
[index,~] = sort(diff,'ascend');
% [~,index] = sort(diff,'ascend');

if D > 50 && MaxFN ~= 1
    % 划定界限
    n = ceil(D/50);
    threshold = ceil(D*linspace(0,1,n+1));
    % 进行分组
    Index_dif = cell(1,length(threshold));
    for i = 1:length(Index_dif)-1
        if threshold(i)==0
            threshold(i)=1;
        end
        Index_dif{i} = find(diff >= index(threshold(i)) & diff < index(threshold(i+1)));
    end
    % 划分种群，并封装成Population类
    POP = cell(1,n);
    for i = 1:length(Index_dif)-1
        POP{i} = SOLUTION(PopDec(:,Index_dif{i}),Population.objs,zeros(size(PopDec(:,Index_dif{i}),1),1));
    end
    % 生成子代解
    elites = cell(1,n);
    for i = 1:length(POP)
        if isempty(POP{i}.decs)
            disp(POP{i});
        end
        [elites{i},output{i}] = GAND4(POP{i},epoch,Problem,r,size(Index_dif{i},2),Index_dif{i},k);
    end
    % 重新组装回原序列
    % for i = 1:length(elites)
    %     y_i(:,Index_dif{i}) = elites{i};
    % end
    for i = 1:length(elites)
        y_i(:,Index_dif{i}) = output{i};
    end

    candidate = y_i;
    % disp("hello");
else
    y_i = DiversityOP(Population,epoch,Problem,r,k);
    candidate = y_i;
end

if length(candidate)~=Problem.D
    % candidate = fastGenerate(Population,Problem,PopDec,diff,D,epoch,r);
    candidate = DiversityOP(Population,epoch,Problem,r,k);
end

end

function y_i = fastGenerate(Population,Problem,PopDec,diff,D,epoch,r)
    [index,~] = sort(diff,'ascend');
    % 进行分组
    Index_dif1 = find(diff >= index(ceil(0.5*D)));
    Index_dif2 = find(diff < index(ceil(0.5*D)));

    % 划分种群
    Dec1 = PopDec(:,Index_dif1);
    Dec2 = PopDec(:,Index_dif2);

    % 封装成Population类
    Population1 = SOLUTION(Dec1,Population.objs,zeros(size(Dec1,1),1));
    Population2 = SOLUTION(Dec2,Population.objs,zeros(size(Dec2,1),1));

    % 生成个体
    [elite1,~] = GAND2(Population1,epoch,Problem,r,size(Dec1,2),Index_dif1);
    [elite2,~] = GAND2(Population2,epoch,Problem,r,size(Dec2,2),Index_dif2);

    % 组装回各个维度，得到候选解y_i
    y_i(:,Index_dif1) = elite1;
    y_i(:,Index_dif2) = elite2;
end
