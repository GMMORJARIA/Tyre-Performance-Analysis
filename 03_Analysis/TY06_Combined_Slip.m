function TY06_Combined_Slip(p,out)
    alpha = deg2rad(linspace(-15,15,601));
    slips = [0 0.02 0.04 0.06 0.108];

    [fig,ax] = tyreFigure('Slip angle [deg]','Lateral force [N]', ...
        'Combined slip at nominal load');
    for k = slips
        [~,Fy] = combinedForce(k,alpha,0,p(1),p);
        plot(ax,rad2deg(alpha),Fy,'LineWidth',1.8,'DisplayName',sprintf('%g %% slip',100*k));
    end
    legend(ax,'Location','northwest');
    exportgraphics(fig,fullfile(out,'TY_05_Combined_Slip.png'),'Resolution',300);

    [K,A] = meshgrid(linspace(-0.25,0.25,81),deg2rad(linspace(-15,15,81)));
    [Fx,Fy] = combinedForce(K,A,0,p(1),p);
    [~,Dx] = longitudinalForce(0,p(1),p);
    [~,Dy] = lateralForce(0,0,p(1),p);
    theta = linspace(0,2*pi,401);
    [fig,ax,colours] = tyreFigure('Longitudinal force [N]','Lateral force [N]', ...
        'Combined force envelope');
    set(fig,'Position',[100 100 760 760]);
    scatter(ax,Fx(:),Fy(:),7,colours(2,:),'filled','MarkerFaceAlpha',0.20, ...
        'DisplayName','Calculated slip combinations');
    plot(ax,Dx*cos(theta),Dy*sin(theta),'Color',colours(1,:), ...
        'LineWidth',2,'DisplayName','Friction ellipse limit');
    axis(ax,'equal');
    xlim(ax,1.1*[-Dx Dx]); ylim(ax,1.1*[-Dy Dy]);
    legend(ax,'Location','southoutside');
    exportgraphics(fig,fullfile(out,'TY_06_Friction_Ellipse.png'),'Resolution',300);
end
