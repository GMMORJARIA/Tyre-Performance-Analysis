function p = TY01_Reference_Tyre(root)
    if nargin == 0
        root = fileparts(fileparts(mfilename('fullpath')));
    end

    T = readtable(fullfile(root,'01_Inputs','Reference','Tyre_Parameters.csv'), ...
        'TextType','string');
    keys = ["Fz0","Bx","Cx","mux0","Ex","nx","By","Cy","muy0","Ey","ny", ...
            "Kgamma","Cgamma","trail0","trailDecay","nt"];
    [found,idx] = ismember(keys,T.Parameter);
    assert(all(found),'Missing tyre parameters.');
    assert(numel(unique(T.Parameter))==height(T),'Duplicate tyre parameter.');
    p = reshape(T.Value(idx),1,[]);
    assert(all(isfinite(p)) && all(p([1 2 3 4 7 8 9 14 15])>0), ...
        'Invalid tyre parameters.');
    disp(T(:,["Parameter","Value","Unit"]));
end
