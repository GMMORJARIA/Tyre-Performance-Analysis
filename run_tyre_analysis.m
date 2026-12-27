function run_tyre_analysis(runSimulink)

    if nargin == 0
        runSimulink = true;
    end

    root = fileparts(mfilename('fullpath'));

    addpath(genpath(fullfile(root,'02_Models')));
    addpath(fullfile(root,'03_Analysis'), ...
            fullfile(root,'04_Validation'), ...
            fullfile(root,'05_Tests'));

    out = fullfile(root,'06_Results');

    if ~isfolder(out)
        mkdir(out);
    end

    close all;

    %% 01 - Reference Parameters

    p = TY01_Reference_Tyre(root);

    %% 02 - Numerical Verification

    test_tyre_model(p,out);

    %% 03 - Tyre Performance Analysis

    TY02_Longitudinal(p,out);
    TY03_Lateral(p,out);
    TY04_Load_Sensitivity(p,out);
    TY05_Camber(p,out);
    TY06_Combined_Slip(p,out);
    TY07_Aligning_Moment(p,out);
    TY09_Performance_Summary(p,out);

    %% 04 - Simulink Verification

    if runSimulink

        try

            models = [
                string(fullfile(root,'02_Models','Magic Formula','TY_Magic_Formula.slx'))
                string(fullfile(root,'02_Models','Longitudinal','TY_Longitudinal.slx'))
                string(fullfile(root,'02_Models','Lateral','TY_Lateral.slx'))
                string(fullfile(root,'02_Models','Combined_Slip','TY_Combined_Slip.slx'))
            ];

            TY08_Compare_Simulink(root,p,models,out);

        catch ME

            warning('Simulink stage did not complete: %s',ME.message);
            fprintf('%s\n',getReport(ME,'extended','hyperlinks','off'));

        end

    end

    fprintf('Analysis complete: %s\n',out);

end