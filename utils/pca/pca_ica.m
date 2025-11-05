%% pca-ica assembly analysis 
clear
addpath(genpath('D:\Linfan\NeuroPixels\LH_toolbox'))
addpath(genpath('D:\Linfan\NeuroPixels\NP5\analysis-results'))
load('D:\Linfan\NeuroPixels\Data\FA7b.mat');
animal = 'NP7';
behaviors=NP.behaviors;
% save path 
p=['D:\Linfan\NeuroPixels\FamiliarityResults\',animal,'\pca-ica'];
resamp_rate=20;
ras=compressMatrix(NP.raster,1,100/resamp_rate);
ras=halfgaussFilter(ras,0.2*resamp_rate);
bv=compressMatrix(behaviors.bvMat,1,100/resamp_rate);bv=(bv>0.5);
tar=compressMatrix(behaviors.targetMat,1,100/resamp_rate);tar=(tar>0.5);
[ras,bv,tar]=remove_human_interf(ras,bv,tar,behaviors.bvNames);

ras=zscore(ras,[],2);
%% the number of stable dimensions 
figure
[U,V,x,cx,rst1tr,rst1te,rst2tr,rst2te]=stability_dimensions(ras);
plot(cx, '.-')
hold on, plot(xlim, [0 0], 'k--'); hold off
ndim=find(cx>0.5,1, 'last'); 
%% determine the number of stable dimensions by leaving out trials 
figure
% leave one block of trials out stability check 
CC=bwconncomp(tar(1,:));
for f = 1:7 
    % every 4 'other' sessions as test 
idx=CC.PixelIdxList{4*(f-1)+1}(1):CC.PixelIdxList{4*(f)}(end);
[U,V,x,cx(f,:),rst1tr,rst1te,rst2tr,rst2te]=stability_dimensions(ras,'testidx',idx);
end
line_with_errorbar(1,cx, '.-')
hold on, plot(xlim, [0.5 0.5], 'k--'); hold off;xlabel('nDim');ylabel('stability')
ndim=find(mean(cx,1)>0.5,1, 'last'); 
%% run PCA-ICA 
save_path=[p,'\pca_ica_with_reg.png'];
% [~,score]=pca(ras'); % pca on all neurons
% [ic, A, W]=fastica(score(:,1:ndim)'); % ica on the first n pcs
[W,W_o] = fast_ica(ras,ndim);
ic = W'*ras;
invert=(min(ic,[],2)+max(ic,[],2))<0;W(:,invert)=-W(:,invert);
ic = W'*ras;
var_ic=var((W_o'*ras)');
ic_sm=halfgaussFilter(ic,1*resamp_rate);
[colors,colorList] = assignColors(behaviors.bvNames);
[f,ax] = plot_ica(W,ic_sm',bv',behaviors.bvNames,colors,tar',behaviors.targets,NP.depth,NP.clu_reg,NP.regs,'yticklab',round(var_ic,1),'printPath',save_path);
print(f, '-dpng', '-r200',save_path);
%imagesc(ic);colormap(bluewhitered)
figure
% get distribution of score across each 1/4 of signal
time_mat=logical(repelem(eye(4),floor(size(ic,2)/4),1));
stab_ic=cell2mat(arrayfun(@(i) mean(ic(:,time_mat(:,i)),2),1:4,'UniformOutput',0));
plot(stab_ic');xticks(1:4);xlim([0.5 4.5])
%% decode ic by behavior - GLM
% for M1 and M2, take the familiar sessions only 
tar_2=tar;
for i=2:3
    C=bwconncomp(tar(i,:));
    tar_2(2:3,C.PixelIdxList{1})=0;
end
% combine the time of each category then decode behaviors 
bvlist={[3,7,8,9,5],[3,7,8,9,5],[3,7,8,9,5],[3,7,8,9,4,13,17,5]}; 
% for male: approach, sniffing, stand, self-grooming, explore obj,
% social-grooming
% for female: approach, sniffing, stand, self-grooming, explore obj, 
% social-grooming, mount, attempt-mount 
% for pup: approach, sniffing, stand, self-grooming, explore obj, 
% social-grooming
% for obj: approach, exp obj, bite, stand, self-grooming
ic=ic-min(ic,[],2); % remove negative values 
coefall=[];
for n=1:size(ic,1) % component 
    n_var=[0,cumsum(cellfun(@(x) length(x),bvlist))];
    for i=1:4 % MFPO
        time_idx=tar_2(i+1,:);
        X=bv(bvlist{i},time_idx);
        mdl = fitglm(X',ic(n,time_idx)','Distribution','poisson');
        coef = mdl.Coefficients.Estimate;
        coef(mdl.Coefficients.pValue>0.05)=0;
        coefall(n,(n_var(i)+1):n_var(i+1))=coef(2:end);
    end
end
%% plot coefficients 
save_path=[p,'\pca_ica_bv_coef.png'];
[colors,colorList] = assignColors(behaviors.bvNames);
cols=repelem(cell2mat(colors(2:5)'),cellfun(@(x) length(x),bvlist),1);
bvlabels=arrayfun(@(i) behaviors.bvNames(bvlist{i}),1:length(bvlist),'UniformOutput',0);
bvlabels=horzcat(bvlabels{:});
figure 
plot_ic_coef(ic_sm',bv',colors,tar',coefall,bvlabels,'coefcols',cols,'printPath',save_path);