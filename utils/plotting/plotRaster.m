
function [f,ax] = plotRaster(actMat,bvMat,bvNames,bvColors,NameValueArgs)
% actMat (time x neuron), bvMat(time x bv), bvNames (cell)
arguments

    actMat
    bvMat
    bvNames
    bvColors
    NameValueArgs.newFig = true
    NameValueArgs.animalID = ''
    NameValueArgs.pairID = ''
    NameValueArgs.nClusters = 1
    NameValueArgs.otherBvMat = []
    NameValueArgs.otherBvName = []
    NameValueArgs.extendUp = []
    NameValueArgs.extendDown = []
    NameValueArgs.frameRate = 20
    NameValueArgs.figPos = [132 147 1561 855]
    NameValueArgs.printPath = ''
    NameValueArgs.imType = 'png'
    NameValueArgs.imQual = 300
    NameValueArgs.plotBvSummary = false
    NameValueArgs.socialList = []
    NameValueArgs.otherAnimalID = ''
    NameValueArgs.increment = 2
    NameValueArgs.badCells = []
    NameValueArgs.yLim = []
    NameValueArgs.yticklab = []
    NameValueArgs.neuronColors = [] % neuron x 3
    NameValueArgs.amplification = 0.4

    NameValueArgs.otheract = []; % activity to overlay 

end

if size(actMat,1) ~= size(bvMat,1)
    error('Size of actMat and bvMat must match in dimension 1');
end

if isempty(NameValueArgs.badCells)
    nCells = size(actMat,2);
else
    nCells = size(actMat,2) + size(NameValueArgs.badCells,2);
end
nFrames = size(actMat,1);

if NameValueArgs.newFig == true

    s = figure;
    s.Position = NameValueArgs.figPos;
    clf;


else

    hold on;

end

yLimit = nCells*NameValueArgs.increment + 2;
subplot(5,10,setdiff([1:50],[10:10:50])); hold on;
% plot all behaviors
for b = 1:numel(bvNames)

    huAnn = bvMat(:,b);
    huAnnRect = rectanglePos(huAnn);

    if ~isempty(NameValueArgs.extendDown) && ismember(bvNames(b),NameValueArgs.extendDown)
        yMinE=-25;
        yLimitE = yLimit + 25;
    elseif ~isempty(NameValueArgs.extendUp) && ismember(bvNames(b),NameValueArgs.extendUp)
        yLimitE = yLimit + 2;
        yMinE = 0;
    else
        yMinE=0;
        yLimitE = yLimit;
    end

    rectDraw(huAnnRect, yMinE, yLimitE, bvColors{b}, 1:length(huAnn), 0.01);

end

% plot other animal behaviors
if ~isempty(NameValueArgs.otherBvMat)

    for b = 1:size(NameValueArgs.otherBvMat,2)

        huAnn = NameValueArgs.otherBvMat(:,b);
        huAnnRect = rectanglePos(huAnn);

        if ~isempty(NameValueArgs.extendUp) && ismember(bvNames(b),NameValueArgs.extendUp)
            yMinO = yLimit;
        else
            yMinO = yLimit + 2*(1-1/yLimit);
        end

        %rectDraw(huAnnRect, yMinO, yLimit+5, bvColors{b}, 1:length(huAnn), 0.01);
        rectDraw(huAnnRect, yMinO, yLimit+20, bvColors{b}, 1:length(huAnn), 0.01);

    end

end
ct=0;
% plot traces of all cells
for neuron = (size(NameValueArgs.badCells,2) + 1):nCells

    ct = ct + 1;
    trace = actMat(1:end-1, neuron);
    col = colororder;
if ~isempty(NameValueArgs.otheract)
    trace2 = NameValueArgs.otheract(1:end-1, neuron);
    plot(trace*NameValueArgs.amplification + ct*NameValueArgs.increment,'Color',col(1,:),'LineWidth',0.4);hold on 
    plot(trace2*NameValueArgs.amplification + ct*NameValueArgs.increment,'Color',col(2,:),'LineWidth',0.4);
else
    if ~isempty(NameValueArgs.neuronColors)
        plot(trace*NameValueArgs.amplification + ct*NameValueArgs.increment,'Color',NameValueArgs.neuronColors(neuron,:),'LineWidth',0.4);
    else
        plot(trace*NameValueArgs.amplification + ct*NameValueArgs.increment,'LineWidth',0.6);
        %plot(trace*0.1 + ct*NameValueArgs.increment,'LineWidth',0.7);
    end
end
end

xlim([-nFrames/100 nFrames+nFrames/100])
ylim([-yLimit*0.018 yLimit*1.015+4])
xticks(1:NameValueArgs.frameRate*60:nFrames);
xticklabels(0:ceil(nFrames/NameValueArgs.frameRate));
if ~isempty(NameValueArgs.yticklab)
    yticks(NameValueArgs.increment:NameValueArgs.increment:nCells*NameValueArgs.increment);yticklabels(NameValueArgs.yticklab)
else
    yticks([]);
end
ax=gca;
ax.YAxis.FontSize=8;
%ax.Position = [0.13 0.2 0.77 0.34];
%ax.PositionConstraint = 'outerposition';

