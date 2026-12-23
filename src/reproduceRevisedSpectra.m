function reproduceRevisedSpectra(toolboxRoot, atlasFile)
%REPRODUCEREVISEDSPECTRA Reproduce the variance and spectral plots in Figs. 3–6.
% By default, use the archived stratifications. Supply atlasFile only to
% read the original profiles again with VerticalModeAtlas.
% The generated figures and reusable caches are written in toolboxRoot.
%
% - Parameter toolboxRoot: path to the InternalGravityWaveSpectrum checkout
% - Parameter atlasFile: optional path to the original VerticalModeAtlas-01.nc

arguments
    toolboxRoot (1,1) string
    atlasFile (1,1) string = ""
end

assert(isfolder(toolboxRoot), 'The toolbox root must be an existing directory.');
[~, rootInfo] = fileattrib(toolboxRoot);
toolboxRoot = string(rootInfo.Name);
profiles = paperStratificationProfiles(atlasFile);

originalFolder = pwd;
restoreFolder = onCleanup(@() cd(originalFolder));
addpath(fileparts(mfilename('fullpath')))
cd(toolboxRoot)
addpath(fullfile(toolboxRoot, 'src'), fullfile(toolboxRoot, 'src', 'Example'))

% Use the same assigned modes for the variance profiles and spectra (Figs. 3–5).
models = paperFigureModels(profiles=[profiles.northeastPacific,profiles.agulhas]);
paperFigure3(models,fullfile('data','WKB','paperFigures45_K2000km_100m_nK256_nJ128','modeNumber'));
paperFigures45(models);
clear models

% Towed slope and strain comparison (Fig. 6).
if ~isfolder("img")
    mkdir("img")
end
restrictedRadialOptions = struct('profile',profiles.survey,'nModes', 128, 'nK', 300, ...
    'wavelengthLimits', [10, 100e3], ...
    'displayWavelengthLimits', [50, 100e3], ...
    'gmBinsPerDecade', 10);
eval(fileread(fullfile(toolboxRoot, 'src', 'Example', 'exampleRestrictedRadial.m')));

end
