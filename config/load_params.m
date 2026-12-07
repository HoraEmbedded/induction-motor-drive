function [plantParams, ctrlParams, T] = load_params(csvName)
%LOAD_PARAMS Build plantParams and ctrlParams from the parameter sheet.

arguments
    csvName (1,1) string = "parameters_P0.csv"
end

here = fileparts(mfilename("fullpath"));
T = readtable(fullfile(here, csvName), "TextType", "string");

assert(all(isfinite(T.value)), "load_params:nonFinite", ...
    "Non finite value found in %s", csvName);
assert(numel(unique(T.symbol)) == height(T), "load_params:duplicate", ...
    "Duplicate symbol found in %s", csvName);

plantParams = struct();
ctrlParams  = struct();
for k = 1:height(T)
    switch T.group(k)
        case "plant"
            plantParams.(T.symbol(k)) = T.value(k);
        case "ctrl"
            ctrlParams.(T.symbol(k)) = T.value(k);
        otherwise
            error("load_params:group", "Unknown group '%s' for %s", ...
                T.group(k), T.symbol(k));
    end
end

known = ["Rs" "Rr0" "Lls" "Llr" "Lm" "p" "J0" "B"];
for n = known
    ctrlParams.(n) = plantParams.(n);
end
end
