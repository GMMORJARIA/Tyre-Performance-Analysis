function T = TY09_Performance_Summary(p,out)
    loads = [1000 2000 3000 4500 6000]';
    k = linspace(0,0.25,5001);
    a = deg2rad(linspace(0,15,5001));
    n = numel(loads);
    peakFx = zeros(n,1); peakFy = peakFx;
    peakK = peakFx; peakA = peakFx; Kx = peakFx; Ky = peakFx;

    for i = 1:n
        [Fx,Dx] = longitudinalForce(k,loads(i),p);
        [Fy,Dy] = lateralForce(a,0,loads(i),p);
        [peakFx(i),ix] = max(Fx);
        [peakFy(i),iy] = max(Fy);
        peakK(i) = 100*k(ix);
        peakA(i) = rad2deg(a(iy));
        Kx(i) = p(2)*p(3)*Dx;
        Ky(i) = p(7)*p(8)*Dy;
    end
    T = table(loads,peakFx,peakFy,peakK,peakA,peakFx./loads,peakFy./loads,Kx,Ky, ...
        'VariableNames',{'Fz_N','PeakFx_N','PeakFy_N','SlipAtPeak_pct', ...
        'AngleAtPeak_deg','PeakMuX','PeakMuY','SlipStiffness_N_per_ratio','CorneringStiffness_N_per_rad'});
    writetable(T,fullfile(out,'TY_Performance_Summary.csv'));
    disp(T);
end
