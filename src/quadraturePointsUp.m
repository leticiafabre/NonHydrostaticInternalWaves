function [z_g, G, F, h, mMax, N2, f] = quadraturePointsUp(nPoints)
%QUADRATUREPOINTS Compute and plot Gauss quadrature points for vertical modes.
%
%   [z_g, G, F, h, mMax, N2, f] = quadraturePoints(nPoints)
%
%   This function computes the vertical modes and Gauss quadrature points
%   for an exponential stratification profile using a range of horizontal
%   wavelengths. It then creates a five-panel figure showing:
%
%       1. Stratification profile N(z)
%       2. Vertical structure function G_K^j for lambda = 100 km
%       3. Quadrature points as a function of horizontal wavelength
%       4. Same quadrature-point panel continued
%       5. Vertical structure function G_K^j for lambda = 100 m
%
%   INPUT
%       nPoints : Number of quadrature points. Also determines the plotted
%                 vertical mode index j = nPoints - 1.
%
%   OUTPUTS
%       z_g  : Gauss quadrature points for each horizontal wavenumber
%       G    : G vertical modes for selected mode index
%       F    : F vertical modes for selected mode index
%       h    : Equivalent depths for selected mode index
%       mMax : Maximum quadrature spacing diagnostic
%       N2   : Stratification profile N^2(z)
%       f    : Coriolis frequency
%

arguments
    nPoints (1,1) double {mustBeGreaterThanOrEqual(nPoints,2)}
end

% ========================================================
% Parameters
% ========================================================
N = 264;
N0 = 3 * 2*pi/3600;
L_gm = 1300;

zIn = [-4000, 0];
z = linspace(min(zIn), max(zIn), N+1);

latitude = 33;
modeIndex = nPoints - 1;

upperBoundary = UpperBoundary.rigidLid;
normalization = Normalization.kConstant;

rhoFunc = @(z) N0^2 * exp(2*z/L_gm);

% Horizontal wavelengths and wavenumbers
wavelength = 10.^(5:-0.2:2);   % 100 km to 100 m
k = (2*pi) ./ wavelength;

nK = length(k);

% ========================================================
% Preallocate arrays
% ========================================================
z_g = zeros(nPoints, nK);
F   = zeros(length(z), nK);
G   = zeros(length(z), nK);
h   = zeros(1, nK);

% ========================================================
% Compute modes and quadrature points
% ========================================================
for iK = 1:nK

    im = InternalModesSpectral( ...
        N2 = rhoFunc, ...
        zIn = zIn, ...
        zOut = z, ...
        latitude = latitude, ...
        nModes = N);

    im.normalization = normalization;
    im.upperBoundary = upperBoundary;

    [FiK, GiK, hiK, ~] = im.ModesAtWavenumber(k(iK));

    F(:,iK) = FiK(:,modeIndex);
    G(:,iK) = GiK(:,modeIndex);
    h(iK)   = hiK(modeIndex);

    z_g(:,iK) = im.GaussQuadraturePointsForModesAtWavenumber(nPoints, k(iK));
end

% ========================================================
% Diagnostics
% ========================================================
if nPoints == 2
    mMax = diff(z_g, 1);
elseif nPoints == 3
    mMax = diff(z_g(2:end,:), 1);
else
    mMax = max(diff(z_g(2:end,:), 1));
end

N2 = im.N2;
f  = im.f0;

% ========================================================
% Plot
% ========================================================
figure
set(gcf, 'Units', 'centimeters', 'Position', [5, 5, 25, 15]);

colorOrder = get(gca, 'ColorOrder');

% Common positive depth ticks
ytickVals = [-4000 -3000 -2000 -1000 0];
ytickLabs = string(abs(ytickVals));

% ---------------- Panel 1: N(z)
subplot(1,5,1)
plot(sqrt(im.N2) * 3600/(2*pi), im.z, 'k', 'LineWidth', 1.5)

ylabel('Depth [m]')
xlabel('cph')
title('$N(z)$', 'Interpreter', 'latex')

yticks(ytickVals)
yticklabels(ytickLabs)

ax = gca;
ax.FontSize = 12;

% ---------------- Panel 2: G mode, lambda = 100 km
subplot(1,5,2)
plot(G(:,1), im.z, 'k', 'LineWidth', 1.5)
hold on
xline(0)

for j = 1:size(z_g,1)
    jc = mod(j-1, size(colorOrder,1)) + 1;
    yline(z_g(j,1), 'Color', colorOrder(jc,:), 'LineWidth', 1.5)
end

yticks(ytickVals)
yticklabels([])
xlabel("(Dimensionless)")

title('$G^{j=12}_K$ for $\lambda = 100$ km', 'Interpreter', 'latex')

ax = gca;
ax.FontSize = 12;

% ---------------- Panels 3-4: Quadrature points
subplot(1,5,[3 4])
plot(log10(k), z_g, 'LineWidth', 1.5)

xlim([min(log10(k)) max(log10(k))])
xticks(log10(2*pi ./ [1e5 1e4 1e3 1e2]))
%xticklabels({'100 km','10 km','1 km','100 m'})
xticklabels([])

yticks(ytickVals)
yticklabels([])

%xlabel('Wavelength')
title('Quadrature points, mode 12','Interpreter', 'latex')

ax = gca;
ax.FontSize = 12;

% ---------------- Panel 5: G mode, lambda = 100 m
subplot(1,5,5)
plot(G(:,end), im.z, 'k', 'LineWidth', 1.5)
hold on
xline(0)

for j = 1:size(z_g,1)
    jc = mod(j-1, size(colorOrder,1)) + 1;
    yline(z_g(j,end), 'Color', colorOrder(jc,:), 'LineWidth', 1.5)
end

yticks(ytickVals)
yticklabels([])
xlabel("(Dimensionless)")

title('$G^{j=12}_K$ for $\lambda = 100$ m', 'Interpreter', 'latex')

ax = gca;
ax.FontSize = 12;

% ========================================================
% Export
% ========================================================
exportgraphics(gcf, ['quadPoints', num2str(nPoints), '.png'], ...
    'Resolution', 300);

end