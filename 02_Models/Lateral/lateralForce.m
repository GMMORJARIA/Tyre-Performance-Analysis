function [Fy,FyLim,trail] = lateralForce(alpha,gamma,Fz,p)
    Fz = max(Fz,0);
    loadRatio = max(Fz./p(1),eps);
    alphaEff = alpha+p(12).*gamma;
    camberFactor = max(0,1-p(13).*gamma.^2);
    mu = p(9).*loadRatio.^(-p(11)).*camberFactor;
    FyLim = mu.*Fz;

    Fy = magicFormula(alphaEff,p(7),p(8),FyLim,p(10));
    trail = p(14).*loadRatio.^(-p(16)).*exp(-(alphaEff./p(15)).^2);
    trail = trail.*(Fz>0);
end
