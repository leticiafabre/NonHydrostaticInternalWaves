function nh = figure6Nonhydrostatic(site,z,K,k,cacheDirectory)
% Retain the manuscript's 128-mode calculation and physical Fourier bins.
nModes = 128;
jStar = 3;
slopeJ = 1;
settings = struct('site',site,'K',K,'nModes',nModes,'jStar',jStar,'slopeJ',slopeJ,'z',z,'k',k);
file = fullfile(cacheDirectory,"Figure6-Nonhydrostatic.mat");
if cacheDirectory ~= "" && isfile(file)
    cached = load(file,"settings","nh");
    if isequal(cached.settings,settings)
        nh = cached.nh;
        return
    end
end

N2 = @(q) interp1(site.z,site.N2,q,'linear','extrap');
igw = InternalGravityWaveSpectrum(N2,-min(site.z),latitude=site.latitude,nModes=nModes,nK=numel(K),KRadial=K);
[~,binEnergy] = igw.generalSpectrum(j_star=jStar,slope_j=slopeJ,slope_k=1,A=1);
igw.assignEnergySpectrum(binEnergy);
assert(abs(sum(igw.TE,'all')/igw.E-1)<1e-12,'Energy normalization failed.');
spectra = nonhydrostaticSlopeStrainSpectra(igw,[-300;-2000;-100],physicalZ=z,physicalK=k);
bands = vladoiuSlopeStrainBands(spectra.physical);
% Rows 2 and 4 are the depth mean and the first four positive bins.
nh.k = bands.horizontal.k;
nh.slope = bands.horizontal.slope([2 4],:);
nh.strain = bands.horizontal.strain([2 4],:);
nh.E0 = igw.E;
nh.f = abs(igw.f0);
nh.Nmax = sqrt(igw.N2max);
if cacheDirectory ~= ""
    if ~isfolder(cacheDirectory), mkdir(cacheDirectory); end
    save(file,"settings","nh")
end
end
