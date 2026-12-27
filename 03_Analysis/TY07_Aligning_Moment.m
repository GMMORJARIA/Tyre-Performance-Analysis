function TY07_Aligning_Moment(p,out)
    alpha = deg2rad(linspace(-15,15,601));
    loads = [1000 2000 3000 4500 6000];

    [fig,ax] = tyreFigure('Slip angle [deg]','Self-aligning moment [N m]', ...
        'Pneumatic trail approximation');
    for Fz = loads
        [~,~,Mz] = combinedForce(0,alpha,0,Fz,p);
        plot(ax,rad2deg(alpha),Mz,'LineWidth',1.8,'DisplayName',sprintf('%g N',Fz));
    end
    legend(ax,'Location','northeast');
    exportgraphics(fig,fullfile(out,'TY_07_Aligning_Moment.png'),'Resolution',300);
end
