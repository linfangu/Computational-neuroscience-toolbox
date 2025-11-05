clear
addpath(genpath('D:\Linfan\huddles'))
addpath(genpath('D:\Linfan\NeuroPixels\LH_toolbox'))
load('D:\Linfan\huddles\data\E_active_running_passive.mat')
%%
nbo = 15;
fr = 15;
%bv_list = [3 4 5 6]; % active enter, pass enter, ac leave, pass leave
bv_list = [2 7 8]; % huddle, rest, sniff
time_wd = [0 10];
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
    % behavior vector
    null_bv = bv(:,1); % other
    rocmat = bv(:,1:8); rocname = bvname(1:8);
    % align onset
    nc = size(ca,2);
    L = []; M = [];
    n_trial = [];
    for b = 1:length(bv_list)
        [time_mat{b},D,~,~,~,n_trial(b)] = psth_onset(ca,rocmat(:,bv_list(b)),time_wd,null_bv,fr,'clean_bv_time',[],'windowend','all','nbout',nbo,'subtract_wd',[],'min_len',0);
        M = cat(2,M,squeeze(mean(D,2)));
        L = [L,repelem(b,n_trial(b))];
    end
    [coeff,score,~,~,~,mu] = pca(M');
    [score,W] = lda(score(:,1:10),L);
    % plotting mean and single trial traces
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
        p(i) = scatter(score(cumn(i)+1:cumn(i+1),1),score(cumn(i)+1:cumn(i+1),2),20,cols(i,:),'filled','MarkerFaceAlpha',0.5,'MarkerEdgeAlpha',0.5);
        hold on
        x = mean(score(cumn(i)+1:cumn(i+1),1));
        y = mean(score(cumn(i)+1:cumn(i+1),2));
        stx = std(score(cumn(i)+1:cumn(i+1),1)); sty = std(score(cumn(i)+1:cumn(i+1),2));
        %plot(x,y,'.','Color',cols(i,:),'MarkerSize',10);
        errorbar(x, y, sty,sty,stx, stx,  '-o', 'Color', cols(i,:), 'CapSize', 0);
        meanbout(a,i,1:2) = mean(score(cumn(i)+1:cumn(i+1),1:2));
    end
    xlabel('LD1');ylabel('LD2');set(gca,'linewidth',1)
    legend(p,titles,'box','off','Interpreter','none','location','bestoutside'); box off
    %print(f, '-dpng', '-r200', ['D:\Linfan\huddles\updated-figures\lda\a',animalid,'_actpas.png']);
    %saveas(f,['D:\Linfan\huddles\updated-figures\lda\a',animalid,'_actpas.fig'])
    %print(f, '-dpng', '-r200', ['D:\Linfan\huddles\updated-figures\lda\a',animalid,'_HRS.png']);
    %saveas(f,['D:\Linfan\huddles\updated-figures\lda\a',animalid,'_HRS.fig'])
end
%% distance each pair
list = [];
for a = 1:size(meanbout,1)
    distmap = dist(squeeze(meanbout(a,:,:))');
    m = triu(true(size(distmap)),1);
    list(a,:) = distmap(m);
end
pairs = {'AE-PE','AE-AL','PE-AL','AE-PL','PE-PL','AL-PL'};
%pairs = {'H-R','H-S','R-S'};
figure; 
x = 1:size(list,2);
y = mean(list,1);
bar(x,y); hold on 
err = nanste(list,1);
errorbar(x,y,err,'k','LineStyle','None');
xticklabels(pairs)
%% distance between dots (mean) 
pairs = {'H-R','H-S','R-S'};
list = {[1,2],[1,3],[2,3]}; 
Y = [];
for i = 1:length(pairs)
    Y{i,1} = [squeeze(pdistall(list{i}(1),list{i}(1),2:end));squeeze(pdistall(list{i}(2),list{i}(2),2:end))];
    Y{i,2} = squeeze(pdistall(list{i}(1),list{i}(2),2:end));
end
f = figure;
barError(Y,'groups',{'Within','Between'},'conditions',pairs);
ylabel('Distance in PC space')
%print(f, '-dpng', '-r200', ['D:\Linfan\huddles\updated-figures\lda\HRS-distance.png']);
%% 
pairs = {'AE-PE','AE-AL','AL-PL','PE-PL'}; %active enter, pass enter, ac leave, pass leave
list = {[1,2],[1,3],[3,4],[2,4]}; 
Y = [];
for i = 1:length(pairs)
    Y{i,1} = [squeeze(pdistall(list{i}(1),list{i}(1),2:end));squeeze(pdistall(list{i}(2),list{i}(2),2:end))];
    Y{i,2} = squeeze(pdistall(list{i}(1),list{i}(2),2:end));
end
f = figure;
barError(Y,'groups',{'Within','Between'},'conditions',pairs);
ylabel('Distance in LD space')
%%
function [Y,W] = lda(X,L)
Mdl = fitcdiscr(X,L);
[W, LAMBDA] = eig(Mdl.BetweenSigma, Mdl.Sigma);
lambda = diag(LAMBDA);
[lambda, SortOrder] = sort(lambda, 'descend');
W = W(:, SortOrder);
Y = X*W;
end