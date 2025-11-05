function p=line_with_errorbar(dim,varargin)
% dim = the dimension of ste and mean calculation 
% the data input must be 2-d 
% do not feed in x values - organize them in order first. 
values = varargin{1};
means=squeeze(nanmean(values,dim));
p=plot(means,varargin{2:end});hold on 
err=nanste(values,dim);
errorbar(1:length(means),means, err,'LineStyle','none','Color',p.Color);