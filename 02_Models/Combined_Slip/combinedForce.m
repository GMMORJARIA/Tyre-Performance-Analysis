function [Fx,Fy,Mz] = combinedForce(kappa,alpha,gamma,Fz,p)
    [Fx0,FxLim] = longitudinalForce(kappa,Fz,p);
    [Fy0,FyLim,trail] = lateralForce(alpha,gamma,Fz,p);
    [Fx,Fy,Mz] = limitCombinedForce(Fx0,Fy0,FxLim,FyLim,trail);
end
