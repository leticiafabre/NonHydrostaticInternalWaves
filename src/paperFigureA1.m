function fig = paperFigureA1(outputDirectory,options)
% Reproduce the appendix comparison of vertical structure functions.
%
% By default, plot the archived profiles. Supply atlasFile to solve for
% rigid-lid modes and export the profiles alongside the PNG and PDF.
% Recomputing requires VerticalModeAtlas, InternalModes and Chebfun.
%
% - Parameter outputDirectory: folder for the regenerated figure
% - Parameter atlasFile: optional path to VerticalModeAtlas-01.nc
% - Returns fig: figure containing the two panels of normalized profiles

arguments (Input)
    outputDirectory (1,1) string = pwd
    options.atlasFile (1,1) string = ""
end
arguments (Output)
    fig (1,1) matlab.ui.Figure
end

profileFile = "FigureA1-StructureFunctions.csv";
if ~isfolder(outputDirectory)
    mkdir(outputDirectory)
end
if options.atlasFile == ""
    repo = fileparts(fileparts(mfilename("fullpath")));
    profiles = readtable(fullfile(repo,"revisions","data",profileFile));
else
    mustBeFile(options.atlasFile)
    profiles = atlasProfiles(options.atlasFile);
    writetable(profiles,fullfile(outputDirectory,profileFile))
end

% The log axis starts at 10 m. Gamma vanishes at the bottom, where the
% ratios in the displacement panel are undefined.
depth = -profiles.z_m;
shown = depth >= 10;
interior = shown & depth < depth(1);
phi = [profiles.PhiWKBJ profiles.PhiIGM profiles.PhiGM];
gamma = [profiles.GammaWKBJ profiles.GammaIGM profiles.GammaGM];
ratios = {phi(shown,:) ./ profiles.PhiExact(shown), gamma(interior,:) ./ profiles.GammaExact(interior)};
depths = {depth(shown),depth(interior)};

fig = figure(Units="centimeters",Position=[1 1 9 10],Color="w");
layout = tiledlayout(fig,1,2,TileSpacing="compact",Padding="tight");
labels = ["$\Phi_{\mathrm{approx}}(z)/\Phi(z)$" "$\Gamma_{\mathrm{approx}}(z)/\Gamma(z)$"];
ticks = [10 30 100 300 1000 3000 round(depth(1))];
for panel = 1:2
    ax = nexttile(layout);
    curves = plot(ax,ratios{panel},depths{panel},LineWidth=2.5);
    colororder(ax,["#0072BD" "#D95319" "#EDB120"])
    set(ax,YScale="log",YDir="reverse",YLim=[10 depth(1)],YTick=ticks,YTickLabel=string(ticks), ...
        XLim=[0 3],XTick=0:3,FontSize=10,Color="w",XColor="#262626",YColor="#262626",Box="on")
    set(ax,XGrid="on",YGrid="on",YMinorGrid="off",YMinorTick="off")
    line(ax,[1 1],ax.YLim,Color="k",LineStyle="--",LineWidth=1,HandleVisibility="off")
    xlabel(ax,labels(panel),Interpreter="latex",FontSize=12)
    if panel == 1
        ylabel(ax,"Depth [m]",FontSize=12)
    else
        ax.YTickLabel = [];
    end
end
key = legend(ax,curves,["WKBJ" "IGM" "GM"],Orientation="horizontal",Box="off",FontSize=9,TextColor="k");
key.Layout.Tile = "north";
file = fullfile(outputDirectory,"FigureA1-StructureFunctionApproximations");
exportgraphics(fig,file+".png",Resolution=600)
exportgraphics(fig,file+".pdf",ContentType="vector")
end

function profiles = atlasProfiles(atlasFile)
% Use the atlas stratification only. Its stored modes have a free surface.
atlas = VerticalModeAtlas(atlasFile);
[N2,z] = atlas.N2(34.5,-69.5);
N2fun = @(q) interp1(z,N2,q,"linear","extrap");
% Retain every atlas level and resolve the integrals between levels.
z_m = unique([z; linspace(z(1),0,1025)'; -10]);
N = sqrt(N2fun(z_m));
b = 1300;       % m
N0 = 5.2e-3;    % rad/s
g = 9.81;       % m/s^2
j = (1:128)';
H = (j + 3).^(-5/2);
H = H / sum(H);

% At omega = 0 the vertical equation is hydrostatic. Set f = 0 in the
% fixed-K norm so that the weight is N^2/g and integral(F_j^2) = h_j.
solver = InternalModesSpectral(N2=N2fun,zIn=z([1 end]),zOut=z_m,latitude=34.5, ...
    rotationRate=0,g=g,nModes=numel(j),nEVP=1024);
solver.upperBoundary = UpperBoundary.rigidLid;
solver.lowerBoundary = LowerBoundary.freeSlip;
solver.normalization = Normalization.kConstant;
[F,G,h] = solver.modesAtFrequency(0);
PhiExact = b * (F.^2 * (H ./ h(:)));
GammaExact = (N0^2 * b/g) * (G.^2 * H);

% Both integrated modal sums must recover sum(H) = 1. Allow for quadrature
% on the output grid and check the displacement boundary conditions directly.
norms = [trapz(z_m,PhiExact)/b, trapz(z_m,N.^2 .* GammaExact)/(N0^2 * b)];
if ~all(abs(norms - 1) < 1e-3) || ~all(abs(G([1 end],:)) < 1e-7,"all")
    error("PaperFigureA1:InvalidModes","Check the rigid-lid boundary conditions and hydrostatic normalization.")
end

% Use the same modal weights and stretched coordinate in both WKBJ sums.
xi = cumtrapz(z_m,N);
Lxi = xi(end);
phase = (pi/Lxi) * xi * j';
PhiIGM = N * b/Lxi;
GammaIGM = N0^2 * b ./ (N * Lxi);
PhiWKBJ = 2 * PhiIGM .* (cos(phase).^2 * H);
GammaWKBJ = 2 * GammaIGM .* (sin(phase).^2 * H);
PhiGM = N / N0;
GammaGM = N0 ./ N;
profiles = table(z_m,N,PhiExact,GammaExact,PhiWKBJ,GammaWKBJ,PhiIGM,GammaIGM,PhiGM,GammaGM);
end
