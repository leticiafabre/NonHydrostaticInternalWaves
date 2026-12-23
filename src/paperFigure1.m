function fig = paperFigure1(outputDirectory,options)
% Plot the five panels of Figure 1 from the mode-12 solution.
%
% Use recompute=true to solve the exponential profile with InternalModes
% and Chebfun and write the numerical data alongside the figure.
%
% - Parameter outputDirectory: folder for the manuscript PNG
% - Parameter recompute: solve for the modes instead of loading the archived arrays
% - Returns fig: figure containing panels A through E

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
file = "Figure1-Mode12.mat";
if options.recompute
    data = modeProfiles();
    save(fullfile(outputDirectory,file),"-struct","data")
else
    repo = fileparts(fileparts(mfilename("fullpath")));
    data = load(fullfile(repo,"revisions","data",file));
end

% Original layout in units of 1/144 inch. Columns C and E share the same
% wavelength scale and mark the approximate 7.2 km transition.
width = 1117;
height = 1035;
sz = [width height]/144;
fig = figure(Units="inches",Position=[1 1 sz],Color="w");
set(fig,PaperUnits="inches",PaperPosition=[0 0 sz],PaperSize=sz,PaperPositionMode="manual")
rect = [102 392 153 601; 303 392 152 601; 502 392 354 601; 903 392 152 601; 502 70 354 250];
labels = [121 65; 269 65; 467 65; 868 65; 535 762];
ticks = log10(2*pi ./ [1e5 1e4 1e3 1e2]);
transition = log10(2*pi/7200);
colors = [0.066 0.443 0.745; 0.866 0.329 0; 0.929 0.694 0.125; 0.521 0.086 0.819; ...
    0.231 0.666 0.196; 0.184 0.745 0.937; 0.819 0.015 0.545];
titles = ["$N(z)$" "$G^{j=12}_K$ for $\lambda = 100$ km" "Quadrature points, mode 12" ...
    "$G^{j=12}_K$ for $\lambda = 100$ m"];
for panel = 1:5
    ax = axes(Parent=fig,Position=rect(panel,:) ./ [width height width height]);
    switch panel
        case 1
            plot(ax,data.N_cph,data.z,"k",LineWidth=1.2)
            set(ax,XLim=[0 3],XTick=0:2)
            ylabel(ax,"Depth [m]")
            xlabel(ax,"cph")
        case {2,4}
            column = panel/2;
            plot(ax,data.G(:,column),data.z,"k",LineWidth=1.2)
            xline(ax,0)
            endpoints = data.nodes(:,[1 end]);
            for j = 1:size(endpoints,1)
                color = colors(mod(j-1,size(colors,1))+1,:);
                yline(ax,endpoints(j,column),Color=color,LineWidth=1.2)
            end
            xlabel(ax,"(Dimensionless)")
            if panel == 2
                set(ax,XLim=[-65 90],XTick=[-50 0 50])
            else
                set(ax,XLim=[-54 66],XTick=[-40 0 40])
            end
        case 3
            plot(ax,log10(data.Knodes),data.nodes,LineWidth=1.2)
            colororder(ax,colors)
            set(ax,XLim=ticks([1 end]),XTick=ticks,XTickLabel=[])
            xline(ax,transition,":k",LineWidth=1.35)
        case 5
            plotDispersion(ax,data,ticks,transition)
    end
    if panel <= 4
        set(ax,YLim=[-4000 0],YTick=-4000:1000:0,FontSize=10,LineWidth=0.8, ...
            TickDir="in",TickLength=[0.01 0.025],LabelFontSizeMultiplier=1.02)
        if panel == 1
            ax.YTickLabel = string(abs(ax.YTick));
        else
            ax.YTickLabel = [];
        end
        title(ax,titles(panel),Interpreter="latex",FontSize=11.1)
    end
    set(ax,Box="on",Color="w",XColor="k",YColor="k",FontName="Helvetica")
    pos = [labels(panel,1) height-labels(panel,2)-15 41 30] ./ [width height width height];
    annotation(fig,"textbox",pos,String=sprintf('%c)',64+panel),Color="k",EdgeColor="none", ...
        FontName="Helvetica",FontWeight="bold",FontSize=12,VerticalAlignment="middle",Margin=0)
end
print(fig,fullfile(outputDirectory,"Figure1-quadPoints+Lrmode12+freq_edited.png"),"-dpng","-r288")
end

function plotDispersion(ax,data,ticks,transition)
% Use the same g and h for the deformation wavelength and dispersion relation.
x = log10(data.K);
yyaxis(ax,"left")
plot(ax,x,2*pi*sqrt(data.g*data.h)/abs(data.f)/1000,"k",LineWidth=1.2)
set(ax,YLim=[3 15],YTick=4:2:14)
yyaxis(ax,"right")
plot(ax,x,data.omega*86400/(2*pi),Color=[0.4 0.4 0.4],LineWidth=1.2)
set(ax,YLim=[0 50],YTick=0:10:50,YColor=[0.4 0.4 0.4])
xline(ax,transition,":k",LineWidth=1.35)
set(ax,XLim=ticks([1 end]),XTick=ticks,XTickLabel=["100 km" "10 km" "1 km" "100 m"], ...
    TickDir="out",TickLength=[0.017 0.025],LineWidth=0.85,FontSize=9)
ylabel(ax,"Frequency (cpd)",FontSize=9.5)
yyaxis(ax,"left")
ylabel(ax,"Deformation wavelength (km)",FontSize=9.3)
xlabel(ax,"Wavelength",FontSize=10)
text(ax,0.60,0.90,"Mode 12",Units="normalized",FontSize=9,FontName="Helvetica",Color="k")
end

function data = modeProfiles()
j = 12;
data.z = linspace(-4000,0,265)';
[solver,data.g] = paperModeSolver(data.z,j);
data.N_cph = sqrt(solver.N2)*3600/(2*pi);
data.f = solver.f0;

% The 13 nodes include both boundaries and the 11 interior zeros of G_12.
data.Knodes = 2*pi ./ 10.^(5:-0.2:2);
data.nodes = zeros(j+1,numel(data.Knodes));
for i = 1:numel(data.Knodes)
    data.nodes(:,i) = solver.GaussQuadraturePointsForModesAtWavenumber(j+1,data.Knodes(i));
end

% The dispersion panel uses a finer grid with the same two endpoints.
data.K = 2*pi ./ logspace(5,2,64);
data.h = zeros(size(data.K));
data.omega = zeros(size(data.K));
data.G = zeros(numel(data.z),2);
for i = 1:numel(data.K)
    [~,G,h,omega] = solver.modesAtWavenumber(data.K(i));
    data.h(i) = h(j);
    data.omega(i) = omega(j);
    if i == 1
        data.G(:,1) = G(:,j);
    elseif i == numel(data.K)
        data.G(:,2) = G(:,j);
    end
end
end
