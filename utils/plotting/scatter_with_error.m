function f = scatter_with_error(x,y,l)

hold on 
uniqueGroups = unique(l);
h = arrayfun(@(g)scatter(x(l==g), y(l==g),10, 'x'), uniqueGroups);
set(h, 'MarkerEdgeAlpha', 0.4) % set transparency level
set(h, 'MarkerFaceAlpha', 0.4) % set transparency level
%add mean and ste for each group 
for p = 1:length(h)
    f(p) = scatter(mean(x(l==p)),mean(y(l==p)),30,h(p).CData,'filled');
    err1 = nanste(x(l==p)); err2 = nanste(y(l==p));
    errorbar(mean(x(l==p)),mean(y(l==p)),err1,'horizontal','LineStyle','none','Color',h(p).CData,'CapSize',2)
    errorbar(mean(x(l==p)),mean(y(l==p)),err2,'vertical','LineStyle','none','Color',h(p).CData,'CapSize',2)
end

