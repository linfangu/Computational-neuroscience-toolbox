function [f,ax] = plot_trace_bv(actMat,NameValueArgs)
arguments
    actMat
    NameValueArgs.bvMat
    NameValueArgs.bvColors
    NameValueArgs.plotbv logical = 1
    NameValueArgs.frameRate = 20
    NameValueArgs.increment = 2
    NameValueArgs.yticklab = []
    NameValueArgs.neuronColors = []
    NameValueArgs.xticksize = 30 % one tick every 30 second 
    NameValueArgs.startat = 0 % the first time bin correspond to time 0 
end
nCells = size(actMat,2);
nFrames = size(actMat,1);
yLimit = nCells*NameValueArgs.increment + 2;
hold on 
if NameValueArgs.plotbv
    assert(size(NameValueArgs.bvMat,1)==size(actMat,1),'number of time point of act and bv matrices are not the same')
for b = 1:size(NameValueArgs.bvMat,2)
    huAnn = NameValueArgs.bvMat(:,b);
    huAnnRect = rectanglePos(huAnn);
    yMinE=0;
    yLimitE = yLimit;
    rectDraw(huAnnRect, yMinE, yLimitE, NameValueArgs.bvColors{b}, 1:length(huAnn), 0.01);
end
end
for neuron = 1:nCells
    trace = actMat(1:end-1, neuron);
    if ~isempty(NameValueArgs.neuronColors)
        plot(trace*0.4 + neuron*NameValueArgs.increment,'Color',NameValueArgs.neuronColors(neuron,:),'LineWidth',0.7);
    else
        plot(trace*0.4 + neuron*NameValueArgs.increment,'LineWidth',0.7);
    end
end
%xlim([-500 nFrames+500])
ylim([1 yLimit]);xlim([0 nFrames+1])
xticks(1:NameValueArgs.frameRate*NameValueArgs.xticksize:nFrames);
xticklabels(NameValueArgs.startat:NameValueArgs.xticksize:ceil(nFrames/NameValueArgs.frameRate));
if ~isempty(NameValueArgs.yticklab)
    yticks(NameValueArgs.increment:NameValueArgs.increment:nCells*NameValueArgs.increment);yticklabels(NameValueArgs.yticklab)
else
    yticks(NameValueArgs.increment:NameValueArgs.increment:nCells*NameValueArgs.increment);yticklabels({})
end
hold off;