
function [z_g,G,F,h,mMax,N2,f] = quadraturePoints(nPoints)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here

arguments
    nPoints (1,1) double {mustBeGreaterThanOrEqual(nPoints,2)} 
end

N = 264;
N0 = 3*2*pi/3600;
L_gm = 1300;
rhoFunc = @(z) N0*N0*exp(2*z/L_gm);



%[rhoFunc, ~, zIn] = InternalModes.StratificationProfileWithName('exponential');

zIn = [-4000, 0];
z = linspace(min(zIn),max(zIn),N+1);
upperBoundary = UpperBoundary.rigidLid;
normalization = Normalization.kConstant;



wavelength = 10.^(5:-0.2:2);
k = (2*pi)./wavelength;
z_g = zeros(nPoints,length(k));



for iK=1:length(k)    
    
    %Whey InternalModesWKBSpectral and not InternalModesSpectral
    % What nEVP means? number of points in the eigenvalue problem
    
    im = InternalModesSpectral(N2=rhoFunc,zIn=zIn,zOut=z,latitude=33,nModes=N);
    %im = InternalModesWKB(N2=rhoFunc,zIn=zIn,zOut=z,latitude=33,nModes=N);

    [FiK,GiK,hiK,omegaiK] = im.ModesAtWavenumber(k(iK));
    F(:,iK)= FiK(:,nPoints-1);  
    G(:,iK)= GiK(:,nPoints-1);
    h(iK)=hiK(nPoints-1);

    im.normalization = normalization;
    im.upperBoundary = upperBoundary;  
    
    z_g(:,iK) = im.GaussQuadraturePointsForModesAtWavenumber(nPoints,k(iK));
    
   % im = InternalModesSpectral(N2=rhoFunc,zIn=zIn,zOut=z_g,latitude=33,nModes=N);
   % [FiK,GiK,hiK,omegaiK] = im.ModesAtWavenumber(k(iK)); %modes at quadrature points and not equally spaced

end
if nPoints==2
    mMax=diff(z_g,1);
elseif nPoints==3
    mMax=diff(z_g(2:end,:),1);
else
    mMax=max(diff(z_g(2:end,:),1));
end
N2=im.N2;
f=im.f0;
%%%%%%%%
figure

colorOrder = get(gca, 'ColorOrder');


subplot(1,5,1)
plot(sqrt(im.N2)*3600/(2*pi),im.z,'k',LineWidth=1.5)
ylabel('depth [m]')
xlabel('cph')
title('N(z)')

ax=gca;
ax.FontSize = 12;

subplot(1,5,2)
plot(G(:,1),im.z,'k',LineWidth=1.5);
hold on
xline(0)

for j=1:size(z_g,1)   
    if j>7
        jc=j-7;
    else
        jc=j;
    end    
    yline(z_g(j,1),'Color',colorOrder(jc,:),LineWidth=1.5)
end
yticklabels([])
title('G for K = 100km')

ax=gca;
ax.FontSize = 12;

subplot(1,5,[3 4])
plot(log10(k),z_g,LineWidth=1.5)
%xlabel('wavelength')
yticklabels([])
xlim([min(log10(k)) max(log10(k))])
xticks(log10(2*pi./[1e5 1e4 1e3 1e2 1e1]))
xticklabels([])
%xticklabels({'100 km','10 km', '1 km', '100 m', '10 m'})
title(['Quadrature points, mode ', num2str(nPoints)])

ax=gca;
ax.FontSize = 12;

subplot(1,5,5)
plot(G(:,end),im.z,'k',LineWidth=1.5);
hold on


for j=1:size(z_g,1)
    if j>7
        jc=j-7;
    else
        jc=j;
    end   
    yline(z_g(j,end),'Color',colorOrder(jc,:),LineWidth=1.5)
end

yticklabels([])
title('G for K = 100m')


ax=gca;
ax.FontSize = 12;



set(gcf, 'Units', 'centimeters', 'Position', [5,5, 25, 15]);

exportgraphics(gcf, ['quadPoints',num2str(nPoints),'.png'], ...
    'Resolution', 300);

figure(2)
end
