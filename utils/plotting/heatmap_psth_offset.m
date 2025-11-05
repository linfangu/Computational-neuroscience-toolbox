%% plot heatmap aligned at the end of sniffing 
clear
p='D:\Linfan\NeuroPixels\Data';
load([p,'\MA5b.mat']);
resamp_rate=20;
social_list=[7,8,9]; % any kind of sniffing 
obj_list=[13];
ras=compressMatrix(NP.raster,1,100/resamp_rate);
ras=zscore(ras,[],2);
ras=halfgaussFilter(ras,0.5*resamp_rate);
bv=compressMatrix(NP.behaviors.bvMat,1,100/resamp_rate);bv=(bv>0.5);
tar=compressMatrix(NP.behaviors.targetMat,1,100/resamp_rate);tar=(tar>0.5);
%% rank neurons based on activity change relative to offset of sniffing 
time_wd = [-2 2]; % two seconds before and after offset (defaut)
for t_idx=1:3
[A{t_idx},ind{t_idx},offsets{t_idx},trial_n(t_idx)]=first_beh_offset(tar,ras,bv,t_idx,social_list);
end
t_idx=4;
[A{t_idx},ind{t_idx},offsets{t_idx},trial_n(t_idx)]=first_beh_offset(tar,ras,bv,t_idx,obj_list);
%% plot traces
save_path='D:\Linfan\NeuroPixels\NP5\analysis-results\peth\offsets';
targetlist={'male','female','pup','object'};
idx=[7,8,9,13,3,10,19,23]; % behaviors to plot on the top
[colors,~] = assignColors(NP.behaviors.bvNames);
PETH_by_order(A,ind,targetlist,'clim',[-1,2],'nbouts',trial_n,'colors',colors(idx),'bvmat',bv(idx,:),'onsets',offsets,'output_path',save_path,'unit',[NP.depth,NP.cls_lab],'regs',NP.clu_reg,'regname',NP.regs)
