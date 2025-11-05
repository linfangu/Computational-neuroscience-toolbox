function difrand=shiftdifonset(spike,goodonset,after,before,bin,nshift)
% randomly shift data and get a null distribution of the difference before and after
% behavior onset 
% [start,end] relative to onset, before = [start,end] relative to onset
% output: difrand{bv}(cell,epoch,shuffle)
shift = randi([2/bin,size(spike,2)-2/bin],1,nshift);
nb=length(goodonset);nc=size(spike,1);difrand=cell(nb,1);
for b =1:nb
    for i=1:nshift
    shifted=circshift(spike,shift(i),2);
    for c=1:nc
        for e=1:length(goodonset{b})
            difrand{b}(c,e,i)=mean(shifted(c,goodonset{b}(e)+after(1)/bin:goodonset{b}(e)+after(2)/bin))-mean(shifted(c,goodonset{b}(e)+before(1)/bin:goodonset{b}(e)+before(2)/bin));
        end
    end
    end
end