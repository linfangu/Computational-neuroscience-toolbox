function behavior_legend(bvNames,bvColors)
behavs = flip(bvNames,2);
recColorFull = flip(bvColors);
for rect = 1:numel(bvNames)
    rectDraw([0 0.5],rect,(rect+1),recColorFull{rect},0:0.5,0.01);
    text(0.5,(rect+0.5),behavs{rect},'Interpreter','none');
end
ylim([1 numel(behavs)+1]);
yticks([]);
xticks([]);
axis off;
