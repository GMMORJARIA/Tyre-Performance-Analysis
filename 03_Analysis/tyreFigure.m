function [fig,ax,colours] = tyreFigure(xLabel,yLabel,heading)
    colours = [0.54 0.16 0.23; 0.09 0.43 0.42; 0.25 0.35 0.55; ...
               0.42 0.42 0.45; 0.70 0.44 0.22];
    fig = figure('Color','w','Position',[100 100 1050 650]);
    ax = axes(fig,'FontSize',13,'LineWidth',0.9,'Box','on');
    colororder(ax,colours);
    hold(ax,'on'); grid(ax,'on');
    ax.GridAlpha = 0.15;
    xlabel(ax,xLabel); ylabel(ax,yLabel);
    title(ax,heading,'FontWeight','normal');
    subtitle(ax,'Illustrative tyre model | assumed coefficients');
end
