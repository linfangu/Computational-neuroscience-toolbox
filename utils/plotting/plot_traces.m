%% add the repositories to your path
clear
addpath(genpath('E:\Linfan\spikes-master'))
addpath(genpath('E:\Linfan\npy-matlab-master'))
addpath(genpath('D:\Linfan\NeuroPixels\LH_toolbox'))
% set paths for where to find your data
myKsDir = 'E:\Linfan\NP\NP5\KS_output';
% myKsDir =  'E:\Linfan\HannaNP\NP5\NP5_MFOP2_20213223_161148_g1_imec0';
%% Loading data from kilosort/phy
params.phylab=matchlabels(myKsDir);
sp = loadphydir(myKsDir,params);
% sp.st are spike times in seconds
% sp.clu are cluster identities 
% remove noise using phy labels 
%% Plotting a driftmap (spikes colored by amplitude)
[spikeTimes, spikeAmps, spikeDepths, spikeSites] = ksDriftmap(myKsDir);
figure; plotDriftmap(spikeTimes, spikeAmps, spikeDepths,'mark');
%% basic quantification of spiking plot
depthBins = 0:40:3840;
ampBins = 0:30:min(max(spikeAmps),800);
recordingDur = sp.st(end);
[pdfs, cdfs] = computeWFampsOverDepth(spikeAmps, spikeDepths, ampBins, depthBins, recordingDur);
plotWFampCDFs(pdfs, cdfs, ampBins, depthBins);
%% the following plots are based on binned firing rates (and behaviors)
p='D:\Linfan\NeuroPixels\Data'; % data folder 
load([p,'\MA2b.mat'])
behaviors=NP.behaviors;
save_path='D:\Linfan\NeuroPixels\NP2';
%% plot firing rate against depth (and brain regions)
figure
subplot(1,2,1)
fr=mean(NP.raster,2);
depth=NP.depth;
fr_depth=zeros(max(depth)/20,1);
all_depth=0:20:max(depth);
for i=1:length(all_depth)
    if ~isempty(depth==all_depth(i))
        fr_depth(i)=mean(fr(depth==all_depth(i)));
    end
end
imagesc(1,all_depth,fr_depth);ylabel('depth on probe');xticks([]);colorbar('west');colormap('blues')
set(gca, 'ydir','normal')
% plot regions
subplot(1,2,2)
colors = assignCol_brain(NP.boundary_name);
nclu=arrayfun(@(i) sum(NP.depth>NP.boundary(i)&NP.depth<NP.boundary(i+1)),1:length(NP.boundary_name));
plot_reg_on_probe(NP.boundary,NP.boundary_name,colors,'ylim',[0 max(NP.depth)],'ncluster',nclu);
%% Plot spikes by cluster (and brain regions)
t1=45;t2=75; % time window to plot(within 30s is recommended otherwise too slow)
window=sp.st>t1&sp.st<t2;
spike_reg_plot(sp.st(window),sp.clu(window),'depth',[NP.cls,NP.depth])
%% plotting by good and MUA 
labels=matchlabels(myKsDir);
t1=45;t2=75;window=sp.st>t1&sp.st<t2;
spike_reg_plot(sp.st(window),sp.clu(window),'depth',[NP.cls,NP.depth],'color','group','group',labels)
%% plot raster with behaviors 
resamp_rate=20;
ras=zscore(compressMatrix(NP.raster,1,100/resamp_rate),[],2);
ras=halfgaussFilter(ras,0.2*resamp_rate);
bv=compressMatrix(behaviors.bvMat,1,100/resamp_rate);bv=(bv>0.5);
tar=compressMatrix(behaviors.targetMat,1,100/resamp_rate);tar=(tar>0.5);
[colors,colorList] = assignColors(behaviors.bvNames);
[f,ax] = plotRaster(ras',bv',behaviors.bvNames,colors,'otherBvMat',tar','otherBvName',behaviors.targets);
% exportgraphics(f,[save_path,'\trace_bv_target.png'],'Resolution',1000)
set(gcf, 'InvertHardCopy', 'off');
print(f, '-dpng', '-r200',[save_path,'\trace_bv_target.png']);
%% plot rasters and behaviors as heatmap 
resamp_rate=5;
ras=zscore(compressMatrix(NP.raster,1,100/resamp_rate),[],2);
ras=halfgaussFilter(ras,1*resamp_rate); % 1s sigma smoothing
bv=compressMatrix(behaviors.bvMat,1,100/resamp_rate);bv=(bv>0.5);
tar=compressMatrix(behaviors.targetMat,1,100/resamp_rate);tar=(tar>0.5);
[colors,colorList] = assignColors(behaviors.bvNames);
f=raster_heat_plot(ras,resamp_rate,'cutoff',95,'bvmat',bv,'bvcol',colors,'targetmat',tar,'bvname',behaviors.bvNames); % cutoff at 99% percentile 
set(gcf, 'InvertHardCopy', 'off');
print(f, '-dpng', '-r200',[save_path,'\heatmap_bv_target.png']);
