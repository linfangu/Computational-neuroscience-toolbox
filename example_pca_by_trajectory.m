%% organize dataset
clear

addpath(genpath('D:\Linfan\huddles'))
addpath(genpath('D:\Linfan\NeuroPixels\LH_toolbox'))
load('D:\Linfan\huddles\data\E_active_running_passive.mat')
dist_mat = [];
nbo = 10;
%% run pca
fr = 15;
bv_list = [3 4 5 6]; % active enter, pass enter, ac leave, pass leave
%bv_list = [2 7 8]; % huddle, rest, sniff
time_wd = [-5 10];
name = 'active_passive';
for a = 1:length(E)
    animalid = E{a}.ExperimentID;
    bv = E{a}.LogicalVecs;
    bvname = E{a}.EventNames;
    if ~strcmp(bvname{1},'other')
        bv = [~any(bv,2),bv];
        bvname = ['other',bvname];
    end
    ca = E{a}.ms.FiltTraces(:,E{a}.ms.cell_label);
    ca = zscore(ca);
    % smooth every 5s
    ca = cell2mat(arrayfun(@(i) movmean(ca(:,i),5*fr),1:size(ca,2),'UniformOutput',0));
    ca = zscore(ca);
    % behavior vector
    null_bv = bv(:,1); % other
    rocmat = bv(:,1:8); rocname = bvname(1:8);
    % bv_list = 3:8; % active enter, pass enter, ac leave, pass leave, rest, sniff
    %
    % align onset
    
    nc = size(ca,2);
    A = []; M = [];
    for b = 1:length(bv_list)
        [time_mat{b},D,~,~,~,n_trial(b)] = psth_onset(ca,rocmat(:,bv_list(b)),time_wd,null_bv,fr,'clean_bv_time',[],'windowend','all','nbout',nbo,'subtract_wd',[-5 0],'min_len',0);
        %[time_mat{b},D,~,~,~,n_trial(b)] = psth_onset(ca,rocmat(:,bv_list(b)),time_wd,null_bv,fr,'clean_bv_time',0,'windowend','all','nbout',nbo);
        A=cat(3,A,D);
        M=cat(2,M,squeeze(mean(D,3)));
    end
    [coeff,score,~,~,~,mu] = pca(M');
    % plotting mean and single trial traces
    f = figure; set(f,'PaperPosition',[0 0 8 4])
    cols = [0.8500 0.3250 0.0980;[57, 181, 74]/255;0 0.4470 0.7410;[0 0.4470 0.7]*1.4;0.4940 0.1840 0.5560;[0.4940 0.1840 0.5560]*1.4];
    titles = rocname(bv_list);
    time = [-5 0 10];
    %time_str = {'0','2','5','10'};
    subplot(1,2,1)
    for i=1:length(bv_list)
        p(i) = plot3(score((i-1)*size(A,2)+1:i*size(A,2),1),score((i-1)*size(A,2)+1:i*size(A,2),2),score((i-1)*size(A,2)+1:i*size(A,2),3),'Color',cols(i,:),'LineWidth',2);
        hold on
        mark=fr*(time-time_wd(1))+1;
        %dist_mark = fr*([0 5 10]-time_wd(1))+1;
        %dist_mat(i,1,a) = sqrt(sum((score((i-1)*size(A,2)+dist_mark(1),1:3)-score((i-1)*size(A,2)+dist_mark(2),1:3)).^2)); % 5s
        %dist_mat(i,2,a) = sqrt(sum((score((i-1)*size(A,2)+dist_mark(1),1:3)-score((i-1)*size(A,2)+dist_mark(3),1:3)).^2)); % 10s
        xt = score((i-1)*size(A,2)+mark,1);
        yt = score((i-1)*size(A,2)+mark,2);
        zt = score((i-1)*size(A,2)+mark,3);
        %text(xt,yt,zt,time_str,'Color',0.4*(cols(i,:)),'VerticalAlignment','bottom')
        scatter3(xt(1),yt(1),zt(1),36,cols(i,:),'^','filled');
        scatter3(xt(2),yt(2),zt(2),36,cols(i,:),'s','filled');
        scatter3(xt(3),yt(3),zt(3),36,cols(i,:),'o','filled');
    end

    xlabel('PC1');ylabel('PC2');zlabel('PC3');set(gca,'linewidth',1)
    legend(p,titles,'box','off')

    % mean activity across time for each trial 
    meanscore = (squeeze(mean(A,2))'- mu)*coeff;
    subplot(1,2,2)
    cumn=[0 cumsum(n_trial)];
    for i=1:length(bv_list)
        plot(meanscore(cumn(i)+1:cumn(i+1),1),meanscore(cumn(i)+1:cumn(i+1),2),'.','Color',[cols(i,:),0.5],"MarkerSize",12);
        hold on 
    end 
    for i=1:length(bv_list)
        for j = 1:length(bv_list)
            m = pdist2(meanscore(cumn(i)+1:cumn(i+1),1:3),meanscore(cumn(j)+1:cumn(j+1),1:3));
            if i == j; 
                mask = triu(true(size(m)),1);
            else
                mask = true(size(m));
            end
            pdistall(i,j,a) = mean(m(mask),'all');
        end
    end
    xlabel('PC1');ylabel('PC2')
    legend(titles,'box','off','Interpreter','none'); box off
    %print(f, '-dpng', '-r200', ['D:\Linfan\huddles\updated-figures\pca\a',animalid,'_',name,'.png']);
    %saveas(f,['D:\Linfan\huddles\updated-figures\pca\a',animalid,'_',name,'.fig'])
end
%%

%% distance between dots (mean) 
pairs = {'H-R','H-S','R-S'};
list = {[1,2],[1,3],[2,3]}; 
Y = [];
for i = 1:length(pairs)
    Y{i,1} = [squeeze(pdistall(list{i}(1),list{i}(1),:));squeeze(pdistall(list{i}(2),list{i}(2),:))];
    Y{i,2} = squeeze(pdistall(list{i}(1),list{i}(2),:));
end
figure
barError(Y,'groups',{'Within','Between'},'conditions',pairs);
ylabel('Distance in PC space')

%% distance between dots (mean) 
pairs = {'AE-PE','AE-AL','AL-PL','PE-PL'}; %active enter, pass enter, ac leave, pass leave
list = {[1,2],[1,3],[3,4],[2,4]}; 
Y = [];
for i = 1:length(pairs)
    Y{i,1} = [squeeze(pdistall(list{i}(1),list{i}(1),:));squeeze(pdistall(list{i}(2),list{i}(2),:))];
    Y{i,2} = squeeze(pdistall(list{i}(1),list{i}(2),:));
end
figure
barError(Y,'groups',{'Within','Between'},'conditions',pairs);
ylabel('Distance in PC space')

%% distance between dots - all within and all between 
pairs = {'AE','PE','AL','PL','AE-PE','AE-AL','AL-PL','PE-PL'}; %active enter, pass enter, ac leave, pass leave
list = {[1,1],[2,2],[3,3],[4,4],[1,2],[1,3],[3,4],[2,4]}; 
Y = [];
for i = 1:length(pairs)
    Y{i} = squeeze(pdistall(list{i}(1),list{i}(2),:));
end
figure
barError(Y','conditions',pairs); legend off; grid off
ylabel('Distance in PC space')