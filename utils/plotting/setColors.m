function [col] = setColors(condition)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here
if strcmp(condition,'de')
    col = [0.3,0.6,0.3];
elseif strcmp(condition,'ds')
    col = [0.5,0.8,0.5];
elseif strcmp(condition,'ce')
    col = [0.6,0.3,0.6];
elseif strcmp(condition,'cs')
    col = [0.8,0.5,0.8];
elseif strcmp(condition,'be')
    col = [0.3,0.6,0.6];
elseif strcmp(condition,'bs')
    col = [0.5,0.8,0.8];
else
    error('Please specify correct input of de/ds/ce/cs/be/bs');
end
end

