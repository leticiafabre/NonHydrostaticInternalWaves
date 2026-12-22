function reproduceRevisedSpectra(toolboxRoot, atlasFile)
%REPRODUCEREVISEDSPECTRA Reproduce the revised manuscript's spectral plots.
% Requires the toolbox's paper-revision-spectra branch (or its merged
% successor), GLOceanKit, its dependencies, and VerticalModeAtlas on the path.
% The generated figures and reusable caches are written in toolboxRoot.

arguments
    toolboxRoot (1,1) string
    atlasFile (1,1) string
end

assert(isfolder(toolboxRoot), 'The toolbox root must be an existing directory.');
assert(isfile(atlasFile), 'The Vertical Mode Atlas NetCDF file was not found.');
[~, rootInfo] = fileattrib(toolboxRoot);
[~, atlasInfo] = fileattrib(atlasFile);
toolboxRoot = string(rootInfo.Name);
atlasFile = string(atlasInfo.Name);

originalFolder = pwd;
restoreFolder = onCleanup(@() cd(originalFolder));
cd(toolboxRoot)
addpath(fullfile(toolboxRoot, 'src'), fullfile(toolboxRoot, 'src', 'Example'))

% Frequency and radial horizontal-wavenumber spectra (Figs. 4 and 5).
models = paperFigureModels(atlasFile=atlasFile);
paperFigures45(models);
clear models

% Towed slope and strain comparison (Fig. 6).
restrictedRadialOptions = struct('nModes', 128, 'nK', 300, ...
    'wavelengthLimits', [10, 100e3], ...
    'displayWavelengthLimits', [50, 100e3], ...
    'gmBinsPerDecade', 10);
eval(fileread(fullfile(toolboxRoot, 'src', 'Example', 'exampleRestrictedRadial.m')));

end
