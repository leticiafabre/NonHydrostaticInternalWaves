function fig = paperFigureA1(outputDirectory,options)
% Reproduce the appendix comparison of vertical structure functions.
%
% By default, plot the archived structure functions. Use recompute=true
% to solve for rigid-lid modes from the archived stratification with
% InternalModes and Chebfun. Supplying atlasFile reads the original atlas.
%
% - Parameter outputDirectory: folder for the regenerated figure
% - Parameter recompute: recalculate the structure functions and export the CSV
% - Parameter atlasFile: optional path to VerticalModeAtlas-01.nc
% - Returns fig: figure containing the two panels of normalized profiles

arguments (Input)
    outputDirectory (1,1) string = pwd
    options.recompute (1,1) logical = false
    options.atlasFile (1,1) string = ""
end
arguments (Output)
    fig (1,1) matlab.ui.Figure
end

profileFile = "FigureA1-StructureFunctions.csv";
if ~isfolder(outputDirectory)
    mkdir(outputDirectory)
end
if options.recompute || options.atlasFile ~= ""
    sites = paperStratificationProfiles(options.atlasFile);
    profiles = structureFunctions(sites.appendix);
    writetable(profiles,fullfile(outputDirectory,profileFile))
else
    repo = fileparts(fileparts(mfilename("fullpath")));
    profiles = readtable(fullfile(repo,"revisions","data",profileFile));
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

function profiles = structureFunctions(site)
% Use the atlas stratification only. Its stored modes have a free surface.
N2 = site.N2;
z = site.z;
N2fun = @(q) interp1(z,N2,q,"linear","extrap");
% Retain every atlas level and resolve the integrals between levels.
z_m = unique([z; linspace(z(1),0,1025)'; -10]);
N = sqrt(N2fun(z_m));
b = 1300;       % m
N0 = 5.2e-3;    % rad/s
j = (1:128)';
H = (j + 3).^(-5/2);
H = H / sum(H);

% Setting both K and f to zero recovers the appendix's hydrostatic
% eigenproblem, with weight N^2/g and integral(F_j^2) = h_j.
[solver,g] = paperModeSolver(z_m,numel(j),N2=N2fun,latitude=site.latitude,rotationRate=0,nEVP=1024);
[F,G,h] = solver.modesAtWavenumber(0);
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
