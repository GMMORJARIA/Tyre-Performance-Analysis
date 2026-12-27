function F = magicFormula(s,B,C,D,E)
    q = B.*s;
    F = D.*sin(C.*atan(q-E.*(q-atan(q))));
end
