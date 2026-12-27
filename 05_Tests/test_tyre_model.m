function T = test_tyre_model(p,out)
    Fz = p(1);
    k = linspace(-0.25,0.25,501);
    a = deg2rad(linspace(-15,15,601));
    h = 1e-6;
    [~,Dx] = longitudinalForce(0,Fz,p);
    [~,Dy] = lateralForce(0,0,Fz,p);
    tol = 1e-8;

    names = ["Zero slip"; "Longitudinal symmetry"; "Lateral symmetry"; ...
        "Longitudinal stiffness"; "Cornering stiffness"; "No contact"; ...
        "Load sensitivity"; "Combined force limit"; "Combined pure slip"; ...
        "Camber thrust sign"; "Aligning moment sign"];
    pass = false(size(names));
    pass(1) = abs(longitudinalForce(0,Fz,p))<tol && abs(lateralForce(0,0,Fz,p))<tol;
    pass(2) = max(abs(longitudinalForce(k,Fz,p)+longitudinalForce(-k,Fz,p)))<tol;
    pass(3) = max(abs(lateralForce(a,0,Fz,p)+lateralForce(-a,0,Fz,p)))<tol;

    Kx = (longitudinalForce(h,Fz,p)-longitudinalForce(-h,Fz,p))/(2*h);
    Ky = (lateralForce(h,0,Fz,p)-lateralForce(-h,0,Fz,p))/(2*h);
    pass(4) = abs(Kx/(p(2)*p(3)*Dx)-1)<1e-6;
    pass(5) = abs(Ky/(p(7)*p(8)*Dy)-1)<1e-6;

    [x,y,m] = combinedForce(0.12,0.12,0,0,p);
    pass(6) = all([x y m]==0);
    [~,DxSweep] = longitudinalForce(0,[1000 3000 6000],p);
    [~,DySweep] = lateralForce(0,0,[1000 3000 6000],p);
    pass(7) = all(diff(DxSweep)>0) && all(diff(DySweep)>0) && ...
        all(diff(DxSweep./[1000 3000 6000])<0) && all(diff(DySweep./[1000 3000 6000])<0);

    [K,A] = meshgrid(k(1:10:end),a(1:10:end));
    [x,y] = combinedForce(K,A,0,Fz,p);
    pass(8) = all(hypot(x./Dx,y./Dy)<=1+tol,'all');
    [x,y] = combinedForce(k,0,0,Fz,p);
    [xl,yl] = combinedForce(0,a,0,Fz,p);
    pass(9) = max(abs(x-longitudinalForce(k,Fz,p)))<tol && ...
        max(abs(y),[],'all')<tol && max(abs(xl),[],'all')<tol && ...
        max(abs(yl-lateralForce(a,0,Fz,p)))<tol;

    pass(10) = lateralForce(0,deg2rad(3),Fz,p)>0 && lateralForce(0,deg2rad(-3),Fz,p)<0;
    [~,y,m] = combinedForce(0,a,0,Fz,p);
    pass(11) = all(y.*m<=tol);

    T = table(names,pass,'VariableNames',{'Test','Passed'});
    writetable(T,fullfile(out,'TY_Model_Tests.csv'));
    disp(T);
    assert(all(pass),'One or more tyre model checks failed.');
end
