# Non-Hydrostatic Internal Wave Spectrum

This repository contains MATLAB Live Scripts and figures associated with the paper **"Toward a Universal Framework for the Internal Gravity Wave Spectrum"** by Leticia Fabre-Lima, Jeffrey Early, and Miles Sundermeyer. The paper is being submitted to the *Journal of Physical Oceanography* (JPO) in 2026.

The paper develops an internal-wave spectral framework in horizontal wavenumber and vertical-mode space. Unlike the classical hydrostatic GM formulation, the model uses fixed-wavenumber non-hydrostatic vertical modes, allowing arbitrary stratification, vertical boundary effects, and multiple turning depths. The deformation radius of each mode is used as a practical indicator of the transition between hydrostatic and non-hydrostatic regimes.

## Repository contents

- `src/Paper_figures.mlx` - Main MATLAB Live Script used to initialize internal-wave spectrum models for idealized exponential stratification, Ocean Station PAPA, and the Agulhas region. It assigns a generalized energy spectrum, computes horizontal kinetic energy, vertical kinetic energy, and potential energy diagnostics, and generates comparison figures in depth, frequency, and horizontal wavenumber space.
- `src/QuadraturePoints.mlx` - Supporting Live Script for examining quadrature points, mode-dependent deformation radius, and frequency behavior, with examples focused on mode 12.
- `img/` - Exported paper figures, including non-hydrostatic regime maps, radius-of-deformation diagnostics, quadrature-point figures, and frequency/wavenumber spectra.

## Main outputs

The included figures summarize:

- Differences between hydrostatic and non-hydrostatic behavior across horizontal wavelength and vertical mode number.
- Mode-dependent radius of deformation and frequency diagnostics.
- Vertical variance profiles of HKE, VKE, and PE for different stratifications.
- Frequency spectra and horizontal wavenumber spectra for the example stations.

## Requirements

The scripts are MATLAB Live Scripts (`.mlx`). To reproduce the results, first install or add to your MATLAB path:

- [`InternalGravityWaveSpectrum`](https://github.com/Energy-Pathways-Group/InternalGravityWaveSpectrum)

That repository contains the main model code and its own dependencies. Paths in the Live Scripts may need to be updated before running them on another machine.

## Notes

This folder is intended as a compact companion repository for reproducing and documenting the paper figures, rather than a standalone MATLAB package. Start with `src/Paper_figures.mlx` to see the full figure workflow.
