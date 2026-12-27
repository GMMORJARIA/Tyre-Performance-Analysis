function TY03_Lateral(p,out)
    alpha = deg2rad(linspace(-15,15,601));
    loads = [1000 2000 3000 4500 6000];

    [fig,ax] = tyreFigure('Slip angle [deg]','Lateral force [N]', ...
        'Pure lateral slip');
    for Fz = loads
        Fy = lateralForce(alpha,0,Fz,p);
        plot(ax,rad2deg(alpha),Fy,'LineWidth',1.8,'DisplayName',sprintf('%g N',Fz));
    end
    legend(ax,'Location','northwest');
    exportgraphics(fig,fullfile(out,'TY_02_Lateral.png'),'Resolution',300);
end
