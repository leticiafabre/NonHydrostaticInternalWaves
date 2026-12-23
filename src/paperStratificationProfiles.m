function profiles = paperStratificationProfiles(atlasFile)
% Load the four climatological stratifications used for Figures 3–6 and A1.
%
% With no argument, read the archived profiles. Supply the original atlas
% to extract the same columns again. Neither path loads any stored modes.
%
% - Parameter atlasFile: optional path to the one-degree VerticalModeAtlas-01.nc
% - Returns profiles: site structures with depth, squared buoyancy frequency and coordinates

arguments
    atlasFile (1,1) string = ""
end

if atlasFile == ""
    repo = fileparts(fileparts(mfilename("fullpath")));
    profiles = load(fullfile(repo,"revisions","data","StratificationProfiles.mat"));
    return
end

mustBeFile(atlasFile)
atlas = VerticalModeAtlas(atlasFile);
% Use the original requested latitudes for rotation in Figures 3–5.
profiles.northeastPacific = column(atlas,50,-130);
profiles.agulhas = column(atlas,-39,10.5);
% Figure 6 uses the nearest cell to the survey for both N^2 and rotation.
[~,i] = min(abs(atlas.latitude - (33 + 10/60)));
[~,j] = min(abs(mod(atlas.longitude + (126 + 25/60) + 180,360) - 180));
profiles.survey = column(atlas,atlas.latitude(i),atlas.longitude(j));
profiles.appendix = column(atlas,34.5,-69.5);
end

function profile = column(atlas,latitude,longitude)
% Match the nearest-neighbor tie breaking in VerticalModeAtlas.N2.
profile.latitude = latitude;
profile.longitude = longitude;
profile.atlasLatitude = interp1(atlas.latitude,atlas.latitude,latitude,"nearest");
profile.atlasLongitude = interp1(atlas.longitude,atlas.longitude,longitude,"nearest");
[profile.N2,profile.z] = atlas.N2(latitude,longitude);
end
