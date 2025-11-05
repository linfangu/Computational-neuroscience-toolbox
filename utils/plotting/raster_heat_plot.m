function f=raster_heat_plot(ras,samplerate,options)
% ras = raster (neuron,time); bin = bin size in second; cutoff (percentile)
% to set as maximum; optional input behaviors (behavior, time)
arguments
    ras
    samplerate
    options.cutoff = 100
    options.bvmat=[]
    options.bvcol={}
    options.bvname ={}
    options.targetmat=[]
    options.xticksize = 30
    options.ytick = []
end
cutoff = prctile(ras,options.cutoff,2);
ras=min(ras,cutoff);
f=figure;f.Position=[132 147 1561 855];
if ~isempty(options.bvmat)&&~isempty(options.targetmat)
    subplot(20,10,[1:9,11:19]);
    for b = 1:size(options.bvmat,1)
        huAnn = options.bvmat(b,:)';
        huAnnRect = rectanglePos(huAnn);
        rectDraw(huAnnRect, 0, 20, options.bvcol{b}, 1:length(huAnn), 0.01);
    end
    for b = 1:size(options.targetmat,1)
        huAnn = options.targetmat(b,:)';
        huAnnRect = rectanglePos(huAnn);
        rectDraw(huAnnRect, 20, 20, options.bvcol{b}, 1:length(huAnn), 0.01);
    end
    xlim([0 size(ras,2)+1]);axis off
    subplot(20,10,30:10:100)
    behavs = flip(options.bvname,2);
    recColorFull = flip(options.bvcol);
        for rect = 1:numel(behavs)
                rectDraw([0 0.5],rect,(rect+1),recColorFull{rect},0:0.5,0.01);
                text(0.6,(rect+0.5),behavs{rect},'Interpreter','none');
        end
        ylim([1 numel(behavs)+1]);axis off;
        %s.Children(2).InnerPosition = [0.03 0.09 0.8125 0.85];
    subplot(20,10,setdiff(20:200,20:10:200))
elseif ~isempty(options.bvmat)&&isempty(options.targetmat)
    subplot(20,20,1:20);
    for b = 1:size(options.bvmat,1)
        huAnn = options.bvmat(b,:)';
        huAnnRect = rectanglePos(huAnn);
        rectDraw(huAnnRect, 1, 20, options.bvcol{b}, 1:length(huAnn), 0.01);
    end
    xlim([0 size(ras,2)+1]);axis off
    ax1 = gca;
    subplot(20,1,2:20)
end
imagesc(ras);%xlim([-samplerate*30,size(ras,2)+samplerate*30]);
colormap(redblue)
ax2=gca;ax2.CLim=([-max(abs(ras(:))) max(abs(ras(:)))]);
linkaxes([ax1,ax2],'x')
xlim([0 size(ras,2)+1])
xticks(1:samplerate*options.xticksize:size(ras,2));
xticklabels(0:options.xticksize:ceil(size(ras,2)/samplerate));
if ~isempty(options.ytick)
    yticks(1:length(options.ytick));
    yticklabels(options.ytick);
end
colorbar('east')
xlabel('Time(s)')
ylabel('cluster')

