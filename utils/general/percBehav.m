
function pb = percBehav(bvMat)
% bvMat = behavior x time 
    totalT=sum(any(bvMat,1));
    pb=sum(bvMat,2)./totalT;
end































