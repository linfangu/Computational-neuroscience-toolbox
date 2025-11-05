function pl = heatplot_with_num(data,options)
arguments
    data
    options.percentage logical = 0
    options.ntotal = []
    options.clim_perc = [] % e.g. [0 0.5]
    options.decimal_digit = 2
    options.colorbyperc logical = 0
    options.std = []
    options.background logical = 0
    options.label = []
end
%f = figure;
[N2,N1]=size(data);
x = repmat(1:N1,N2,1); % generate x-coordinates
y = repmat((1:N2)',1,N1); % generate y-coordinates
% Generate Labels
if options.percentage
    p=100*data./options.ntotal;
    p(isnan(p)) = 0;
    t=arrayfun(@(i) sprintf('%d(%.2g%%)',data(i),p(i)),1:numel(data),'UniformOutput', false);
else
    t = num2cell(data); % extract values into cells
    t = cellfun(@(i) num2str(i,['%.',num2str(options.decimal_digit),'f']), t, 'UniformOutput', false); % convert to string
end
% Draw Image and Label Pixels
if options.colorbyperc
    pl = imagesc(p);
else
    pl = imagesc(data);
end

if ~isempty(options.std)
    std = options.std(:);
    t = t(:);
    t = arrayfun(@(i) [t{i},char(177),num2str(std(i),'%.2f')],1:length(t),'UniformOutput',0);
end
if options.background
    text(x(:), y(:), t, 'HorizontalAlignment', 'Center','FontSize',8,'BackgroundColor',[1 1 1 0.5]);
else
    text(x(:), y(:), t, 'HorizontalAlignment', 'Center','FontSize',8);
end

if ~isempty(options.clim_perc)
    caxis(options.clim_perc*100)
end
if ~isempty(options.label)
    xticks(1:length(options.label)); xticklabels(options.label);
    yticks(1:length(options.label)); yticklabels(options.label);
end