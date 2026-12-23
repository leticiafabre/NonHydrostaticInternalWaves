# Non-Hydrostatic Internal Wave Spectrum

This repository contains MATLAB plotting workflows and final figures for **A Generalized Nonhydrostatic Framework for the Oceanic Internal Gravity Wave Spectrum** by Leticia Fabre-Lima, Jeffrey Early, and Miles Sundermeyer.

## Requirements

- MATLAB R2024b or a compatible release.
- [InternalGravityWaveSpectrum](https://github.com/Energy-Pathways-Group/InternalGravityWaveSpectrum/tree/08c900a5c8909cef12c5811fa33abed1aa843b16) with `modeNumberSpectrumBins`. The link points to the revision used for Figures 3–6.
- [GLOceanKit](https://github.com/Energy-Pathways-Group/GLOceanKit) with its named-argument internal-mode solver interface, GLNumericalModelingKit, and Chebfun.
- [VerticalModeAtlas](https://github.com/JeffreyEarly/vertical-mode-atlas) and its `VerticalModeAtlas-01.nc` data file.

Add the dependencies to the MATLAB path before running the scripts. The [appendix figure](#reproduce-the-appendix-figure) can be plotted with MATLAB alone.

## Reproduce the revised figures

Open `src/Paper_figures_revised.mlx` for the updated live-script workflow for the exponential, Northeast Pacific, and Agulhas profiles and the non-hydrostatic regime map. This is a copy of the live script used in the toolbox. Run the live script from the toolbox working directory and set its atlas and working-directory paths for your installation. The regime-map workflow includes manual placement of contour labels.

For the variance profiles, frequency spectra, radial horizontal-wavenumber spectra, and towed slope and strain comparison (Figs. 3–6), use the launcher below. The revised spectrum uses mode number and the non-hydrostatic Jacobian with the original hydrostatic GM reference.

```matlab
addpath('src')
reproduceRevisedSpectra("path/to/InternalGravityWaveSpectrum", ...
    "path/to/VerticalModeAtlas-01.nc")
```

The variance profiles and frequency and radial spectra use 128 vertical modes and 256 radial wavenumbers (2000 km to 100 m) for the three stratification profiles. The towed slope and strain comparison uses 128 vertical modes and 300 radial wavenumbers (100 km to 10 m), a physical depth window of 69–117 m, and ten horizontal bins per decade for GM. The plotted wavelengths span 100 km to 50 m. Generated spectral data and Figures 3–5 are stored in `modeNumber/` subdirectories under the toolbox's `data/WKB/` directory. Figure 6 is exported to its `img/` directory.

`src/QuadraturePoints.mlx`, `src/quadraturePoints.m` and `src/quadraturePointsUp.m` provide the mode-structure and quadrature-point diagnostics for Fig. 1. The earlier live-script versions `src/Paper_figures.mlx` and `src/Paper_figures_fixed.mlx` record earlier plotting work.

## Reproduce the appendix figure

From the repository root, run the following to plot the [archived profiles](revisions/data/FigureA1-StructureFunctions.csv) with MATLAB alone. This writes `FigureA1-StructureFunctionApproximations` as a vector PDF and a 600 dpi PNG in `output/`.

```matlab
addpath('src')
paperFigureA1("output")
```

To regenerate the CSV and both figures, use the one-degree [Vertical Mode Atlas](https://github.com/JeffreyEarly/vertical-mode-atlas/tree/b6e1d1f39daf9433271249e1921c35fd2a1bd033) version 1 NetCDF file, [InternalModes](https://github.com/JeffreyEarly/internal-modes/tree/7b3b73f3d1a6da23831ce14a6cae84bd2c129b7c) and [Chebfun](https://github.com/JeffreyEarly/chebfun/tree/1fe01297a74d9ee765a466c3068b7fb474bee053). The links pin the revisions used here.

```matlab
addpath('src', 'path/to/vertical-mode-atlas', 'path/to/internal-modes', 'path/to/chebfun')
paperFigureA1("output", atlasFile="path/to/VerticalModeAtlas-01.nc")
```

The [original plotting script](https://github.com/JeffreyEarly/vertical-mode-atlas/blob/b6e1d1f39daf9433271249e1921c35fd2a1bd033/examples/ShowWKBModes.m) used the atlas's free-surface modes. The revised calculation takes only the stratification at 34.5°N, 69.5°W from the atlas. It interpolates $N^2$ linearly in depth and solves the hydrostatic eigenproblem with $G=0$ at both boundaries using `InternalModesSpectral` with 1024 collocation points. Setting the frequency and rotation rate to zero gives the hydrostatic equation and the $N^2/g$ normalization. The exact and WKBJ sums use the same weights $H(j) \propto (j + 3)^{-5/2}$ normalized over modes 1–128.

The CSV records $z$ in meters, $N$ in radians per second, and the eight dimensionless structure functions before division by the hydrostatic reference. The displacement ratios exclude the boundaries where $\Gamma=0$. With $N_0=5.2\times10^{-3}$ rad/s and $b=1300$ m, the GM-to-IGM ratio is $L_\xi/(N_0 b)\approx1.3638$ at every depth in both panels.

## Final manuscript figures

The directory `revisions/img/` contains the figures used in the revised manuscript.

| Figure | File |
| --- | --- |
| 1 | `Figure1-quadPoints+Lrmode12+freq_edited.png` |
| 2 | `Figure2-nonHydroContours_pcolor.png` |
| 3 | `Figure3-VerticalVariance.png` |
| 4 | `FrequencySpectrum_allStations_NE_Pacific.pdf` |
| 5 | `Figure4-HorizontalSpec_NE_Pacific.pdf` |
| 6 | `slopeStrainHorizontalComparisonAtlasTwoBands_K100km_10m_nK300_nJ128_GMBinned10perDecade.png` |
| [Appendix](#reproduce-the-appendix-figure) | `FigureA1-StructureFunctionApproximations.pdf` and `.png` |