hold off;
%     if ~isempty(NameValueArgs.animalID) && isempty(NameValueArgs.pairID)
%         setStyle('t',[NameValueArgs.animalID],'x','Time (min)');
%     elseif ~isempty(NameValueArgs.pairID) && isempty(NameValueArgs.animalID)
%         setStyle('t',[NameValueArgs.pairID],'x','Time (min)');
%     elseif ~isempty(NameValueArgs.animalID) && ~isempty(NameValueArgs.pairID)
%         setStyle('t',[NameValueArgs.animalID '_' NameValueArgs.pairID],'x','Time (min)');
%     else
%         setStyle('x','Time (min)');
%     end
%%%%%%%
if NameValueArgs.newFig == true && NameValueArgs.plotBvSummary == false && isempty(NameValueArgs.otherBvName)

    subplot(5,10,[40:10:50]); hold on;

    behavs = flip(bvNames,2);

    %recColorFull = flip(bvColors);
    for rect = 1:numel(bvNames)
        rectDraw([0 0.5],rect,(rect+1),bvColors{numel(behavs)+1-rect},0:0.5,0.01);
        text(0.6,(rect+0.5),behavs{rect},'Interpreter','none');
    end
    ylim([1 numel(behavs)+1]);
    yticks([]);
    xticks([]);

    axis off;
    s.Children(2).InnerPosition = [0.03 0.09 0.8125 0.85];

    f = s;
    ax = f.Children(2);

elseif NameValueArgs.newFig == true && NameValueArgs.plotBvSummary == false && ~isempty(NameValueArgs.otherBvMat) && ~isempty(NameValueArgs.otherBvName)

    subplot(5,10,[40:10:50]); hold on;

    behavs = flip(bvNames,2);

    %recColorFull = flip(bvColors);
    for rect = 1:numel(bvNames)
        rectDraw([0 0.5],rect,(rect+1),bvColors{numel(behavs)+1-rect},0:0.5,0.01);
        text(0.6,(rect+0.5),behavs{rect},'Interpreter','none');
    end
    ylim([1 numel(behavs)+1]);
    yticks([]);
    xticks([]);

    axis off;
    s.Children(2).InnerPosition = [0.03 0.09 0.8125 0.85];

    subplot(5,10,10); hold on;

    behavs = flip(NameValueArgs.otherBvName,2);
    for rect = 1:numel(behavs)
        rectDraw([0 0.5],rect,(rect+1),bvColors{numel(behavs)+1-rect},0:0.5,0.01);
        text(0.6,(rect+0.5),behavs{rect},'Interpreter','none');
    end
    ylim([1 numel(behavs)+1]);
    yticks([]);
    xticks([]);

    axis off;
    %s.Children(2).InnerPosition = [0.03 0.09 0.8125 0.85];

    f = s;
    ax = f.Children(2);
    %         subplot(5,10,10); hold on;
    %
    %         socialList = NameValueArgs.socialList;
    %         explodeVec = ismember(bvNames,socialList);
    %         pb = percBehav(bvMat);
    %         [sortedExplodeVec,idxSocial] = sort(explodeVec,'descend');
    %         hPieComponentHandles = pie(pb(:,idxSocial),sortedExplodeVec);
    %         ax = get(gca);
    %         delete(findobj(ax.Children,'type','text'));
    %         SetPieChartColors(hPieComponentHandles, vertcat(bvColors{idxSocial}));
    %         title(sprintf('%s',[NameValueArgs.animalID '_' NameValueArgs.pairID]),'Interpreter','none');
    %         axis off;
    %
    %         subplot(5,10,20); hold on;
    %
    %         socialList = NameValueArgs.socialList;
    %         explodeVec = ismember(bvNames,socialList);
    %         pb = percBehav(NameValueArgs.otherBvMat);
    %         [sortedExplodeVec,idxSocial] = sort(explodeVec,'descend');
    %         hPieComponentHandles = pie(pb(:,idxSocial),sortedExplodeVec);
    %         ax = get(gca);
    %         delete(findobj(ax.Children,'type','text'));
    %         SetPieChartColors(hPieComponentHandles, vertcat(bvColors{idxSocial}));
    %         title(sprintf('%s',[NameValueArgs.otherAnimalID '_' NameValueArgs.pairID]),'Interpreter','none');
    %         axis off;
    %
    %         subplot(5,10,30); hold on;
    %         socBv{1} = bvMat(:,ismember(bvNames,socialList));
    %         socBv{2} = NameValueArgs.otherBvMat(:,ismember(bvNames,socialList));
    %
    %         [mut,a1,a2] = getSocialTime(socBv);
    %
    %         bar([1,2,3],[mut,a1,a2])
    %         xticks([1:3]);
    %         xticklabels({'Mutual',NameValueArgs.animalID,NameValueArgs.otherAnimalID})
    %         xlim([0.5 3.5]);
    %         ax=get(gca);
    %         yMax=ax.YLim(2)+0.05;
    %         ylim([0 yMax]);
    %         title('Mutual vs. Unidir. Interaction')
    %         ylabel(sprintf('Fraction of Session'))
    %
    %         f = s;
    %         ax = f.Children(2);

elseif NameValueArgs.newFig == true && NameValueArgs.plotBvSummary == true && isempty(NameValueArgs.otherBvMat)

    error('Plotting behavior summary requires otherBvMat to be included');

else

    ax = gca;

end

set(gca, 'TickDir', 'out', 'TickLength', [0.001, 0.001]);

if NameValueArgs.newFig == true
    set(gcf,'Position',NameValueArgs.figPos);
end

if ~isempty(NameValueArgs.yLim)
    ax = gca;
    ax.YLim = NameValueArgs.yLim;
end

f = gcf;

if ~isempty(NameValueArgs.printPath)
    imType = strcat('-d',NameValueArgs.imType);
    imQual = strcat('-r',num2str(NameValueArgs.imQual));
    print(strcat(NameValueArgs.printPath,'.',NameValueArgs.imType),imType,imQual) % save current figure
end
%%%%%%%










