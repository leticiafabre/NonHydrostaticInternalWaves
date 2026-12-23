function fig = paperFigure6(outputDirectory,options)
% Plot the along-track slope and strain spectra for Figure 6.
%
% By default, read both models' archived curves. With recompute=true,
% solve the nonhydrostatic model and integrate the continuous GM spectrum.
% Only the numerical model can be reused from a previous calculation.
%
% - Parameter outputDirectory: folder for the PNG and any regenerated data
% - Parameter recompute: regenerate both spectra from the survey profile
% - Parameter atlasFile: optional atlas in place of the archived survey profile
% - Parameter cacheDirectory: optional folder for the numerical spectra
% - Returns fig: figure containing the two towed spectra

arguments
    outputDirectory (1,1) string = pwd
    options.recompute (1,1) logical = false
    options.atlasFile (1,1) string = ""
    options.cacheDirectory (1,1) string = ""
end

if ~isfolder(outputDirectory), mkdir(outputDirectory); end
dataFile = "Figure6-SlopeStrain.mat";
if options.recompute || options.atlasFile ~= ""
    profiles = paperStratificationProfiles(options.atlasFile);
    site = profiles.survey;
    z = (-116.5:-69.5).';
    N = mean(sqrt(interp1(site.z,site.N2,z,'linear','extrap')));
    % Retain the radial grid, transect grid and observation band endpoints.
    K = 2*pi*logspace(log10(1/100e3),log10(1/10),300);
    nK = 1+ceil(319*log10(250e3/10)/log10(250e3/50));
    k = unique([2*pi*logspace(log10(1/250e3),log10(1/10),nK),2*pi*(1./[250e3 5000 1000 200 50]),K([1 end])]);
    nh = figure6Nonhydrostatic(site,z,K,k,options.cacheDirectory);
    gm = figure6Hydrostatic(nh,z,N);
    save(fullfile(outputDirectory,dataFile),"gm","nh","z")
else
    repo = fileparts(fileparts(mfilename("fullpath")));
    data = load(fullfile(repo,"revisions","data",dataFile),"gm","nh");
    gm = data.gm;
    nh = data.nh;
end

fig = plotSpectra(gm,nh);
file = "slopeStrainHorizontalComparisonAtlasTwoBands_K100km_10m_nK300_nJ128_GMBinned10perDecade.png";
print(fig,fullfile(outputDirectory,file),'-dpng','-r600')
end

