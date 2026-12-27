function T = TY08_Compare_Simulink(root,p,models,out)
    if nargin < 4
        root = fileparts(fileparts(mfilename('fullpath')));
        addpath(genpath(fullfile(root,'02_Models')),fullfile(root,'03_Analysis'));
        p = TY01_Reference_Tyre(root);
        out = fullfile(root,'06_Results');
        if ~isfolder(out), mkdir(out); end
        models = build_tyre_models(root,p);
    end

    t = (0:0.01:1)';
    k = linspace(-0.25,0.25,numel(t))';
    a = deg2rad(linspace(-15,15,numel(t)))';
    g = deg2rad(2)*ones(size(t));
    z = linspace(1000,6000,numel(t))';
    onesT = ones(size(t));

    U = { [k,p(2)*onesT,p(3)*onesT,p(4)*p(1)*onesT,p(5)*onesT], ...
          [k,z], [a,g,z], [k,a,g,z] };
    [fx,dx] = longitudinalForce(k,z,p);
    [fy,dy,trail] = lateralForce(a,g,z,p);
    [cx,cy,mz] = combinedForce(k,a,g,z,p);
    Y = {magicFormula(k,p(2),p(3),p(4)*p(1),p(5)), ...
        [fx dx],[fy dy trail],[cx cy mz]};

    names = strings(4,1);
    errorMax = zeros(4,1);
    passed = false(4,1);
    for i = 1:4
        load_system(models(i));
        [~,name] = fileparts(models(i));
        names(i) = string(name);
        in = Simulink.SimulationInput(name);
        in = in.setExternalInput([t U{i}]);
        result = sim(in);
        actual = result.yout;
        assert(isequal(size(actual),size(Y{i})),'Unexpected output dimensions.');
        assert(numel(result.tout)==numel(t) && max(abs(result.tout(:)-t))<1e-10, ...
            'Unexpected simulation time grid.');
        errorMax(i) = max(abs(actual-Y{i}),[],'all');
        passed(i) = errorMax(i)<1e-8;
        close_system(name,0);
    end
    T = table(names,errorMax,passed,'VariableNames',{'Model','MaxAbsoluteError','Passed'});
    writetable(T,fullfile(out,'TY_Simulink_Checks.csv'));
    disp(T);
    assert(all(passed),'MATLAB and Simulink outputs differ.');
end
