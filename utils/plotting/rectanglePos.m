
% Weizhe's function

function rectPos = rectanglePos(arrayIn)
k = 0;
rectPos = [];
arrayUnique = unique(arrayIn);
arrayUnique = arrayUnique(arrayUnique~=0);
for i = 1:length(arrayUnique)
    CC = bwconncomp(arrayIn == arrayUnique(i));
    for j = 1:CC.NumObjects
        k = k + 1;
        rectPos(k, 1) = CC.PixelIdxList{j}(1); % left
        rectPos(k, 2) = CC.PixelIdxList{j}(end)-CC.PixelIdxList{j}(1)+1; % width
        rectPos(k, 3) = arrayIn(CC.PixelIdxList{j}(1)); % value
    end
end

return