function [low,high]=sigbounds(x,alpha)
% get the lower and higher bound for reaching significance 
x0=sort(x,'ascend');
sig=floor(alpha*length(x)/2);
low=x0(sig);
high=x0(length(x0)-sig);
