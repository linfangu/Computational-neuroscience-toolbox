function p=line_ste_shade(values,dim,options)
% dim = the dimension of ste and mean calculation 
% the data input must be 2-d 
% 
arguments
    values
    dim
    options.col = [0 0.4470 0.7410];
    options.x = [];
    options.smooth = 1;
end
means=squeeze(nanmean(values,dim));
if isempty(options.x)
x = 1:length(means); x = x(:)';
else
    x = options.x(:)';
end
p=plot(x,smooth(means,options.smooth),'Color',options.col);hold on 
err=nanste(values,dim);
box off
hold on 
curve1 = means + err;curve1 = curve1(:)';
curve2 = means - err;curve2 = curve2(:)';
fill([x, fliplr(x)], [curve1, fliplr(curve2)],options.col,'FaceAlpha',0.2,'LineStyle','none');