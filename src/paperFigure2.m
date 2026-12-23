function fig = paperFigure2(outputDirectory,options)
% Plot the non-hydrostatic regime map with automatic frequency labels.
%
% Use recompute=true to solve the exponential profile with InternalModes
% and Chebfun and write the numerical data alongside the figure.
%
% - Parameter outputDirectory: folder for the manuscript PNG
% - Parameter recompute: solve for the modes instead of loading the archived arrays
% - Returns fig: figure with the percent difference in squared deformation radius

arguments (Input)
    outputDirectory (1,1) string = pwd
    options.recompute (1,1) logical = false
end
arguments (Output)
    fig (1,1) matlab.ui.Figure
end

if ~isfolder(outputDirectory)
    mkdir(outputDirectory)
end
src = fileparts(mfilename("fullpath"));
file = "Figure2-Dispersion.mat";
if options.recompute
    data = dispersionGrid();
    save(fullfile(outputDirectory,file),"-struct","data")
else
    data = load(fullfile(fileparts(src),"revisions","data",file));
end

% L^2 is proportional to h. Evaluate the limit at K = 0 with f unchanged.
x = log10(data.K);
j = 1:size(data.h,1);
change = 100 * abs((data.h0 - data.h) ./ data.h);
levels = [1.1 1.5 2 4 10 20 30];
ticks = log10(2*pi ./ [1e5 1e4 1e3 1e2]);

% Keep the 600 dpi canvas fixed and reserve space for the colorbar labels.
sz = [3206 2563];
fig = figure(Units="inches",Position=[1 1 sz/600],Color="w");
set(fig,PaperUnits="inches",PaperPosition=[0 0 sz/600],PaperSize=sz/600,PaperPositionMode="manual")
plotBox = [348 306 2270 2100];
ax = axes(Parent=fig);
field = pcolor(ax,x,j,change);
field.EdgeColor = "none";
hold(ax,"on")
clim(ax,[0 100])
% Original 5% to 75% window of Kristen Thyng's cmocean tempo colormap.
tempo = readmatrix(fullfile(src,"private","cmocean","tempo-rgb.txt"));
colormap(ax,tempo(round(linspace(13,192,256)),:))
cb = colorbar(ax);
set(cb,Position=[2834 306 132 2100] ./ [sz sz],FontSize=12,FontName="Helvetica", ...
    FontWeight="normal",Color="k",LineWidth=1.5,TickDirection="out",Ticks=0:20:100)
cb.Title.String = "%";
cb.Title.FontWeight = "bold";
contour(ax,x,j,data.omegaOverF,levels,LineColor="k",LineWidth=0.75)
set(ax,Position=plotBox ./ [sz sz],XLim=ticks([1 end]),XTick=ticks, ...
    XTickLabel=["100 km" "10 km" "1 km" "100 m"],YScale="log",YLim=[1 numel(j)], ...
    FontName="Helvetica",FontSize=12,Box="on",TickDir="in",LineWidth=1.5,TickLength=[0.015 0.015], ...
    Layer="top",XMinorTick="on",YMinorTick="on",XColor="k",YColor="k")
xlabel(ax,"Wavelength")
ylabel(ax,"$j$",Interpreter="latex",Rotation=0,Units="normalized",Position=[-0.125 0.5 0], ...
    HorizontalAlignment="center",VerticalAlignment="middle")
text(ax,0.04,0.94,"hydrostatic",Units="normalized",FontSize=10,FontWeight="bold", ...
    Color="k",BackgroundColor="w",Margin=4,HorizontalAlignment="left",VerticalAlignment="top")
text(ax,0.96,0.06,"non-hydrostatic",Units="normalized",FontSize=10,FontWeight="bold", ...
    Color="k",BackgroundColor="w",Margin=4,HorizontalAlignment="right",VerticalAlignment="bottom")

labelContours(ax,x,data.omegaOverF,change,levels,plotBox(3:4))
print(fig,fullfile(outputDirectory,"Figure2-nonHydroContours_pcolor.png"),"-dpng","-r600")
end

function labelContours(ax,x,omegaOverF,change,levels,plotSize)
% Frequency increases with K at each mode. Start 10% of the plot height
% below the highest visible mode on each contour, including those that
% exit through the right edge. Offset the label to the left of the line.
edge = interp1(x,omegaOverF',ax.XLim);
dx = diff(ax.XLim);
dy = diff(log10(ax.YLim));
for level = levels
    top = find(edge(1,:) <= level & level <= edge(2,:),1,"last");
    if isempty(top)
        error("PaperFigure2:MissingContour","No visible contour for omega/f = %.1f.",level)
    end
    row = round(top * 10^(-0.10*dy));
    x0 = interp1(omegaOverF(row,:),x,level);
    x1 = interp1(omegaOverF(row+1,:),x,level);
    % Measure the tangent in printed coordinates on the logarithmic axes.
    angle = atan2d(plotSize(2)*log10((row+1)/row)/dy,plotSize(1)*(x1-x0)/dx);
    xLabel = x0 - 0.03*dx;
    ink = "k";
    if interp1(x,change(row,:),xLabel) >= ax.CLim(2)
        ink = "w"; % Saturated end of the tempo palette is dark teal.
    end
    text(ax,xLabel,row,sprintf('%.1ff',level),Color=ink,FontSize=10,FontWeight="bold", ...
        HorizontalAlignment="center",VerticalAlignment="middle",Rotation=angle)
end
end

function data = dispersionGrid()
nModes = 128;
data.K = 2*pi ./ logspace(6,2,256);
data.K(1) = data.K(1)/2;
solver = paperModeSolver([-4000;0],nModes);
[~,~,h0] = solver.modesAtWavenumber(0);
data.h0 = h0(:);
data.h = zeros(nModes,numel(data.K));
data.omegaOverF = zeros(size(data.h));
for i = 1:numel(data.K)
    [~,~,h,omega] = solver.modesAtWavenumber(data.K(i));
    data.h(:,i) = h(:);
    data.omegaOverF(:,i) = omega(:)/solver.f0;
end
end
