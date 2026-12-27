function TY04_Load_Sensitivity(p,out)
    Fz = linspace(1000,6000,101);
    [~,FxLim] = longitudinalForce(0,Fz,p);
    [~,FyLim] = lateralForce(0,0,Fz,p);

    [fig,ax] = tyreFigure('Vertical load [N]','Friction amplitude [-]', ...
        'Vertical load sensitivity');
    plot(ax,Fz,FxLim./Fz,'LineWidth',2,'DisplayName','Longitudinal');
    plot(ax,Fz,FyLim./Fz,'LineWidth',2,'DisplayName','Lateral');
    xline(ax,p(1),'--','Nominal load','HandleVisibility','off');
    legend(ax,'Location','northeast');
    exportgraphics(fig,fullfile(out,'TY_03_Load_Sensitivity.png'),'Resolution',300);
end
