function TY02_Longitudinal(p,out)
    kappa = linspace(-0.25,0.25,501);
    loads = [1000 2000 3000 4500 6000];

    [fig,ax] = tyreFigure('Slip ratio [%]','Longitudinal force [N]', ...
        'Pure longitudinal slip');
    for Fz = loads
        Fx = longitudinalForce(kappa,Fz,p);
        plot(ax,100*kappa,Fx,'LineWidth',1.8,'DisplayName',sprintf('%g N',Fz));
    end
    legend(ax,'Location','northwest');
    exportgraphics(fig,fullfile(out,'TY_01_Longitudinal.png'),'Resolution',300);
end
