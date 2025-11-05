
% Weizhe's function

function rec = rectDraw(pos, level, height, colr, rowRange, edgeWidth)
if size(pos, 2) > 1
    if isempty(colr)
        colorRect = {[0.5 0.5 0.5]; [1.0 0.7 0.7]; [0.7 0.7 1.0]; [0 1 0]};
        for i = 1:size(pos, 1)
            if (pos(i,1)+pos(i,2)) >= rowRange(1) && pos(i,1) <= rowRange(end)
                rec = rectangle('position', [pos(i, 1), level, pos(i, 2), height],...
                    'FaceColor', colorRect{pos(i, 3)},...
                    'EdgeColor', colorRect{pos(i, 3)},...
                    'LineWidth', edgeWidth);
            end
        end
    else
        for i = 1:size(pos, 1)
            if (pos(i,1)+pos(i,2)) >= rowRange(1) && pos(i,1) <= rowRange(end)
                rec = rectangle('position', [pos(i, 1), level, pos(i, 2), height],...
                    'FaceColor', colr, 'EdgeColor', colr, 'LineWidth', edgeWidth);
            end
        end
    end
end
end