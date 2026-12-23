# Non-Hydrostatic Internal Wave Spectrum

This repository contains MATLAB plotting workflows and final figures for **A Generalized Nonhydrostatic Framework for the Oceanic Internal Gravity Wave Spectrum** by Leticia Fabre-Lima, Jeffrey Early, and Miles Sundermeyer.

## Reproduce all seven figures

Use MATLAB R2024b or later and a writable checkout of the revision branch. The first run needs HTTPS access to GitHub. From a terminal, clone this branch with

```sh
git clone --branch fix/figures-3-5 https://github.com/leticiafabre/NonHydrostaticInternalWaves.git
```

In MATLAB, set the current folder to the root of `NonHydrostaticInternalWaves` and run

```matlab
reproduceAllFigures
```

[reproduceAllFigures.m](reproduceAllFigures.m) downloads the three pinned MATLAB source archives below, adds them to the path for this run and writes the seven manuscript files to **`output/`** (four PNGs and three PDFs). The four stratification profiles are included. No separate toolbox installation, Vertical Mode Atlas download or manuscript checkout is needed.

Allow tens of minutes for the first run. The launcher solves the vertical modes and computes the spectra. It stores the downloaded source and reusable numerical results under `.figure-cache/` in the checkout (about 375 MB in a MATLAB R2026b run using only base MATLAB). Subsequent runs can work offline. To repeat every solve, move `.figure-cache/` aside before running the command again. Both generated directories are ignored by Git.

For a noninteractive run from the repository root, use `matlab -batch "reproduceAllFigures"`.

## Pinned dependencies

