function candidate = DiversityOP(Population,epoch,Problem,r,k)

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
% PopDec1 = PopDec(FrontNo==1,:);
% temp = PopDec(FrontNo==2,:);
% PopDec1 = [PopDec(FrontNo==1,:);PopDec(FrontNo==2,:)];
% PopDec2 = [PopDec(FrontNo==MaxFN-1,:);PopDec(FrontNo==MaxFN,:)];

mean1 = mean(PopDec1,1);
mean2 = mean(PopDec2,1);
diff = abs(mean1-mean2);

if std(diff)<0.01
    noise = mean(diff)+std(diff)*rand(1,D);
    % noise = unifrnd(min(diff), max(diff), 1, D);
    diff = diff+noise;
end

%% 划分分组
if MaxFN==1
    randNum = randperm(D);
    Index_dif = randNum(1:D/2);
    Index_dif2 = randNum(D/2+1:end);
else
    [index,~] = sort(diff,'descend');
    Index_dif = find(diff >= index(ceil(0.5*D)));
    Index_dif2 = find(diff < index(ceil(0.5*D)));
end


%% 改进后
% Dif_sort= sort(diff,'descend');
% Index_dif = find(diff >= Dif_sort(ceil(0.5*D)));
% Index_dif2 = find(diff < Dif_sort(ceil(0.5*D)));

Dec1 = PopDec(:,Index_dif);
Dec2 = PopDec(:,Index_dif2);

Population1 = SOLUTION(Dec1,Population.objs,zeros(size(Dec1,1),1));
Population2 = SOLUTION(Dec2,Population.objs,zeros(size(Dec2,1),1));

[elite1,output1] = GAND4(Population1,epoch,Problem,r,size(Dec1,2),Index_dif,k);
[elite2,output2] = GAND4(Population2,epoch,Problem,r,size(Dec2,2),Index_dif2,k);

% [elite1,output1] = GAND2(Population1,epoch,Problem,r,size(Dec1,2),Index_dif);
% [elite2,output2] = GAND2(Population2,epoch,Problem,r,size(Dec2,2),Index_dif2);

for i = 1:size(output2,1)
    y_i(:,Index_dif) = output1(i,:);
    y_i(:,Index_dif2) = output2(i,:);
end
% y_i(:,Index_dif) = elite1;
% y_i(:,Index_dif2) = elite2;
candidate = y_i;

% [~,output1] = GAN(Population1,epoch,Problem,r,size(Dec1,2),Index_dif);
% [~,output2] = GAN(Population2,epoch,Problem,r,size(Dec2,2),Index_dif2);
%
% % y = zeros(size(output2),size(D));
% for i = 1:size(output2,1)
%     y(i,Index_dif) = output1(i,:);
%     y(i,Index_dif2) = output2(i,:);
% end
% candidate = y;

end
