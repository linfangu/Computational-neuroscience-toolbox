function pls_trace(actMat,bvMat,bvColors,tarMat,NameValueArgs)
arguments
    actMat
    bvMat
    bvColors
    tarMat
    NameValueArgs.frameRate = 20
    NameValueArgs.figPos = [0 0 22 12]
    NameValueArgs.printPath = ''
    NameValueArgs.imType = 'png'
    NameValueArgs.imQual = 300
    NameValueArgs.increment = 2
    NameValueArgs.yLim = []
    NameValueArgs.yticklab = []
    NameValueArgs.neuronColors = [] % neuron x 3
end
%% plot pls traces 
nCells = size(actMat,2);
nFrames = size(actMat,1);

s = figure('Color',[1 1 1]);
set(s, 'PaperPosition', NameValueArgs.figPos);
clf;

p=subplot_calculator(10,10,2:10,1:10);
subplot(10,10,p); hold on;

yLimit = nCells*NameValueArgs.increment + 1;
% plot all behaviors
for b = 1:numel(bvColors)
    
    huAnn = bvMat(:,b);
    huAnnRect = rectanglePos(huAnn);
    yMinE=0;
    yLimitE = yLimit;
    
    rectDraw(huAnnRect, yMinE, yLimitE, bvColors{b}, 1:length(huAnn), 0.01);
    
end

% plot traces of all cells
for neuron = 1:nCells
    
    trace = actMat(1:end-1, neuron);
    
    if ~isempty(NameValueArgs.neuronColors)
        plot(trace*0.4 + neuron*NameValueArgs.increment,'Color',NameValueArgs.neuronColors(neuron,:),'LineWidth',0.7);
    else
        
        plot(trace*0.4 + neuron*NameValueArgs.increment,'LineWidth',0.7);
    end
    
end

xlim([-500 nFrames+500])
ylim([1-yLimit*0.005 yLimit*1.005])
xticks(1:NameValueArgs.frameRate*60:nFrames);
xticklabels(0:ceil(nFrames/NameValueArgs.frameRate));
if ~isempty(NameValueArgs.yticklab)
    yticks(NameValueArgs.increment:NameValueArgs.increment:nCells*NameValueArgs.increment);yticklabels(NameValueArgs.yticklab)
else
    yticks([]);
end
hold off;


p=subplot_calculator(10,10,1,1:10); % plot target 
subplot(10,10,p);
for b = 1:size(tarMat,2)
    huAnn = tarMat(:,b);
    huAnnRect = rectanglePos(huAnn);
    yMinO = 0;
    rectDraw(huAnnRect, yMinO, 5, bvColors{b}, 1:length(huAnn), 0.01);
    hold on 
end
ylim([0 5]);xlim([-500 nFrames+500]);
axis off

if ~isempty(NameValueArgs.printPath)
    imType = strcat('-d',NameValueArgs.imType);
    imQual = strcat('-r',num2str(NameValueArgs.imQual));
    print(strcat(NameValueArgs.printPath,'.',NameValueArgs.imType),imType,imQual) % save current figure
end