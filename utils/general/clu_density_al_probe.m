function sig_depth=clu_density_al_probe(depth,clusters,options)
% plot the density of selected clusters along the depth of the probe 
arguments
    depth % 1d array depth of all units 
    clusters % index to selected clusters (unit x each col is a different selection)
    options.smoothing = 0.2 % mm for moving average smoothing 
    options.xticklabel = {'M','F','P','O'}
end
bin=20;
sig_depth=zeros(max(depth)/bin,size(clusters,2));
for i=1:max(depth)/bin
    idx_clu=(depth>=(i-1)*bin&depth<i*bin);
    if sum(idx_clu)>0
        sig_depth(i,:)=sum(clusters(idx_clu,:),1)./sum(idx_clu); % percentage significance
    end
end
ave_sig=cell2mat(arrayfun(@(c) smooth(sig_depth(:,c),options.smoothing/bin),1:size(clusters,2),'UniformOutput',false)); % 1mm smoothing
imagesc(1:size(clusters,2),0:bin/1000:length(ave_sig)*bin/1000,flip(ave_sig,1));colorbar
xticks(1:size(clusters,2));ylabel('depth (from top)');xticklabels(options.xticklabel);
