function dif=difonset(spike,goodonset,after,before,bin)
% the difference in mean activity before and after certain time relative to
% behavioural onsets
% inputs: spikes = (cell,time), goodonset = cell array of onsets for bv, after =
% [start,end] relative to onset, before = [start,end] relative to onset
nb=length(goodonset);nc=size(spike,1);dif=cell(nb,1);
for b =1:nb
    for c=1:nc
    for e=1:length(goodonset{b})
        dif{b}(c,e)=mean(spike(c,goodonset{b}(e)+after(1)/bin:goodonset{b}(e)+after(2)/bin))-mean(spike(c,goodonset{b}(e)+before(1)/bin:goodonset{b}(e)+before(2)/bin));
    end
    end
end