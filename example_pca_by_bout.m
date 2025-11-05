%% organize dataset
clear
addpath(genpath('D:\Linfan\huddles'))
addpath(genpath('D:\Linfan\NeuroPixels\LH_toolbox'))
load('D:\Linfan\huddles\data\E_active_running_passive.mat')
%%
nbo = 10;
fr = 15;
%bv_list = [3 4 5 6]; % active enter, pass enter, ac leave, pass leave
bv_list = [2 7 8]; % huddle, rest, sniff
pdistall = nan(length(bv_list),length(bv_list),length(E));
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
    %% behavior vector
    null_bv = bv(:,1); % other
    rocmat = bv(:,1:8); rocname = bvname(1:8);
    % bv_list = 3:8; % active enter, pass enter, ac leave, pass leave, rest, sniff
    %bv_list = [3 4 5 6]; % active enter, pass enter, ac leave, pass leave
    bv_list = [2 7 8]; % huddle, rest, sniff
    %% align onset
    time_wd = [0 10];
    nc = size(ca,2);
    A = []; M = [];
    n_trial = [];
    for b = 1:length(bv_list)
        [time_mat{b},D,~,~,~,n_trial(b)] = psth_onset(ca,rocmat(:,bv_list(b)),time_wd,null_bv,fr,'clean_bv_time',[],'windowend','all','nbout',nbo,'subtract_wd',[],'min_len',0);
        %[time_mat{b},D,~,~,~,n_trial(b)] = psth_onset(ca,rocmat(:,bv_list(b)),time_wd,null_bv,fr,'clean_bv_time',0,'windowend','all','nbout',nbo);
        A=cat(3,A,D(:,-time_wd(1)*fr+1:end,:));
        M=cat(2,M,squeeze(mean(D(:,-time_wd(1)*fr+1:end,:),2)));
    end
    A = reshape(A,size(A,1),[]);
    [coeff,score,~,~,~,mu] = pca(M');
    %[coeff,score,~,~,~,mu] = pca(A');
    %score = squeeze(mean(reshape(score',size(A,1),[],sum(n_trial)),2))';
    %% plotting mean and single trial traces
    f = figure;
    %cols = [0.8500 0.3250 0.0980;[57, 181, 74]/255;0 0.4470 0.7410;[0 0.4470 0.7]*1.4;0.4940 0.1840 0.5560;[0.4940 0.1840 0.5560]*1.4];
    cols = [0.8500 0.3250 0.0980;[57, 181, 74]/255;0 0.4470 0.7410;0.4940 0.1840 0.5560;[0.4940 0.1840 0.5560]*1.4];
    titles = rocname(bv_list);
    cumn = cumsum(n_trial);
    cumn = [0,cumn];
    % pairwise dist 
    
    for i=1:length(bv_list)
        for j = 1:length(bv_list)
             m = pdist2(score(cumn(i)+1:cumn(i+1),1:3),score(cumn(j)+1:cumn(j+1),1:3));
            if i == j; 
                mask = triu(true(size(m)),1);
            else
                mask = true(size(m));
            end
            pdistall(i,j,a) = mean(m(mask),'all');
        end
    end
    p = [];
    for i=1:length(bv_list)
        p(i) = plot(score(cumn(i)+1:cumn(i+1),1),score(cumn(i)+1:cumn(i+1),2),'.','Color',cols(i,:));
        hold on
        plot(mean(score(cumn(i)+1:cumn(i+1),1)),mean(score(cumn(i)+1:cumn(i+1),2)),'x','Color',cols(i,:),'MarkerSize',10,'LineWidth',2);
        meanbout(a,i,1:2) = mean(score(cumn(i)+1:cumn(i+1),1:2));
    end
    xlabel('PC1');ylabel('PC2');set(gca,'linewidth',1)
    legend(p,titles,'box','off','Interpreter','none'); box off
    print(f, '-dpng', '-r200', ['D:\Linfan\huddles\updated-figures\pca\2d\a',animalid,'_actpas_baseline.png']);
    saveas(f,['D:\Linfan\huddles\updated-figures\pca\2d\a',animalid,'_actpas_baseline.fig'])
    %print(f, '-dpng', '-r200', ['D:\Linfan\huddles\updated-figures\pca\2d\a',animalid,'_HRS_baseline.png']);
    %saveas(f,['D:\Linfan\huddles\updated-figures\pca\2d\a',animalid,'_HRS_baseline.fig'])
end
%% distance 
list = [];
for a = 1:size(meanbout,1)
    distmap = dist(squeeze(meanbout(a,:,:))');
    m = triu(true(size(distmap)),1);
    list(a,:) = distmap(m);
end
%pairs = {'AE-PE','AE-AL','PE-AL','AE-PL','PE-PL','AL-PL'};
pairs = {'H-R','H-S','R-S'};
figure; 
x = 1:size(list,2);
y = mean(list,1);
bar(x,y); hold on 
err = nanste(list,1);
errorbar(x,y,err,'k','LineStyle','None');
xticklabels(pairs)
%% pairwise dist 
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