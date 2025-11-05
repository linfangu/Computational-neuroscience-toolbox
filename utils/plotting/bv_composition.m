function [k]=bv_composition(colors,bv,timematrix,time_bef,time_aft,sample_rate,options)
% calculate cumulative behavioral composition for certain time (probability across multiple trials) and plot as shaded colors
% bv: behavior by time 
% onsets: start of each trial/bout 
% time_bef/time_aft: the time period taken before and after onsets to
% calculate percentage at each time bin 
arguments
    colors
    bv
    timematrix
    time_bef
    time_aft
    sample_rate
    options.onsets = []
end
nbv=size(bv,1);
% if two bv happen at the same time, take the latter one 
for i = 1:size(bv,1)-1
    bv(i,any(bv(i+1:end,:),1)) = 0;
end
if isempty(options.onsets)
    C=bwconncomp(timematrix);
    onsets = cellfun(@(i) i(1),C.PixelIdxList) + time_bef*sample_rate; % start of the time taken plus the time before behavior onset 
else
    onsets = options.onsets;
end
nbout=length(onsets);
t=zeros(nbv,length(round(onsets(1) - time_bef*sample_rate):round(onsets(1) + time_aft*sample_rate)));
for s=1:nbout
    t=t+bv(:,round(onsets(s) - time_bef*sample_rate):round(onsets(s) + time_aft*sample_rate));
end

t(end+1,:)=nbout-sum(t,1);% other
k=t./nbout;
k=cumsum(k);
k=[zeros(1,size(k,2));k];
%% shade areas 
x=round(-time_bef*sample_rate)/sample_rate:1/sample_rate:round(time_aft*sample_rate)/sample_rate;
for b=1:nbv
y1=k(b+1,:);y2=k(b,:);   % vector of upper & lower boundaries
patch([x fliplr(x)], [y1 fliplr(y2)], colors{b})
end 
xlim([-time_bef time_aft])
%xlabel('t')