function pls_loadings(loadings,NameValueArgs)
arguments
    loadings
    NameValueArgs.frameRate = 20
    NameValueArgs.figPos = [0 0 22 12]
    NameValueArgs.printPath = ''
    NameValueArgs.imQual = 300
    NameValueArgs.increment = 2
    NameValueArgs.yLim = []
    NameValueArgs.yticklab = []
    NameValueArgs.neuronColors = [] % neuron x 3
end

for reg = 1:length(loadings)
    
    trace = loadings{reg};
    stem(trace*0.4 + reg*NameValueArgs.increment,'LineWidth',0.7);
    
end

if ~isempty(NameValueArgs.yticklab)
    yticks(NameValueArgs.increment:NameValueArgs.increment:nCells*NameValueArgs.increment);yticklabels(NameValueArgs.yticklab)
else
    yticks([]);
end
hold off;
