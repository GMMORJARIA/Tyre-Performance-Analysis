function [Fx,FxLim] = longitudinalForce(kappa,Fz,p)
    Fz = max(Fz,0);
    loadRatio = max(Fz./p(1),eps);
    mu = p(4).*loadRatio.^(-p(6));
    FxLim = mu.*Fz;

    Fx = magicFormula(kappa,p(2),p(3),FxLim,p(5));
end
