function p=subplot_calculator(r,c,range_r,range_c)
% calculate the index to subplots according to which rows and cols in the
% plot to take 
idx=1:r*c;
idx=reshape(idx,c,r)';
p=idx(range_r,range_c);
p=p(:);