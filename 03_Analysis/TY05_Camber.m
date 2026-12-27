function TY05_Camber(p,out)
    alpha = deg2rad(linspace(-15,15,601));
    camber = [-5 -2.5 0 2.5 5];

    [fig,ax] = tyreFigure('Slip angle [deg]','Lateral force [N]', ...
        'Camber sensitivity at nominal load');
    for g = camber
        Fy = lateralForce(alpha,deg2rad(g),p(1),p);
        plot(ax,rad2deg(alpha),Fy,'LineWidth',1.8,'DisplayName',sprintf('%g deg',g));
    end
    legend(ax,'Location','northwest');
    exportgraphics(fig,fullfile(out,'TY_04_Camber.png'),'Resolution',300);
end
