%% Run ROC analysis for miniscope neural imaging and plot results 
clear
addpath(genpath('D:\Linfan\NeuroPixels\LH_toolbox'))
load('D:\Linfan\cooperation\miniscope_new\E_compiled_17_pairs.mat') 
save_path = 'D:\Linfan\cooperation\miniscope_new\roc\';
%%
for p = 1:length(E)
    for a = 1:2
        fr = E{p}{a}.fr;
        ca = E{p}{a}.SpikeTraces; 
        ca = zscore(ca);
        bv = E{p}{a}.bvMat;
        bvname = E{p}{a}.bvNames;
        eve = E{p}{a}.events;
        evename = E{p}{a}.event_names;
        session = E{p}{a}.session;
        animalid = E{p}{a}.animalID;
        date = E{p}{a}.date;
        % save path
        path=[save_path,date,'\',animalid];
        mkdir(path)
        
        % the list of behavior for roc
        rocname = {'other','correct-poke','init-poke','foll-poke','prox-miss-mesh','dist-miss-mesh','miss-opaque','correct-opaque','drink','reward-drink','interaction','approach-mesh','approach-opaque','waiting'};
        if a == 1
            bv(:,25) = bv(:,7)&session(:,1); % mesh dist miss
            bv(:,26) = bv(:,7)&session(:,2); % opaque miss
            bv(:,27) = bv(:,5)&session(:,1); % mesh appr
            bv(:,28) = bv(:,5)&session(:,2); % opaque appr
            bv(:,29) = eve(:,9); % drink
            bv(:,30) = eve(:,10); % rew-drink
            bv(:,31) = (bv(:,19)|bv(:,20))&session(:,2); % opaque correct
            bv(:,32) = (bv(:,19)|bv(:,20))&session(:,1); % mesh correct
            bv(:,19) = bv(:,19)&session(:,1); % mesh ini
            bv(:,20) = bv(:,20)&session(:,1); % mesh foll
            bvlist = [15,32,19,20,4,25,26,31,29,30];
        else
            bv(:,25) = bv(:,24)&session(:,1); % mesh dist miss
            bv(:,26) = bv(:,24)&session(:,2); % opaque miss
            bv(:,27) = bv(:,5)&session(:,1); % mesh appr
            bv(:,28) = bv(:,5)&session(:,2); % opaque appr
            bv(:,29) = eve(:,9); % drink
            bv(:,30) = eve(:,10); % rew-drink
            bv(:,31) = (bv(:,21)|bv(:,22))&session(:,2); % opaque correct
            bv(:,32) = (bv(:,21)|bv(:,22))&session(:,1); % mesh correct
            bv(:,21) = bv(:,21)&session(:,1); % mesh ini
            bv(:,22) = bv(:,22)&session(:,1); % mesh foll
            bvlist = [15,32,21,22,23,25,26,31,29,30];
        end
        
        % timewindow for poke 
        window = [-round(0.1*fr),round(0.1*fr)];
        for b = 2:8
            cc = bwconncomp(bv(:,bvlist(b)));
            for i = 1:cc.NumObjects
                if cc.PixelIdxList{i}(1)+window(1)>0 && cc.PixelIdxList{i}(1)+window(2)<length(bv)
                bv(cc.PixelIdxList{i}(1)+window(1):cc.PixelIdxList{i}(1)+window(2),bvlist(b)) = 1;
                end
            end
        end
        
        % add social behaviors 
        bv(:,33) = E{p}{a}.waiting_appr; % wait
        bvlist = [bvlist,6,27,28,33];
        % exclude overlap
        [bv(:,33),bv(:,27),bv(:,6)] = excl_ovp(bv(:,33),bv(:,27),bv(:,6),fr);
        subplot(2,1,2)
        % fix other 
        bv(:,15) = all([~any(bv(:,bvlist(2:end)),2),~any(eve,2),~session(:,3)],2);
        rocmat = bv(:,bvlist);
        behlist=2:size(rocmat,2);
        % ROC for specific behavior vs no behavior (other)
        rocall=roc_all(ca',rocmat','bvlist',behlist,'negative',1,'path',[path,'\roc_cleanbv.mat'],'rocname',rocname);
        disp([animalid,cell2mat(rocname(rocall.bvlist))])
    end
end
%% plot event triggered average - correct poke vs reward drink 
bv_d = [1,5,6]; % correct, miss-mesh, miss-opaque
psth_all = cell(length(bv_d),length(bv_d),2);
auroc = cell(length(bv_d),2);
fr_std = E{1}{1}.fr;
time_wd = [-3 3]; %
x_std = time_wd(1):1/E{1}{1}.fr:time_wd(2);
for p = 1:length(E)
   for a = 1:2
        animalid = E{p}{a}.animalID; 
        date = E{p}{a}.date;   
        load([save_path,date,'\',animalid,'\roc_cleanbv.mat'])
        fr = E{p}{a}.fr;
        ca = E{p}{a}.SpikeTraces;
        ca = zscore(ca);
        behlist = rocall.bvlist;
        sig_sp = rocall.auc<0.5 & rocall.pvalue<0.05;
        sig_ac = rocall.auc>0.5 & rocall.pvalue<0.05;
        M = [];
        
        for b = 1:length(bv_d)

            subtract_wd = [];
            [~,~,~,M{b},~,nbout(b)] = psth_onset(ca,rocall.rocmat(behlist(bv_d(b)),:),time_wd,1,fr,'clean_bv_time',[],'subtract_wd',subtract_wd,'windowend','all','min_len',0);
        end
        x = [round(time_wd(1)*fr)/fr:1/fr:round(time_wd(2)*fr)/fr];
        if fr~=fr_std
            M = match_fr(M,x,x_std);
        end
        psth = cell(length(bv_d),length(bv_d),2);
        for b = 1:length(bv_d)
            sig_act_all = find(sig_ac(bv_d(b),:)&~any(sig_ac(bv_d(setdiff(1:length(bv_d),b)),:),1));
            sig_sup_all = find(sig_sp(bv_d(b),:)&~any(sig_sp(bv_d(setdiff(1:length(bv_d),b)),:),1));
            %sig_act_all = find(sig_ac(bv_d(b),:));
            %sig_sup_all = find(sig_sp(bv_d(b),:));
            auroc{b,1} = [auroc{b,1},rocall.auc(bv_d(b),sig_act_all)];
            auroc{b,2} = [auroc{b,2},rocall.auc(bv_d(b),sig_sup_all)];
            for i = 1:length(bv_d)
                psth{b,i,1} = [psth{b,i,1};M{i}(sig_act_all,:)];
                psth{b,i,2} = [psth{b,i,2};M{i}(sig_sup_all,:)];
                psth_all{b,i,1} = [psth_all{b,i,1};M{i}(sig_act_all,:)];
                psth_all{b,i,2} = [psth_all{b,i,2};M{i}(sig_sup_all,:)];
            end
        end
    end
end
f = figure; set(f,'PaperPosition',[0 0 12 8])
titles = rocall.rocname(behlist(bv_d));
cols = colororder;
plot_eva(f,cols,titles,titles,psth_all,nbout,x_std,[save_path],'eva-poke-drink')
%% plot heatmap of top neurons 
ncell = 10;
cols = [0 0.4470 0.7410;0.4940 0.1840 0.5560;0.8500 0.3250 0.0980;[57, 181, 74]/255];
titles = rocall.rocname(rocall.bvlist(bv_d));
x = time_wd(1):1/fr:time_wd(2);
plot_top_heatplot(cols,titles,psth_all,auroc,x_std,save_path,[titles{2},'-heatplot'],ncell,'dif');

function M = match_fr(M,x,x_std)
for i = 1:length(M)
    M{i} = interpn(x,M{i}',x_std);
end
end
function plot_eva(f,cols,celltitles,bvtitles,psth_all,nbout,x,savepath,name)
for i = 1:2
    for j = 1:length(celltitles)
        subplot(2,length(celltitles),length(celltitles)*(i-1)+j)
        for k = 1:length(bvtitles)
            mat = movmean(psth_all{j,k,i},5,2,'omitnan');
            mean_trace = mean(mat,1,'omitnan');
            ste_trace = nanste(mat,1);
            pl(k) = plot(x,mean_trace,'Color',cols(k,:));
            xlabel('Time(s)');ylabel('Spike Rate');title([celltitles{j},' cells,nc=',num2str(size(psth_all{j,k,i},1)),'nb=',num2str(nbout(j))]); box off
            hold on
            curve1 = mean_trace + ste_trace;
            curve1(isnan(curve1)) = 0;
            curve2 = mean_trace - ste_trace;
            curve2(isnan(curve2)) = 0;
            fill([x, fliplr(x)], [curve1, fliplr(curve2)],cols(k,:),'FaceAlpha',0.2,'LineStyle','none');
            ylim([-0.2 0.5]);xlim([-3 3]);
        end
        legend(pl,bvtitles,'Box','off')
    end
end
print(f, '-dpng', '-r200',[savepath,'\',name,'.png']);
savefig(f,[savepath,'\',name,'.fig'])
end

function [wait,int,appr] = excl_ovp(wait,int,appr,fr) 
    cc = bwconncomp(int);
    for i = 1:cc.NumObjects
        if any(wait(cc.PixelIdxList{i}(1)-min(cc.PixelIdxList{i}(1)-1,round(2*fr)):cc.PixelIdxList{i}(end)))
            int(cc.PixelIdxList{i}) = 0;
        end
    end
    cc = bwconncomp(appr);
    for i = 1:cc.NumObjects
        if any(wait(cc.PixelIdxList{i}(1)-min(cc.PixelIdxList{i}(1)-1,round(2*fr)):cc.PixelIdxList{i}(end)))
            appr(cc.PixelIdxList{i}) = 0;
        end
        if any(int(cc.PixelIdxList{i}(1)-min(cc.PixelIdxList{i}(1)-1,round(2*fr)):cc.PixelIdxList{i}(end)))
            appr(cc.PixelIdxList{i}) = 0;
        end
    end
end

function plot_top_heatplot(cols,titles,psth_all,auroc,x,savepath,name,ncell,sortby)
f = figure; set(f,'PaperPosition',[0 0 8 8])
for b = 1:length(titles)
    if strcmp(sortby,'dif')
    dif1 = mean(psth_all{b,b,1}(:,x>=0&x<0.5),2) - mean(psth_all{b,b,1}(:,x<-1),2);
    dif2 = mean(psth_all{b,b,2}(:,x>=0&x<0.5),2) - mean(psth_all{b,b,2}(:,x<-1),2);
    [~,idx1] = sort(dif1,'descend');
    [~,idx2] = sort(dif2,'ascend');
    elseif strcmp(sortby,'auroc')
    [~,idx1] = sort(auroc{b,1},'descend');
    [~,idx2] = sort(auroc{b,2},'ascend');
    end
    for i = 1:size(psth_all,2)
        psth_all{b,i,1} = psth_all{b,i,1}(idx1(1:ncell),:) ;
        psth_all{b,i,2} = psth_all{b,i,2}(idx2(1:ncell),:) ;
    end
end
tiledlayout(size(psth_all,2),length(titles),'TileSpacing','compact')
for j = 1:size(psth_all,2)
for i = 1:length(titles)
    nexttile
    imagesc(x,1:ncell,psth_all{i,j,1}); caxis([-5 5]); colorbar
    colormap(bluewhitered)
end
end
print(f, '-dpng', '-r200',[savepath,'\',name,'.png']);
savefig(f,[savepath,'\',name,'.fig'])
end