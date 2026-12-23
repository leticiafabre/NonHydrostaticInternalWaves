function reproduceRevisedSpectra(toolboxRoot, atlasFile)
%REPRODUCEREVISEDSPECTRA Reproduce the variance and spectral plots in Figs. 3–6.
% Requires the toolbox with the mode-number spectrum, its internal mode
% solver and dependencies, and VerticalModeAtlas on the path.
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
addpath(fileparts(mfilename('fullpath')))
cd(toolboxRoot)
addpath(fullfile(toolboxRoot, 'src'), fullfile(toolboxRoot, 'src', 'Example'))

% Use the same assigned modes for the variance profiles and spectra (Figs. 3–5).
models = paperFigureModels(atlasFile=atlasFile);
paperFigure3(models,fullfile('data','WKB','paperFigures45_K2000km_100m_nK256_nJ128','modeNumber'));
paperFigures45(models);
clear models

% Towed slope and strain comparison (Fig. 6).
restrictedRadialOptions = struct('nModes', 128, 'nK', 300, ...
    'wavelengthLimits', [10, 100e3], ...
    'displayWavelengthLimits', [50, 100e3], ...
    'gmBinsPerDecade', 10);
eval(fileread(fullfile(toolboxRoot, 'src', 'Example', 'exampleRestrictedRadial.m')));

end
