function c = redblue(options)
%REDBLUE    Shades of red and blue color map
%   REDBLUE(M), is an M-by-3 matrix that defines a colormap.
%   The colors begin with bright blue, range through shades of
%   blue to white, and then through shades of red to bright red.
%   REDBLUE, by itself, is the same length as the current figure's
%   colormap. If no figure exists, MATLAB creates one.
%
%   For example, to reset the colormap of the current figure:
%
%             colormap(redblue)
%
%   See also HSV, GRAY, HOT, BONE, COPPER, PINK, FLAG, 
%   COLORMAP, RGBPLOT.
%   Adam Auton, 9th October 2009
arguments
    options.m = [];
    options.zeroat = [];
end
if isempty(options.m)
    m=size(get(gcf,'colormap'),1);
else
    m=options.m;
end
zero=options.zeroat;
if isempty(zero)
    zero=0.5*m;
end
    % From [0 0 1] to [1 1 1], then [1 1 1] to [1 0 0];
    r = (0:ceil(zero)-1)'/max(ceil(zero)-1,1);
    g = r;
    b=ones(ceil(zero),1);
    g2=(0:ceil(m-zero)-1)'/max(ceil(m-zero)-1,1);
    r = [r; ones(floor(m-zero),1)];
    g = [g; flipud(g2(1:floor(m-zero)))];
    b = [b; flipud(g2(1:floor(m-zero)))];

c = [r g b]; 