function startup_project()
%STARTUP_PROJECT Initialize paths and the Simulink cache for this repository.

root = fileparts(fileparts(mfilename("fullpath")));   % config/ is one level below root

addpath(fullfile(root, "config"), ...
        fullfile(root, "01_system_model"), ...
        genpath(fullfile(root, "02_controllers")), ...
        fullfile(root, "03_testbench"));

% Keep generated Simulink cache files out of the repository tree
cache = fullfile(root, "04_results", "_cache");
Simulink.fileGenControl('set', 'CacheFolder', cache, ...
    'CodeGenFolder', cache, 'createDir', true);

v = ver("matlab");
fprintf("VDX project ready. MATLAB %s (%s)\n", v.Version, v.Release);
end
