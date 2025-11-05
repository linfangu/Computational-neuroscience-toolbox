function rectBvplot(bv,cols)
% bv in bv x time
for b = 1:size(bv,1)

    huAnn = bv(b,:);
    huAnnRect = rectanglePos(huAnn);
    rectDraw(huAnnRect, 0, 20, cols{b}, 1:length(huAnn), 0.01);
    yticks([])
end