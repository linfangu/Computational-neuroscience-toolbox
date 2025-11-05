function plot_reg_on_probe(depthlim,regNames,colors,options)
arguments
    depthlim
    regNames
    colors
    options.ylim = []
    options.ncluster = [] % number of cluster each region 
end
if ~isempty(options.ylim)
depthlim(end) = options.ylim(2);
end
for rect = 1:numel(regNames)
    rectDraw([0 0.5],depthlim(rect),depthlim(rect+1),colors{rect},0:0.5,0.01); % 0 depth is at the bottom
    if isempty(options.ncluster)
        text(0.1,(depthlim(rect)+depthlim(rect+1))/2,regNames{rect},'Interpreter','none');
    else
        text(0.1,(depthlim(rect)+depthlim(rect+1))/2,[regNames{rect},',n=',num2str(options.ncluster(rect))],'Interpreter','none');
    end
end
if ~isempty(options.ylim)
    ylim(options.ylim)
else
    ylim([0 depthlim(end)]);
end
yticks([]);
xticks([]);
axis off;
