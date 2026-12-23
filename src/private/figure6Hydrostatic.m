function gm = figure6Hydrostatic(nh,z,N)
% Continuous Munk (1981) spectrum for the two Figure 6 bands in Appendix A4.
% All wavenumbers here are angular. Normalize A over the positive half-line
% before imposing the vertical cutoff, and B over |f| < omega <= Nmax.
b = 1300;
N0 = 3*2*pi/3600;
jStar = 3;
mStar = jStar*pi*N/(b*N0);
mCut = 2*pi*0.1;
f = nh.f;
frequencyRange = sqrt(nh.Nmax^2-f^2);
B0 = 1/acos(f/nh.Nmax);
k = nh.k;
raw.k = k;
raw.labels = {'\lambda_z > 48 m','10 < \lambda_z < 48 m'};
raw.slope = zeros(2,numel(k));
raw.strain = zeros(2,numel(k));

% Gauss-Legendre nodes and weights on [0,1] for the integral over m = k_z.
j = 1:159;
offDiagonal = j./sqrt(4*j.^2-1);
[vectors,nodes] = eig(diag(offDiagonal,1)+diag(offDiagonal,-1),'vector');
v = (nodes+1)/2;
w = vectors(1,:).'.^2;
taper = sin(pi*(1:numel(z)).'/(numel(z)+1));
taper = taper/sqrt(mean(taper.^2));
for i = 1:numel(k)
    % At fixed k, K >= k and omega <= Nmax require m >= mMin.
    % The quadratic substitution resolves the square root at mMin.
    mMin = k(i)*N/frequencyRange;
    if mMin >= mCut, continue; end
    m = mMin + (mCut-mMin)*v.^2;
    dm = 2*(mCut-mMin)*v.*w;
    mass = (2/pi)*mStar./(mStar^2+m.^2).*dm;

    % Analytic one-sided transect integral (A19) of the GM displacement
    % spectrum (A23). Set K = k cosh(t), with u = tanh(t) at Kmax.
    a = f*m/N;
    r = hypot(k(i),a);
    u = sqrt(max(0,1-(mMin./m).^2));
    factor = 1-(f/nh.Nmax)^2;
    projection = B0/pi*(factor*a.*u./r.^2 + k(i)^2./r.^3.*asinh(sqrt(factor)*a.*u/k(i)));
    displacement = nh.E0/(b*N0*N)*(mass.*projection);

    % Averaging the local sine wave over phase gives the sum of the
    % cosine and sine powers. Its derivative has the same weights times m^2.
    phase = z*m.';
    weights = bandPower(cos(phase),taper) + bandPower(sin(phase),taper);
    raw.slope(:,i) = k(i)^2*(weights*displacement);
    raw.strain(:,i) = weights*(m.^2.*displacement);
end

nBins = ceil(10*log10(k(end)/k(1)));
edges = logspace(log10(k(1)),log10(k(end)),nBins+1);
edges([1 end]) = k([1 end]);
gm = binHorizontalSpectrum(raw,edges);
gm.N = N;
gm.b = b;
gm.N0 = N0;
gm.jStar = jStar;
gm.mCut = mCut;
end

function power = bandPower(profile,taper)
% Equation (A20) on the same 48 one-meter cells as the numerical modes.
depthMean = mean(profile,1);
amplitude = fft((profile-depthMean).*taper,[],1)/numel(taper);
power = [depthMean.^2; 2*sum(abs(amplitude(2:5,:)).^2,1)];
end
