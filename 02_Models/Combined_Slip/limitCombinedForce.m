function [Fx,Fy,Mz] = limitCombinedForce(Fx0,Fy0,FxLim,FyLim,trail)
    utilisation = hypot(Fx0./max(FxLim,eps),Fy0./max(FyLim,eps));
    scale = max(1,utilisation);

    Fx = Fx0./scale;
    Fy = Fy0./scale;
    Mz = -trail.*Fy;
end
