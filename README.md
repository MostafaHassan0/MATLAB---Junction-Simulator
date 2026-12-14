# Junction Simulator (MATLAB)

An interactive MATLAB app for exploring semiconductor junctions and bipolar transistors. Pick two or three materials, set the doping of each layer and the bias on each junction, and the app solves Poisson's equation numerically and draws the band diagram, field, charge, carrier densities, I-V and C-V, next to the textbook depletion approximation.

Made for Concordia Univeristy course ELEC 6221.

[![Open in MATLAB Online](https://www.mathworks.com/images/responsive/global/open-in-matlab-online.svg)](https://matlab.mathworks.com/open/github/v1?repo=MostafaHassan0/MATLAB---Junction-Simulator)

## What it draws

| Plot | Shows |
| --- | --- |
| Band diagram | $E_c$, $E_v$, $E_i$ and the quasi-Fermi levels $E_{Fn}$, $E_{Fp}$ |
| Electric field | $\mathcal{E}(x)$, numerical and depletion approximation |
| Potential | $\psi(x)$ |
| Charge density | $\rho(x)/q$ |
| Carrier densities | $n(x)$, $p(x)$ on a log scale, with the doping and $n_i$ |
| Band line-up | $\chi$, $E_g$, $\Delta E_c$, $\Delta E_v$ before the layers touch |
| I-V | diode (log and linear) or transistor (Gummel plot, output curves) |
| C-V | $C_j$ and $1/C_j^2$ of each pn junction |
| Summary | $V_{bi}$, depletion widths, peak field, $C_j$, estimated breakdown voltage, current, $\beta$ |

Every plot against position is shaded the same way:

| Shading / line | Meaning |
| --- | --- |
| green | quasi-neutral region (QNR) |
| orange | space-charge region, depleted (ionised dopants) |
| purple | space charge from mobile carriers (accumulation or inversion, for example at an n-N heterojunction) |
| dashed brown lines | edges of the depletion approximation, $-x_p$ and $x_n$ |
| solid black lines | interfaces between layers |
| dotted grey lines | ends of a graded zone |

The shading comes from the numerical solution (a point is space charge when $|\rho/q|$ exceeds 10 % of the local doping); the dashed lines are the textbook depletion approximation. Comparing the two is the point of the app.

You can build: pn homo- and heterojunctions, isotype junctions (n-N, p-P), and npn / pnp BJTs and HBTs (SHBT, DHBT).

## Quick start

### MATLAB Online

Click **Open in MATLAB Online** above and sign in with your MathWorks account. Or clone it from the MATLAB Command Window (`gitclone` needs R2023b or newer) and make the new folder the current folder:

```matlab
gitclone https://github.com/MostafaHassan0/MATLAB---Junction-Simulator
```

[MATLAB Github integration Documentation](https://www.mathworks.com/help/matlab/matlab_env/open-github-repositories-in-matlab-online.html)

Then run:

```matlab
JunctionSimulatorApp
```

### Desktop MATLAB (R2020b or newer)

[![Clone this repository](https://img.shields.io/badge/Clone-this%20repository-2ea44f?style=for-the-badge&logo=github&logoColor=white)](https://github.com/MostafaHassan0/MATLAB---Junction-Simulator) [![Download ZIP](https://img.shields.io/badge/Download-ZIP-0969da?style=for-the-badge&logo=github&logoColor=white)](https://github.com/MostafaHassan0/MATLAB---Junction-Simulator/archive/refs/heads/main.zip)

**Get the project**, either way:

```bash
git clone https://github.com/MostafaHassan0/MATLAB---Junction-Simulator
```

or [download the ZIP](https://github.com/MostafaHassan0/MATLAB---Junction-Simulator/archive/refs/heads/main.zip) and unpack it. Keep the subfolders together.

**Run it:** make the project folder the current folder in MATLAB and run:

```matlab
JunctionSimulatorApp
```

Then pick a preset or set your own layers. With **Live update** on, every change re-solves in about 0.2 to 1 s.

## Using the app

| Control | What it does |
| --- | --- |
| Preset | Built-in devices plus your own saved presets (marked `*`) |
| Layer 1, 2, 3 material | Any file in `materials/`. Set layer 3 to `none` for a two-layer junction |
| Donors / Acceptors | n-type or p-type. The same type on both sides gives an isotype junction |
| N (cm^-3) | Doping, typed like `1e17` |
| W (um) | Layer width. **Automatic layer widths** picks room for the depletion regions; for a transistor the base is thin, so reverse bias on the collector visibly shrinks it (Early effect) |
| J1, J2 bias | Magnitude plus *Forward* or *Reverse*. Forward = p side positive (isotype: right layer positive). In a transistor J1 is base-emitter and J2 is base-collector, so normal operation is J1 *Forward*, J2 *Reverse* |
| Junction profile | For each junction: *Abrupt*, *Graded doping*, *Graded composition* or both, with a grading width in nm ([details](documentation/core/grading.md)) |
| **Save preset...**, **Delete preset** | Store the current setup as a file in `presets/`, or remove a saved one |
| Plot, **Open in window** | Open one plot alone in its own window. You can also right-click any plot |
| **Save PNGs...** | Three PNG files of all plots (desktop MATLAB only) |

Plot windows are snapshots: change the inputs and open the plot again to compare two cases side by side. Saved presets are plain `.json` files in `presets/`; send one to a classmate and they drop it into their own `presets/` folder.

Built-in presets: Si pn diode (equilibrium, 0.5 V forward, 5 V reverse), N-AlGaAs / p-GaAs, n-InP / n-InGaAs isotype, Si npn and pnp BJT, InP/InGaAs SHBT, InP/InGaAs/InP DHBT, GaInP/GaAs HBT, Si/SiGe/Si HBT.

## Documentation

Everything is explained in [documentation/](documentation/README.md):

| | |
| --- | --- |
| [User guide](documentation/user-guide.md) | controls, presets, plot windows, things to try, troubleshooting |
| [Architecture](documentation/architecture.md) | how the code fits together, data structures, using it from scripts |
| [Core calculations](documentation/README.md#the-calculation-core) | one page per file in `core/`: what it computes and how |
| [Plots](documentation/README.md#the-plots-plots) | how each plot is built |
| [Materials](documentation/materials.md) | the material file format, adding a material or band offset |
| [Physics and limits](documentation/physics-and-limits.md) | model summary, sign conventions, what is not modelled |
| [Tests](documentation/testing.md) | checks against textbook formulas |

## Materials

Each material is one file in `materials/` (300 K values): band gap, electron affinity, permittivity, densities of states, mobility and lifetime parameters. Included: Si, Ge, GaAs, Al0.3Ga0.7As, In0.53Ga0.47As, InP, Ga0.51In0.49P, In0.52Al0.48As and strained Si0.8Ge0.2. Band offsets follow Anderson's rule unless a measured value is listed in `materials/pairs/band_offsets.m` (InP/InGaAs, InAlAs/InGaAs, AlGaAs/GaAs). To add a material, copy `GaAs.m`, rename it, change the numbers and restart the app; see [materials.md](documentation/materials.md). Values for the ternaries are approximate, so check them against the Ioffe database before quoting results.

## Project layout

```text
JunctionSimulatorApp.m   the app (run this)
core/                    physics and numerics: device build, junction, Poisson, I-V, C-V, summary
plots/                   one drawing function per plot; each works on any axes
materials/               one .m file per material (300 K)
materials/pairs/         measured band-offset overrides
presets/                 your saved presets (.json)
tests/                   run_tests.m (checks against textbook formulas), run_examples.m (batch run, saves PNGs to figs/)
figs/                    output of run_examples.m
documentation/           explanations of the code, the plots and the physics
```

## Tests

```matlab
run('tests/run_tests.m')      % compares the solver with Muller & Kamins Ch. 4 formulas
run('tests/run_examples.m')   % simulates four devices and saves PNGs to figs/
```

For setup, branch and commit conventions, testing, documentation, version releases, and pull requests, see [CONTRIBUTING.md](CONTRIBUTING.md).

## Limits

The model is 1-D at 300 K, with uniform layers joined by abrupt or graded junctions. The quasi-Fermi levels are imposed (Shockley, low injection), not solved from the continuity equations; there is no thermionic emission over band spikes, bandgap narrowing, breakdown current, Kirk effect or series resistance. The breakdown voltage is a [doping-based estimate](documentation/core/breakdown.md) with a warning, good to tens of percent. Si uses the values of the Muller & Kamins book ($n_i = 1.45\times10^{10}$ cm^-3), see [materials.md](documentation/materials.md). Full list: [physics-and-limits.md](documentation/physics-and-limits.md).