function fig = plotSpectra(gm,nh)
% Match the manuscript layout from the spectrum toolbox's towed comparison.
sizePixels = [790 1143];
scale = 0.8;
figureScale = 0.90*scale;
paperSize = figureScale*sizePixels/100;
displaySize = round(figureScale*sizePixels*1000/sizePixels(2));
fig = figure('Color','w','Units','pixels','Position',[100 80 displaySize]);
set(fig,'PaperUnits','inches','PaperSize',paperSize,'PaperPositionMode','manual','PaperPosition',[0 0 paperSize])
height = 628*426/619;
positions = [111 155+height+39 628 height; 111 155 628 height]./[sizePixels sizePixels];
models = {gm,nh};
styles = {'--','-'};
widths = scale*[2.4 3.3];
names = {'GM','Nonhydrostatic'};
colors = [0 0.50 0.20; 0.01 0.35 0.62];
fields = {'slope','strain'};
labels = {'$\Phi[\eta_x]\; (\mathrm{cpm}^{-1})$','$\Phi[\eta_z]\; (\mathrm{cpm}^{-1})$'};
panelNames = {'(a) Horizontal slope','(b) Vertical strain'};
alignments = {'right','left'};
labelX = [0.975 0.025];
limits = [1/100e3 1/50];
axesList = gobjects(1,2);
for p = 1:2
    pos = positions(p,:);
    ax = axes('Parent',fig,'Position',pos,'PositionConstraint','innerposition','Tag','WavenumberAxis', ...
        'XScale','log','YScale','log','Box','on','Layer','top','TickDir','in','FontName','Times New Roman', ...
        'FontSize',18.5*scale,'LineWidth',0.85*scale,'XGrid','on','YGrid','on', ...
        'XMinorGrid','on','YMinorGrid','on','GridLineStyle',':');
    axesList(p) = ax;
    hold(ax,'on')
    for i = 1:2
        model = models{i};
        for band = 1:2
            % Convert angular wavenumbers and densities together.
            power = 2*pi*model.(fields{p})(band,:);
            power(power<=0) = NaN;
            line = plot(ax,model.k/(2*pi),power,'Color',colors(band,:),'LineStyle',styles{i}, ...
                'LineWidth',widths(i),'DisplayName',gm.labels{band});
            if i==1, line.HandleVisibility = 'off'; end
        end
    end
    for i = 1:2
        plot(ax,NaN,NaN,'Color',[0.2 0.2 0.2],'LineStyle',styles{i},'LineWidth',widths(i),'DisplayName',names{i})
    end
    xlim(ax,limits)
    xticks(ax,10.^(-5:-2))
    ylabel(ax,labels{p},'Interpreter','latex','FontSize',21*scale)
    if p==1
        ylim(ax,[1e-7 1e1])
        yticks(ax,10.^(-7:2:1))
        referenceLine(ax,[1e-3 1e-2],0.18,3/4,'$k_x^{3/4}$',0.16,'bottom',scale)
    else
        ylim(ax,[1e-4 1e4])
        yticks(ax,10.^(-4:2:4))
        xlabel(ax,'$k_x\; (\mathrm{cpm})$','Interpreter','latex','FontSize',21*scale)
        referenceLine(ax,[2e-4 1.7e-3],2.15,-2,'$k_x^{-2}$',-0.22,'top',scale)
        referenceLine(ax,[1e-3 1e-2],176,-4/3,'$k_x^{-4/3}$',0.16,'bottom',scale)
    end
    text(ax,labelX(p),0.05,panelNames{p},'Units','normalized','HorizontalAlignment',alignments{p}, ...
        'VerticalAlignment','bottom','FontName','Helvetica','FontWeight','bold','FontSize',16*scale)
    if p==1
        ax.XTickLabel = {};
        key = legend(ax,'Orientation','horizontal','NumColumns',4,'Color','w','FontSize',16*scale,'Units','normalized');
        key.ItemTokenSize(1) = 0.85*key.ItemTokenSize(1);
        key.Position(1:2) = [pos(1)+(pos(3)-key.Position(3))/2 0.006];
    end
end

top = axes('Parent',fig,'Position',positions(1,:),'PositionConstraint','innerposition','Tag','WavelengthAxis', ...
    'Color','none','XScale','log','XLim',limits,'XAxisLocation','top','XTick',1./[100e3 20e3 5e3 1e3 300 50], ...
    'XTickLabel',{'100 km','20 km','5 km','1 km','300 m','50 m'},'XTickLabelRotation',0, ...
    'YColor','none','YTick',[],'Box','off','TickDir','in','FontName','Times New Roman','FontSize',17.5*scale, ...
    'LineWidth',0.85*scale,'HitTest','off','PickableParts','none');
disableDefaultInteractivity(top)
xlabel(top,'Horizontal wavelength','FontSize',20*scale)
linkaxes([axesList top],'x')
end

function referenceLine(ax,k,level,exponent,label,offset,alignment,scale)
power = level*(k/k(1)).^exponent;
curve = plot(ax,k,power,'k:','LineWidth',1.6*scale,'HandleVisibility','off');
uistack(curve,'bottom')
text(ax,sqrt(prod(k)),sqrt(prod(power))*10^offset,label,'Interpreter','latex','FontSize',18*scale, ...
    'Color','k','HorizontalAlignment','center','VerticalAlignment',alignment,'Margin',3*scale)
end