- [InternalGravityWaveSpectrum at `c6a3394`](https://github.com/Energy-Pathways-Group/InternalGravityWaveSpectrum/tree/c6a3394860cad646ade664b6687a4aff2ce1f12b) for Figures 3–6. This revision supports the archived profiles, `modeNumberSpectrumBins` and the non-hydrostatic towed spectra. The continuous GM calculation for Figure 6 is in this repository.
- [InternalModes](https://github.com/JeffreyEarly/internal-modes/tree/7b3b73f3d1a6da23831ce14a6cae84bd2c129b7c) and [Chebfun](https://github.com/JeffreyEarly/chebfun/tree/1fe01297a74d9ee765a466c3068b7fb474bee053) for the numerical mode solves.

The archived results for [Figures 1 and 2](#reproduce-figures-1-and-2), [Figure 6](#reproduce-figures-36) and the [appendix figure](#reproduce-the-appendix-figure) can also be plotted with MATLAB alone, without downloading any dependencies.

All manuscript figures use the WKB-stretched Chebyshev solver `InternalModesWKBSpectral` with a rigid lid, a free-slip bottom and fixed-wavenumber normalization. [paperModeSolver.m](src/private/paperModeSolver.m) sets these options for Figures 1, 2 and A1 and the quadrature diagnostics. Figures 3–6 use the same method through the linked spectrum toolbox. The WKBJ approximation in Figure A1 is a separate analytical comparison.

## Use existing local dependencies

If you already have the pinned dependencies, you can run the individual workflows directly. Run these commands from the figure repository root. For a fresh calculation use a spectrum toolbox checkout with an empty or absent `data/WKB/` directory. Subsequent runs can reuse the mode solutions there.

```matlab
addpath('src', 'path/to/internal-modes', 'path/to/chebfun')
paperFigure1("output", recompute=true)
paperFigure2("output", recompute=true)
reproduceRevisedSpectra("path/to/InternalGravityWaveSpectrum")
paperFigureA1("output", recompute=true)
```

Figures 1, 2 and A1 go to `output/`. The spectrum toolbox writes Figures 3–5 under `data/WKB/paperFigures45_K2000km_100m_nK256_nJ128/modeNumber/` and Figure 6 under `img/`.

## Stratification data

[StratificationProfiles.mat](revisions/data/StratificationProfiles.mat) contains four columns from Jeffrey J. Early's one-degree [Vertical Mode Atlas](https://github.com/JeffreyEarly/vertical-mode-atlas/tree/b6e1d1f39daf9433271249e1921c35fd2a1bd033) (`VerticalModeAtlas-01.nc`, version 1, created 30 March 2022). The [one-degree atlas calculation](https://github.com/JeffreyEarly/vertical-mode-atlas/blob/8d776f0527d706787caa8ed78e15674696c1886f/MakeVerticalModeAtlas.m) uses NOAA NCEI's World Ocean Atlas 2018 annual climatologies for 1955–2017, Volume 1, Temperature (Locarnini et al., 2019, NOAA Atlas NESDIS 81), and Volume 2, Salinity (Zweng et al., 2019, NOAA Atlas NESDIS 82).

| Profile | Figures | Atlas cell center | Latitude for rotation |
| --- | --- | --- | --- |
| `northeastPacific` | 3–5 | 50.5°N, 129.5°W | 50°N |
| `agulhas` | 3–5 | 38.5°S, 10.5°E | 39°S |
| `survey` | 6 | 33.5°N, 126.5°W | 33.5°N |
| `appendix` | A1 | 34.5°N, 69.5°W | Rotation set to zero |

Each profile contains the original 101 double-precision values of `z` (metres, negative below the surface) and `N2` (squared buoyancy frequency in s⁻²), ordered from bottom to surface. The calculations interpolate $N^2$ linearly in depth and solve for new rigid-lid modes. The exponential stratification in Figures 1–5 is analytical.

For Figures 3–5, `latitude` and `longitude` record the requested stations at 50°N, 130°W and 39°S, 10.5°E. The atlas selects the nearest grid cells, stored as `atlasLatitude` and `atlasLongitude`. Figure 6 uses the nearest cell to 33°10′N, 126°25′W for both stratification and rotation.

To verify the archive against the original source, optionally add VerticalModeAtlas and run the following from the figure repository root.

```matlab
addpath('src', 'path/to/vertical-mode-atlas')
source = paperStratificationProfiles("path/to/VerticalModeAtlas-01.nc");
assert(isequal(source, paperStratificationProfiles()))
```

## Reproduce Figures 1 and 2

From the repository root, run these commands to generate both manuscript PNGs in `output/` from the numerical arrays in [revisions/data](revisions/data).

```matlab
addpath('src')
paperFigure1("output")
paperFigure2("output")
```

To solve both figures from the exponential profile, add the versions of InternalModes and Chebfun linked above. These commands write fresh MAT files alongside the PNGs. They require neither the atlas nor the spectrum toolbox.

```matlab
addpath('src', 'path/to/internal-modes', 'path/to/chebfun')
paperFigure1("output", recompute=true)
paperFigure2("output", recompute=true)
```

Both figures use 512 collocation points, a 4000 m water column at 33°N, and an exponential buoyancy frequency with surface value 3 cycles per hour and scale depth 1300 m.

**Figure 1.** [paperFigure1.m](src/paperFigure1.m) combines the calculations from [QuadraturePoints.mlx](src/QuadraturePoints.mlx) and [quadraturePointsUp.m](src/quadraturePointsUp.m) with the five-panel layout. The 13 quadrature points include the boundaries and the 11 interior zeros of mode 12. Panel C uses 16 horizontal wavelengths and panel E uses 64, both from 100 km to 100 m. Both panels mark the approximate transition at 7.2 km. The deformation wavelength and frequency use the same equivalent depths and solver gravity of 9.81 m/s².

**Figure 2.** [paperFigure2.m](src/paperFigure2.m) uses the same 128 modes and 256 radial wavenumbers as the exponential model in Figures 3–5. A separate solve at $K=0$ with rotation retained gives the reference depth $h_0^j$. The color field is $100|h_0^j-h_K^j|/h_K^j$. The script places each frequency label near the upper end of its visible contour and rotates it to match the local slope on the printed axes. The original [cmocean tempo table](https://github.com/matplotlib/cmocean/blob/59c35002c3aa5296b65d9646e52604c627441eb6/cmocean/rgb/tempo-rgb.txt) by Kristen M. Thyng is bundled with its [MIT license](src/private/cmocean/LICENSE.txt).

## Reproduce Figures 3–6

For the variance profiles, frequency spectra, radial horizontal-wavenumber spectra, and towed slope and strain comparison (Figs. 3–6), use the launcher below. The hydrostatic GM reference and the non-hydrostatic model both use the Munk (1981) weighting $(j^2 + 9)^{-1}$, with $m_j = 1$ and $j_\ast = 3$. Figure 6 uses its continuous form for GM. Each model uses its own dispersion relation and Jacobian.

```matlab
addpath('src', 'path/to/internal-modes', 'path/to/chebfun')
reproduceRevisedSpectra("path/to/InternalGravityWaveSpectrum")
```

The variance profiles and frequency and radial spectra use 128 vertical modes and 256 radial wavenumbers (2000 km to 100 m) for the three stratification profiles. Generated spectral data and Figures 3–5 are stored in `modeNumber/` subdirectories under the toolbox's `data/WKB/` directory.

**Figure 6.** [paperFigure6.m](src/paperFigure6.m) uses 128 vertical modes and 300 radial wavenumbers (100 km to 10 m) for the non-hydrostatic model. The continuous hydrostatic GM reference uses $A(k_z) = (2/\pi) k_z^\ast/(k_z^2 + (k_z^\ast)^2)$ with $k_z^\ast = 3\pi N/(bN_0)$ and $N$ averaged over 69–117 m. The integral retains frequencies up to the maximum buoyancy frequency of the profile and vertical wavenumbers up to 0.1 cycles per meter. The phase-averaged GM waves and numerical modes use the same 48 m window, depth mean and first four positive Fourier bins. GM spectra are averaged in ten horizontal bins per decade. The plotted wavelengths span 100 km to 50 m.

The launcher writes the figure and regenerated data to the toolbox's `img/` directory. To plot just Figure 6 from the [archived curves](revisions/data/Figure6-SlopeStrain.mat) with MATLAB alone, run `addpath('src')` and `paperFigure6("output")` from this repository. The `gm` and `nh` structures each contain an angular wavenumber grid `k` (rad/m) and `slope` and `strain` densities per rad/m. The first row is the depth mean and the second is the 10–48 m band.

The original diagnostics and exploratory plots remain in `src/QuadraturePoints.mlx`, `src/quadraturePoints.m`, `src/quadraturePointsUp.m` and the `src/Paper_figures*.mlx` live scripts. The live scripts contain installation-specific paths and interactive plotting steps. The functions above generate the final figures without running those notebooks.

## Reproduce the appendix figure

From the repository root, run the following to plot the [archived profiles](revisions/data/FigureA1-StructureFunctions.csv) with MATLAB alone. This writes `FigureA1-StructureFunctionApproximations` as a vector PDF and a 600 dpi PNG in `output/`.

```matlab
addpath('src')
paperFigureA1("output")
```

To regenerate the CSV and both figures from the [archived stratification](#stratification-data), use InternalModes and Chebfun.

```matlab
addpath('src', 'path/to/internal-modes', 'path/to/chebfun')
paperFigureA1("output", recompute=true)
```

The [original plotting script](https://github.com/JeffreyEarly/vertical-mode-atlas/blob/b6e1d1f39daf9433271249e1921c35fd2a1bd033/examples/ShowWKBModes.m) used the atlas's free-surface modes. The revised calculation takes only the stratification at 34.5°N, 69.5°W from the atlas. It interpolates $N^2$ linearly in depth and solves the hydrostatic eigenproblem with $G=0$ at both boundaries using 1024 stretched collocation points. Setting both $K$ and $f$ to zero gives the appendix's hydrostatic equation and the $N^2/g$ normalization. The exact and WKBJ sums use the same weights $H(j) \propto (j^2 + 9)^{-1}$ normalized over modes 1–128.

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
