function reproduceAllFigures()
% Recompute the seven manuscript figures and collect them in output/.
%
% Run from the repository root. The first run downloads three pinned
% GitHub source archives into .figure-cache/. Later runs can work offline
% and reuse the expensive mode solutions and survey spectra.

repo = fileparts(mfilename("fullpath"));
modesRevision = "7b3b73f3d1a6da23831ce14a6cae84bd2c129b7c";
chebfunRevision = "1fe01297a74d9ee765a466c3068b7fb474bee053";
spectrumRevision = "c6a3394860cad646ade664b6687a4aff2ce1f12b";

% A change to any solver must also invalidate the spectrum toolbox's caches.
key = join(extractBefore([modesRevision chebfunRevision spectrumRevision],13),"-");
cache = fullfile(repo,".figure-cache",key);
if ~isfolder(cache)
    mkdir(cache)
end
modes = dependency(cache,"JeffreyEarly/internal-modes",modesRevision,"InternalModesWKBSpectral.m");
cheb = dependency(cache,"JeffreyEarly/chebfun",chebfunRevision,"@chebfun/chebfun.m");
toolbox = dependency(cache,"Energy-Pathways-Group/InternalGravityWaveSpectrum",spectrumRevision, ...
    "src/InternalGravityWaveSpectrum.m");

originalPath = path;
originalFolder = pwd;
visibility = get(groot,"DefaultFigureVisible");
oldFigures = findall(groot,"Type","figure");
cleanup = onCleanup(@() restoreSession(originalPath,originalFolder,visibility,oldFigures));
set(groot,DefaultFigureVisible="off")
% Load the pinned source directly without installing packages into MATLAB.
previousWarning = warning("off","MATLAB:mpath:uninstalledPackagesOnPath");
restoreWarning = onCleanup(@() warning(previousWarning));
addpath(fullfile(repo,"src"),modes,cheb,fullfile(toolbox,"src"),fullfile(toolbox,"src","Example"))
clear restoreWarning
for name = ["InternalModesWKBSpectral","chebfun","InternalGravityWaveSpectrum","paperFigureModels"]
    if ~startsWith(which(name),cache + filesep)
        error("ReproduceAllFigures:PathConflict", ...
            "MATLAB resolved %s outside the pinned sources. Restart MATLAB and run from the figure repository.",name)
    end
end

fprintf("Recomputing Figure 1 (mode 12).\n")
close(paperFigure1(cache,recompute=true))
fprintf("Recomputing Figure 2 (dispersion).\n")
close(paperFigure2(cache,recompute=true))
fprintf("Recomputing Figure A1 (hydrostatic structure functions).\n")
close(paperFigureA1(cache,recompute=true))
fprintf("Generating Figures 3–6. The first run solves four spectral models.\n")
reproduceRevisedSpectra(toolbox)

% Select only the seven files included by paper.tex. The toolbox also
% contains historical plots, MATLAB figures and alternative export formats.
spectra = fullfile(toolbox,"data","WKB","paperFigures45_K2000km_100m_nK256_nJ128","modeNumber");
files = [
    fullfile(cache,"Figure1-quadPoints+Lrmode12+freq_edited.png")
    fullfile(cache,"Figure2-nonHydroContours_pcolor.png")
    fullfile(spectra,"Figure3-VerticalVariance.png")
    fullfile(spectra,"FrequencySpectrum_allStations_NE_Pacific.pdf")
    fullfile(spectra,"Figure4-HorizontalSpec_NE_Pacific.pdf")
    fullfile(toolbox,"img","slopeStrainHorizontalComparisonAtlasTwoBands_K100km_10m_nK300_nJ128_GMBinned10perDecade.png")
    fullfile(cache,"FigureA1-StructureFunctionApproximations.pdf")
];
mustBeFile(files)
output = fullfile(repo,"output");
if ~isfolder(output)
    mkdir(output)
end
for i = 1:numel(files)
    copyfile(files(i),output)
end
fprintf("Wrote all seven manuscript figures to %s\n",output)
end

function folder = dependency(cache,repository,revision,entryPoint)
% Install only complete archives. An interrupted download can be retried.
name = extractAfter(repository,"/");
folder = fullfile(cache,name);
if isfile(fullfile(folder,entryPoint))
    return
end
if isfolder(folder)
    error("ReproduceAllFigures:IncompleteSource","Move the incomplete folder %s aside and retry.",folder)
end
fprintf("Downloading %s at %s from GitHub.\n",repository,extractBefore(revision,13))
staging = string(tempname(cache));
mkdir(staging)
cleanup = onCleanup(@() rmdir(staging,"s"));
url = "https://codeload.github.com/" + repository + "/zip/" + revision;
archive = websave(fullfile(staging,"source.zip"),url,weboptions(Timeout=120));
unzip(archive,staging)
source = fullfile(staging,name + "-" + revision);
mustBeFile(fullfile(source,entryPoint))
movefile(source,folder)
end

function restoreSession(originalPath,originalFolder,visibility,oldFigures)
cd(originalFolder)
path(originalPath)
set(groot,DefaultFigureVisible=visibility)
created = findall(groot,"Type","figure","Visible","off");
delete(created(~ismember(created,oldFigures)))
end
