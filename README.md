# Non-Hydrostatic Internal Wave Spectrum

This repository contains MATLAB plotting workflows and final figures for **A Generalized Nonhydrostatic Framework for the Oceanic Internal Gravity Wave Spectrum** by Leticia Fabre-Lima, Jeffrey Early, and Miles Sundermeyer.

## Requirements

- MATLAB R2024b or a compatible release.
- [InternalGravityWaveSpectrum](https://github.com/Energy-Pathways-Group/InternalGravityWaveSpectrum), including the `paper-revision-spectra` branch while its changes are under review.
- [GLOceanKit](https://github.com/Energy-Pathways-Group/GLOceanKit) with its named-argument internal-mode solver interface, GLNumericalModelingKit, and Chebfun.
- [VerticalModeAtlas](https://github.com/JeffreyEarly/vertical-mode-atlas) and its `VerticalModeAtlas-01.nc` data file.

Add the dependencies to the MATLAB path before running the scripts.

## Reproduce the revised figures

Open `src/Paper_figures_revised.mlx` for the updated live-script workflow for the exponential, Northeast Pacific, and Agulhas profiles and the non-hydrostatic regime map. This is a copy of the live script used in the toolbox. Run the live script from the toolbox working directory and set its atlas and working-directory paths for your installation. The regime-map workflow includes manual placement of contour labels.

For the frequency spectra, radial horizontal-wavenumber spectra, and the new towed slope and strain comparison, use the companion's launcher, which calls the current plotting functions in the toolbox.

```matlab
addpath('src')
reproduceRevisedSpectra("path/to/InternalGravityWaveSpectrum", ...
    "path/to/VerticalModeAtlas-01.nc")
```

The frequency and radial spectra use 128 vertical modes and 256 radial wavenumbers (2000 km to 100 m), for the three stratification profiles. The towed slope and strain comparison uses 128 vertical modes and 300 radial wavenumbers (100 km to 10 m), a physical depth window of 69–117 m, and ten horizontal bins per decade for GM. The plotted wavelengths span 100 km to 50 m. Generated spectral data and the frequency/radial plots are stored under the toolbox's `data/` directory, and the two-band comparison is exported to its `img/` directory.

`src/QuadraturePoints.mlx`, `src/quadraturePoints.m` and `src/quadraturePointsUp.m` provide the mode-structure and quadrature-point diagnostics for Fig. 1. The earlier live-script versions `src/Paper_figures.mlx` and `src/Paper_figures_fixed.mlx` record earlier plotting work.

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
| Appendix | `FigureA1-StructureFunctionApproximations.png` |

The Appendix structure-function comparison is provided as the final figure asset. The original plotting script for that figure is not included in the available source notebooks.
