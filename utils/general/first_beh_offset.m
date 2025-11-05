function [O,ind,snif_t,trial_n]=first_beh_offset(tarmat,rasmat,bvmat,t_idx,bv_idx,options)
% inputs: tar = target matrix (tar x time); ras = raster (neu x time)
% bv = bv matrix (bv/sniffing x time), t_idx (the targer chosen - 1 to 4 for M,F,P)
% time_wd = time window taking ([before,after]), 
% note: target matrix has first row as others, so row index is t_idx+1
% output is M (neuron,time, (trial)) if no trial dimension M is mean of sessions,unsorted, ind (neurons sorted by changed of
% acticity)used in plots, snif_t = array of time of first bv (sniff)
arguments
    tarmat
    rasmat
    bvmat
    t_idx
    bv_idx
    options.trial_n = [] % take the first n trials 
    options.time_wd = [-2 2]
    options.subtract logical = 1
    options.outputmean logical = 1
    options.subtract_wd=[0.5,1.5]
    options.sample_rate= 20
    options.plot logical =true
end
resamp_rate=options.sample_rate;
time_wd=options.time_wd;
targetlist={'male','female','pup','object'};
CC=bwconncomp(tarmat(t_idx+1,:));
A=[];pre=time_wd(1);post=time_wd(2);snif_t=[];
c=0;
if isempty(options.trial_n)
    options.trial_n=CC.NumObjects;
end
trial_n=options.trial_n;
for i = 1:options.trial_n
    bv_t=bvmat(bv_idx,CC.PixelIdxList{i}); %  behaviors during this session
    if isempty(find(any(bv_t,1), 1))
        continue
    end
    c=c+1;
    sniftime=any(bv_t,1);
    snifoffsets = find((sniftime(2:end-2*options.sample_rate)-sniftime(1:end-2*options.sample_rate-1))==-1)+1;
    id=arrayfun(@(j) ~any(sniftime(snifoffsets(j):snifoffsets(j)+2*options.sample_rate)),1:length(snifoffsets));
    snifoffsets=snifoffsets(id);
    snif_t(c)=CC.PixelIdxList{i}(1)+snifoffsets(1)-1;
    A(:,:,c)=rasmat(:,snif_t(c)+pre*resamp_rate:snif_t(c)+post*resamp_rate);
    % normalize to the mean of 1.5-0.5s before behavioral onset 
    if options.subtract
        A(:,:,c)=A(:,:,c)-mean(A(:,(abs(pre)+options.subtract_wd(1))*resamp_rate:(abs(pre)+options.subtract_wd(2))*resamp_rate,c),2);
    end
end
D=squeeze(mean(mean(A(:,abs(pre)*resamp_rate+1:end,:),2)-mean(A(:,1:abs(pre)*resamp_rate,:),2),3));
[~,ind]=sort(D,'ascend'); M=mean(A,3);
if options.outputmean
    O=M;
else
    O=A;
end
if options.plot
figure 
ni=10;
for i=1:ni
subplot(ni,2,2*i) % 10 top neurons 
imagesc(pre:1/resamp_rate:post,1:size(A,3),squeeze((A(ind(i),:,:)))');yticks([]);
% colormap(redblue(100))%ax=gca;
if i~=ni;xticks([]);end
end
subplot(ni,2,1:2:(2*ni-1)) % all neurons sorted 
imagesc(pre:1/resamp_rate:post,1:size(A,1),M(ind,:))
title(sprintf('Sniffing offsets to %s',targetlist{t_idx}))
end
% colormap(redblue(100))
% ax=gca;ax.CLim=([-max(abs(A(:))) max(abs(A(:)))]);