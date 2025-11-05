function spike_reg_plot(st,clu,options)
% inputs: st = spike time vecctor, clu = cluster ID vector 
arguments 
    st
    clu
    options.Yregion =[] % Yregions: y coordinates of brain regions
    options.depth = [] % default is by cluster id or input depth mat: two columns - clu id and clu depth
    options.color = 'rand' % random color or color by group (GOOD/MUA)
    options.group
end
unic=unique(clu);
cluidx=arrayfun(@(i) find(clu==unic(i)),1:length(unic),'UniformOutput',false); % spike index for each clu
if ~isempty(options.depth)
    cluy=arrayfun(@(i) options.depth(options.depth(:,1)==unic(i),2),1:length(unic));
end
figure 
if ~isempty(options.Yregion)
    subplot(1,10,1)
    % plotting region names 
end
if strcmp(options.color,'rand')
    cmap=rand(length(unic), 3)*0.8;
else
    cmap=repmat([0 0.4470 0.7410],length(unic), 1);
    good=options.group{1}(options.group{2}=='good');
    cmap(good,:)=repelem([0.8500 0.3250 0.0980],length(good),1);
end
for b = 1:length(unic)
    if isempty(options.depth)
        plot(st(cluidx{b}),b, '|','MarkerSize',1,'Color',cmap(b,:));
    else
        plot(st(cluidx{b}), cluy(b), '|','MarkerSize',1,'Color',cmap(b,:));
    end
    hold on;
end  
xlabel('t(s)')
if isempty(options.depth)
    ylabel('cluster')
else
    ylabel('depth')
end