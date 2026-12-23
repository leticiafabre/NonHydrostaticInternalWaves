function fig = paperFigure3(models,outputDirectory)
% Plot full-depth stratification and variance profiles for Fig. 3.
% Supply the assigned exponential, Northeast Pacific and Agulhas models
% in the order returned by paperFigureModels. The split panels and GM
% reference follow Paper_figures_fixed.mlx.

arguments
    models (1,3) cell
    outputDirectory (1,1) string
end

if any(cellfun(@isempty,models))
    error('PaperFigure3:MissingModel','Supply all three models from paperFigureModels.');
end
if ~isfolder(outputDirectory), mkdir(outputDirectory); end

% The same hydrostatic GM profile is evaluated at each site's physical
% depths. Normalize the vertical velocity spectrum between f and N(z).
f = abs(models{1}.f0);
N0 = 3*2*pi/3600;
b = 1300;
gmScale = 1e4*3.7426/b;
colors = {'#0072BD','#D95319','#7E2F8E'};
titles = {'Stratification ($N$)','$\langle u^2 + \upsilon^2 \rangle$', ...
    '$\langle w^2 \rangle$','$\langle N^2 \eta^2 \rangle$'};
units = {'cycle/day','cm^2/s^2','cm^2/s^2','cm^2/s^2'};
components = {'HKE','VKE','PE'};
ticks = {0:20:80, 0:30:90, 0:0.2:0.6, 0:10:20; ...
         0:60:180, 0:80:240, 0:0.5:1, 0:20:60; ...
         0:25:100, 0:40:80, 0:0.2:0.6, 0:10:30};
limits = [80.1 90.1 0.6 20.1; 180.1 240.1 1 60.1; 100.1 80.1 0.6 30.1];
deepTick = [-2000 -1000 -2000];

fig = figure('Units','pixels','Position',[77 14 640 691],'Color','w');
gap = 0.045;
width = (1-0.10-0.04-3*gap)/4;
height = (1-0.04-0.08-2*gap)/3;
for row = 1:3
    model = models{row};
    z = linspace(-model.Lz,0,1000);
    profiles = cell(1,4);
    profiles{1} = sqrt(model.N2(z))*86400/(2*pi);
    for c = 1:3
        % Convert component energy in m^2/s^2 to variance in cm^2/s^2.
        profiles{c+1} = 2e4*model.verticalVariance(components{c},zVector=z);
    end
    N = N0*exp(z/b);
    I = f*(sqrt(N.^2-f^2)./acos(f./N)-f);
    gm = {[],1.5*gmScale*N/N0,gmScale*I./(N0*N),0.5*gmScale*N/N0};
    y = 1-0.04-row*height-(row-1)*gap;
    masks = {z >= -500,z <= -500};
    yLimits = {[-500 0],[-model.Lz -500]};
    yTicks = {-400:100:0,[-round(model.Lz) deepTick(row) -500]};
    for col = 1:4
        x = 0.10+(col-1)*(width+gap);
        xMax = limits(row,col);
        xTicks = ticks{row,col};
        % Keep the manuscript limits unless the new curve would clip.
        if max(profiles{col}) > xMax
            step = xTicks(2)-xTicks(1);
            xTicks = 0:step:ceil(max(profiles{col})/step)*step;
            xMax = xTicks(end)+0.1;
        end
        for panel = 1:2
            mask = masks{panel};
            pos = [x,y+(panel==1)*0.49*height,width,0.48*height];
            ax = axes('Parent',fig,'Position',pos);
            plot(ax,profiles{col}(mask),z(mask),'Color',colors{row},'LineWidth',2.5)
            hold(ax,'on')
            if col > 1
                plot(ax,gm{col}(mask),z(mask),'k--','LineWidth',1.5)
            end
            set(ax,'YTick',yTicks{panel},'YTickLabel',abs(yTicks{panel}), ...
                'YLim',yLimits{panel},'XTick',xTicks,'XLim',[0 xMax], ...
                'FontSize',10,'Box','on','Layer','top')
            grid(ax,'on')
            if col > 1, ax.YTickLabel = []; end
            if panel == 1
                ax.XTickLabel = [];
                if row == 1
                    title(ax,titles{col},'Interpreter','latex','FontSize',12)
                end
                % Mark the change in depth scale at 500 m.
                dx = 0.04*xMax;
                for edge = [0.6*dx,xMax-1.6*dx]
                    plot(ax,[edge edge+dx],[-475 -525],'k','LineWidth',1.2,'Clipping','off')
                end
            else
                if col == 1, ylabel(ax,'Depth [m]','FontSize',12); end
                if row == 3, xlabel(ax,units{col},'FontSize',11); end
            end
        end
    end
end
exportgraphics(fig,fullfile(outputDirectory,'Figure3-VerticalVariance.png'),'Resolution',600)
end
