function models = build_tyre_models(root,p)
    if nargin < 1
        root = fileparts(fileparts(mfilename('fullpath')));
    end
    addpath(genpath(fullfile(root,'02_Models')),fullfile(root,'03_Analysis'));
    if nargin < 2
        p = TY01_Reference_Tyre(root);
    end
    load_system('simulink');

    folders = ["Magic Formula","Longitudinal","Lateral","Combined_Slip"];
    names = ["TY_Magic_Formula","TY_Longitudinal","TY_Lateral","TY_Combined_Slip"];
    models = strings(1,4);
    for i = 1:4
        models(i) = fullfile(root,'02_Models',folders(i),names(i)+".slx");
        startModel(names(i));
    end

    % Magic Formula
    m = names(1);
    inputs(m,["Slip","B","C","D","E"]);
    fblock(m,"Magic Formula",fileread(which('magicFormula')),[235 80 420 245]);
    for i = 1:5
        labels = ["Slip","B","C","D","E"];
        wire(m,labels(i),1,"Magic Formula",i);
    end
    outputs(m,"Force",530);
    wire(m,"Magic Formula",1,"Force",1);

    % Pure longitudinal
    m = names(2);
    inputs(m,["Kappa","Fz"]);
    constants(m,p,[40 190 135 220]);
    fblock(m,"Longitudinal tyre",body('longitudinalForce',true),[235 50 420 195]);
    wire(m,"Kappa",1,"Longitudinal tyre",1);
    wire(m,"Fz",1,"Longitudinal tyre",2);
    wire(m,"Parameters",1,"Longitudinal tyre",3);
    outputs(m,["Fx","FxLimit"],530);
    wire(m,"Longitudinal tyre",1,"Fx",1);
    wire(m,"Longitudinal tyre",2,"FxLimit",1);

    % Pure lateral
    m = names(3);
    inputs(m,["Alpha","Gamma","Fz"]);
    constants(m,p,[40 240 135 270]);
    fblock(m,"Lateral tyre",body('lateralForce',true),[235 50 420 240]);
    labels = ["Alpha","Gamma","Fz","Parameters"];
    for i = 1:4, wire(m,labels(i),1,"Lateral tyre",i); end
    outputs(m,["Fy","FyLimit","Trail"],530);
    labels = ["Fy","FyLimit","Trail"];
    for i = 1:3, wire(m,"Lateral tyre",i,labels(i),1); end

    % Combined slip with separate pure force blocks
    m = names(4);
    inputs(m,["Kappa","Alpha","Gamma","Fz"]);
    constants(m,p,[40 300 135 330]);
    fblock(m,"Longitudinal tyre",body('longitudinalForce',true),[225 35 405 150]);
    fblock(m,"Lateral tyre",body('lateralForce',true),[225 195 405 345]);
    fblock(m,"Friction ellipse and Mz",body('limitCombinedForce',false),[520 90 730 305]);
    labels = ["Kappa","Fz","Parameters"];
    for i = 1:3, wire(m,labels(i),1,"Longitudinal tyre",i); end
    labels = ["Alpha","Gamma","Fz","Parameters"];
    for i = 1:4, wire(m,labels(i),1,"Lateral tyre",i); end
    wire(m,"Longitudinal tyre",1,"Friction ellipse and Mz",1);
    wire(m,"Lateral tyre",1,"Friction ellipse and Mz",2);
    wire(m,"Longitudinal tyre",2,"Friction ellipse and Mz",3);
    wire(m,"Lateral tyre",2,"Friction ellipse and Mz",4);
    wire(m,"Lateral tyre",3,"Friction ellipse and Mz",5);
    outputs(m,["Fx","Fy","Mz"],810);
    labels = ["Fx","Fy","Mz"];
    for i = 1:3, wire(m,"Friction ellipse and Mz",i,labels(i),1); end

    for i = 1:4
        save_system(names(i),models(i));
        close_system(names(i),0);
    end
    disp(models');
end

function startModel(m)
    if bdIsLoaded(m), close_system(m,0); end
    new_system(m);
    set_param(m,'SolverType','Fixed-step','Solver','FixedStepDiscrete', ...
        'FixedStep','0.01','StopTime','1','SaveTime','on','TimeSaveName','tout', ...
        'SaveOutput','on','OutputSaveName','yout','SaveFormat','Array', ...
        'ReturnWorkspaceOutputs','on');
end

function inputs(m,labels)
    for i = 1:numel(labels)
        y = 40+(i-1)*55;
        add_block('simulink/Ports & Subsystems/In1',m+"/"+labels(i), ...
            'Port',num2str(i),'Position',[35 y 65 y+20], ...
            'OutDataTypeStr','double','SampleTime','0.01');
    end
end

function outputs(m,labels,x)
    for i = 1:numel(labels)
        y = 70+(i-1)*65;
        add_block('simulink/Ports & Subsystems/Out1',m+"/"+labels(i), ...
            'Port',num2str(i),'Position',[x y x+30 y+20]);
    end
end

function constants(m,p,pos)
    add_block('simulink/Sources/Constant',m+"/Parameters", ...
        'Value',mat2str(p,17),'Position',pos,'SampleTime','inf');
end

function fblock(m,label,code,pos)
    path = m+"/"+label;
    add_block('simulink/User-Defined Functions/MATLAB Function',path,'Position',pos);
    chart = find(get_param(m,'Object'),'-isa','Stateflow.EMChart','Path',char(path));
    chart.Script = code;
end

function code = body(name,useMF)
    code = fileread(which(name));
    if useMF
        code = [code newline fileread(which('magicFormula'))];
    end
end

function wire(m,src,srcPort,dst,dstPort)
    add_line(m,src+"/"+string(srcPort),dst+"/"+string(dstPort),'autorouting','on');
end
