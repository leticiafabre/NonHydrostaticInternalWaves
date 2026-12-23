function [solver,g] = paperModeSolver(z,nModes,options)
% Use the same WKB-stretched Chebyshev solver as InternalGravityWaveSpectrum.
% The output grid spans the whole water column. Defaults describe the
% exponential example at 33 degrees north, with surface N = 3 cycles/hour.
arguments
    z (:,1) double
    nModes (1,1) double
    options.N2 function_handle = @(z) (3*2*pi/3600)^2 * exp(2*z/1300)
    options.latitude (1,1) double = 33
    options.rotationRate (1,1) double = 7.2921e-5
    options.nEVP (1,1) double = 512
end
g = 9.81; % m/s^2, as in the fixed-K solver used for Figures 3-6
solver = InternalModesWKBSpectral(N2=options.N2,zIn=z([1 end]),zOut=z,g=g, ...
    latitude=options.latitude,rotationRate=options.rotationRate,nModes=nModes,nEVP=options.nEVP);
solver.upperBoundary = UpperBoundary.rigidLid;
solver.lowerBoundary = LowerBoundary.freeSlip;
solver.normalization = Normalization.kConstant;
end
