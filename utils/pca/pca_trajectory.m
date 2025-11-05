%% take the first social behavior/obj exploration of each presentation
clear
p='E:\Linfan\HannaNP\NP5\analysis-results';
load([p,'\behavior.mat'])
load([p,'\NP5.mat'])
resamp_rate=10;
social_list=[2,3,4,6,7,8,9,11,12,15,16,21,22,24,25]; % social behavior
obj_list=[3,13,17];
ras=compressMatrix(NP.raster,1,100/resamp_rate);
% ras=halfgaussFilter(ras,0.2*resamp_rate);
% smooth every 5s
ras=cell2mat(arrayfun(@(i) movmean(ras(i,:)',5*resamp_rate),1:size(ras,1),'UniformOutput',0))';
ras=zscore(ras,[],2);
bv=compressMatrix(behaviors.bvMat,1,100/resamp_rate);bv=(bv>0.5);
tar=compressMatrix(behaviors.targetMat,1,100/resamp_rate);tar=(tar>0.5);
[ras,bv,tar]=remove_human_interf(ras,bv,tar,behaviors.bvNames);
time_wd = [-2 60];
%% pca on average and project single trials on the pcs
A=[];M=[];n_trial=[];
for t_idx=1:3 % male,female,pup
    [D,~,~,st]=first_beh_in_sessions(tar,ras,bv,t_idx,social_list,'plot',0,'outputmean',0,'time_wd',time_wd,'sample_rate',resamp_rate);
    A=cat(3,A,D);n_trial(t_idx)=st;
    M=cat(2,M,squeeze(mean(D,3)));
end
t_idx=4; % object
[D,~,~,st]=first_beh_in_sessions(tar,ras,bv,t_idx,obj_list,'plot',0,'outputmean',0,'time_wd',time_wd,'sample_rate',resamp_rate);
A=cat(3,A,D);M=cat(2,M,squeeze(mean(D,3)));n_trial(t_idx)=st;
% A_conc=reshape(A,size(ras,1),[]); % first dimension comes first
[coeff,score,~,~,~,mu] = pca(M');
%% plotting mean and single trial traces
figure
cols=[0 0.4470 0.7410;0.8500 0.3250 0.0980;0.9290 0.6940 0.1250;0.4940 0.1840 0.5560];
time = [0 10 20 30 60];
time_str = {'0','10','20','30','60'};
subplot(1,2,1)
for i=1:4
    plot3(score((i-1)*size(A,2)+1:i*size(A,2),1),score((i-1)*size(A,2)+1:i*size(A,2),2),score((i-1)*size(A,2)+1:i*size(A,2),3))
    hold on
    mark=resamp_rate*(time-time_wd(1));
    xt = score((i-1)*size(A,2)+mark,1);
    yt = score((i-1)*size(A,2)+mark,2);
    zt = score((i-1)*size(A,2)+mark,3);
    text(xt,yt,zt,time_str,'Color',0.4*(cols(i,:)),'VerticalAlignment','bottom')
end
xlabel('PC1');ylabel('PC2');zlabel('PC3');
legend({'M','F','P','O'})
subplot(1,2,2)
trial_idx=[0 cumsum(n_trial)];
for i=1:4
    for j=1:n_trial(i)
        proj_trace=(squeeze(A(:,:,trial_idx(i)+j))'-mu)*coeff;
        plot3(proj_trace(:,1),proj_trace(:,2),proj_trace(:,3),'Color',cols(i,:));
        xlabel('PC1');ylabel('PC2');zlabel('PC3');
        hold on
    end
end
%% 2-D plot
time = [0 10 20 30 60];
time_str = {'0','10','20','30','60'};
comb={[1,2],[1,3],[2,3]};
for j=1:3
    subplot(1,3,j)
    for i=1:4
        plot(score((i-1)*size(A,2)+1:i*size(A,2),comb{j}(1)),score((i-1)*size(A,2)+1:i*size(A,2),comb{j}(2)))
        hold on
        mark=resamp_rate*(time-time_wd(1));
        xt = score((i-1)*size(A,2)+mark,comb{j}(1));
        yt = score((i-1)*size(A,2)+mark,comb{j}(2));
        text(xt,yt,time_str,'Color',0.4*(cols(i,:)),'VerticalAlignment','bottom')
    end
    xlabel(sprintf('PC%d',comb{j}(1)));ylabel(sprintf('PC%d',comb{j}(2)));
    legend({'M','F','P','O'},'Location','best')
end
%% PCA trajectory for different brain regions - projected
cols=[0 0.4470 0.7410;0.8500 0.3250 0.0980;0.9290 0.6940 0.1250;0.4940 0.1840 0.5560];
time = [0 10 20 30 60];
time_str = {'0','10','20','30','60'};
subplot(2,5,1)
for i=1:4
    plot(score((i-1)*size(A,2)+1:i*size(A,2),1),score((i-1)*size(A,2)+1:i*size(A,2),2))
    hold on
    mark=resamp_rate*(time-time_wd(1));
    xt = score((i-1)*size(A,2)+mark,1);
    yt = score((i-1)*size(A,2)+mark,2);
    text(xt,yt,time_str,'Color',0.4*(cols(i,:)),'VerticalAlignment','bottom')
end
legend({'M','F','P','O'},'Location','best');title('all')
reg_idx=unique(NP.clu_reg);
for j = 1:length(reg_idx)
    idx=NP.clu_reg==reg_idx(j);
    Y=M(idx,:)'*coeff(idx,:);
    subplot(2,5,j+1)
    for i = 1:4
        plot(Y((i-1)*size(A,2)+1:i*size(A,2),1),Y((i-1)*size(A,2)+1:i*size(A,2),2))
        hold on
        mark=resamp_rate*(time-time_wd(1));
        xt = Y((i-1)*size(A,2)+mark,1);
        yt = Y((i-1)*size(A,2)+mark,2);
        text(xt,yt,time_str,'Color',0.4*(cols(i,:)),'VerticalAlignment','bottom');
    end
    title([NP.regs{reg_idx(j)},sprintf(',n=%d',sum(idx))])
end
%% PCA trajectory for different regions separately
%plotting mean and single trial traces
cols=[0 0.4470 0.7410;0.8500 0.3250 0.0980;0.9290 0.6940 0.1250;0.4940 0.1840 0.5560];
time = [0 10 20 30 60];
time_str = {'0','10','20','30','60'};
reg_idx=unique(NP.clu_reg);
figure
subplot(2,5,1)
for i=1:4
    plot(score((i-1)*size(A,2)+1:i*size(A,2),1),score((i-1)*size(A,2)+1:i*size(A,2),2))
    hold on
    mark=resamp_rate*(time-time_wd(1));
    xt = score((i-1)*size(A,2)+mark,1);
    yt = score((i-1)*size(A,2)+mark,2);
    text(xt,yt,time_str,'Color',0.4*(cols(i,:)),'VerticalAlignment','bottom');
end
legend({'M','F','P','O'});title('All')
for j = 1:length(reg_idx)
    subplot(2,5,j+1)
    idx=NP.clu_reg==reg_idx(j);
    [coeff_,score_,~,~,~,mu] = pca(M(idx,:)');
    for i=1:4
        plot(score_((i-1)*size(A,2)+1:i*size(A,2),1),score_((i-1)*size(A,2)+1:i*size(A,2),2))
        hold on
        mark=resamp_rate*(time-time_wd(1));
        xt = score_((i-1)*size(A,2)+mark,1);
        yt = score_((i-1)*size(A,2)+mark,2);
        text(xt,yt,time_str,'Color',0.4*(cols(i,:)),'VerticalAlignment','bottom')
    end
    xlabel('PC1');ylabel('PC2');title([NP.regs{reg_idx(j)},sprintf(',n=%d',sum(idx))])
end
%% edit brain regions - remove or merge the ones with small numbers
reg_mat=NP.clu_reg==[1:length(NP.regs)]';regname=NP.regs;
% merge acc, mpfc, cc
reg_mat(end+1,:)=any(reg_mat([2,3,4],:),1);regname(end+1)="acc/mpfc/cc";
% merge mpoa, lpo
reg_mat(end+1,:)=any(reg_mat([7,8],:),1);regname(end+1)="lpo/mpoa";
% remove m2 and cc
reg_mat([1,4],:)=[];regname([1,4])=[];
%% compare first two PC at 20s after social interaction for different brain regions, controlling cell number
cols=[0 0.4470 0.7410;0.8500 0.3250 0.0980;0.9290 0.6940 0.1250;0.4940 0.1840 0.5560];
time = 20; ncell=30;
figure
subplot(2,5,1)
rand_idx=randperm(size(M,1));
[coef,score,~,~,~,mu] = pca(M(rand_idx(1:ncell),:)'); % pca on all
for i=1:4
    for j=1:n_trial(i)
        proj_trace=(squeeze(A(rand_idx(1:ncell),size(A,2)-(time_wd(2)-time)*resamp_rate,trial_idx(i)+j))'-mu)*coef;
        plot(proj_trace(1),proj_trace(2),'.','Color',cols(i,:),'MarkerSize',10);
        xlabel('PC1');ylabel('PC2');
        hold on
    end
end
title(sprintf('All,%d units',ncell))
for r = 1:size(reg_mat,1)
    idx=find(reg_mat(r,:));
    if length(idx)<ncell
        continue
    end
    subplot(2,5,r+1)
    rand_idx=randperm(length(idx));
    [coef,score,~,~,~,mu] = pca(M(idx(rand_idx(1:ncell)),:)');
    for i=1:4
        for j=1:n_trial(i)
            proj_trace=(squeeze(A(idx(rand_idx(1:ncell)),size(A,2)-(time_wd(2)-time)*resamp_rate,trial_idx(i)+j))'-mu)*coef;
            plot(proj_trace(1),proj_trace(2),'.','Color',cols(i,:),'MarkerSize',10);
            xlabel('PC1');ylabel('PC2');
            hold on
        end
    end
    title(regname{r})
end
%% NOT USED pca trajectory
% A=[];
% for t_idx=1:3 % male,female,pup
% [D,~,~]=first_beh_in_sessions(tar,ras,bv,t_idx,social_list,'plot',0,'outputmean',1,'time_wd',time_wd);
% A=cat(3,A,D);
% end
% t_idx=4; % object
% [D,~,~]=first_beh_in_sessions(tar,ras,bv,t_idx,obj_list,'plot',0,'outputmean',1,'time_wd',time_wd);
% A=cat(3,A,D);
% %A_conc=reshape(A,size(ras,1),[]); % first dimension comes first
% [coeff,score,~,~,~,mu] = pca(A_conc');
% % score_trial=reshape(score',size(A));
% % plotting mean of all trials
% figure
% for i=1:4
% plot(squeeze(mean(score_trial(1,:,4*(i-1)+1:4*(i-1)+4),3)),squeeze(mean(score_trial(2,:,4*(i-1)+1:4*(i-1)+4),3)))
% hold on
% end
% legend({'M','F','P','O'})
% % plotting each trial
% figure
% cols=[0 0.4470 0.7410;0.8500 0.3250 0.0980;0.9290 0.6940 0.1250;0.4940 0.1840 0.5560];
% for i=1:4
% plot(squeeze(score_trial(1,:,4*(i-1)+1:4*(i-1)+4)),squeeze(score_trial(2,:,4*(i-1)+1:4*(i-1)+4)),'Color',cols(i,:));
% hold on
% end
% legend({'M','F','P','O'});
%% run tensor component analysis
% 3-D data (neurons x time x trials)
addpath(genpath('E:\Linfan\tensor_toolbox-v3.2.1'))
model = cp_als(tensor(A), 4); % fit CP model with 4 components
cols=[0 0.4470 0.7410;0.8500 0.3250 0.0980;0.9290 0.6940 0.1250;0.4940 0.1840 0.5560];
col=repelem(cols,n_trial,1);cc{3,1}=col;
viz_ktensor(model,'Plottype',{'bar','line','scatter'},'Modetitles',{'neurons','time','trials'},'Plotcolors',cc) % produces a nice plot for you
% plot trial scores for the first 3 components
figure
scatter3(model.U{3}(:,1),model.U{3}(:,2),model.U{3}(:,3), 10, col, 'filled');xlabel('TC1');ylabel('TC2');zlabel('TC3');