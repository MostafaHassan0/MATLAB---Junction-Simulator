# Architecture

## The big picture

```
 GUI (JunctionSimulatorApp.m)                 scripts (tests/run_examples.m ...)
        |  readUI()                                   |  jsim_config(...)
        v                                             v
                     cfg  (layers, doping, widths, biases)
                                  |
                          jsim_simulate(cfg)
                                  |
   jsim_build_device -> dev ----->| per-layer and per-junction numbers
                                  |
   jsim_solve_poisson -> R -------| bands, field, charge, carriers, shading
                                  |
   jsim_iv -> R.iv   jsim_cv -> R.cv   jsim_summary -> R.summary
                                  |
                                  v
        plots/jsim_plot_*(ax, R)  draw into any axes
```

The folder split mirrors this:

| Folder | Role | Depends on |
| --- | --- | --- |
| `materials/` | data only: one function per material, plus measured band offsets in `pairs/` | nothing |
| `core/` | physics and numerics; no graphics at all | `materials/` |
| `plots/` | drawing; each function takes `(axes, R)` | the result struct `R` only |
| `JunctionSimulatorApp.m` | the GUI: controls, tabs, preset files, plot windows | `core/`, `plots/` |
| `tests/` | scripts that run the core without the GUI | `core/`, `plots/` |
| `presets/` | your saved presets, one `.json` file each | the GUI |

Because `core/` has no graphics, the same simulation can run from a script, a test, or the app. Because the plot functions take only `(ax, R)`, the same plot can be drawn in the app, in a separate window, or in a PNG.

## Data structures

### `cfg` - the question

```matlab
cfg.layers(k).mat    % material struct
cfg.layers(k).type   % 'n' or 'p'
cfg.layers(k).N      % cm^-3
cfg.layers(k).W      % um, NaN = automatic
cfg.V                % [V1 V2], forward positive
cfg.grade(j).kind    % optional: 'abrupt', 'doping', 'composition', 'both'
cfg.grade(j).w       % grading width, nm
```

### `dev` - the device (from `jsim_build_device`)

`dev.nL`, `dev.L(k)` (material constants and derived per-layer values), `dev.J(j)` (junction at the applied bias), `dev.J0(j)` (at equilibrium), `dev.G(j)` (junction profile, see [core/grading.md](core/grading.md)), `dev.BD(j)` (breakdown estimate, see [core/breakdown.md](core/breakdown.md)), `dev.V`, `dev.xi` (interfaces), `dev.Ltot`, `dev.kind`, `dev.isBJT`, `dev.warn`, and later `dev.punch`. Field-by-field description: [core/build_device.md](core/build_device.md) and [core/junction.md](core/junction.md).

### `R` - the answer (from `jsim_simulate`)

| Field | Content | Unit |
| --- | --- | --- |
| `R.dev` | the device (with `punch` added) | |
| `R.x`, `R.xm`, `R.xi` | nodes, cell midpoints, interfaces | um |
| `R.lay` | layer index of each node | |
| `R.psi` | potential relative to the left contact | V |
| `R.Ec`, `R.Ev`, `R.Ei` | band edges and intrinsic level | eV |
| `R.EFn`, `R.EFp` | quasi-Fermi levels | eV |
| `R.E` | field at `R.xm` | V/cm |
| `R.rho` | $\rho/q$ | cm^-3 |
| `R.n`, `R.p`, `R.Nnet`, `R.ni` | carrier densities, net doping, intrinsic density | cm^-3 |
| `R.Edep`, `R.rhodep`, `R.psidep` | depletion-approximation overlays | V/cm, cm^-3, V |
| `R.chi` | electron affinity at each node | eV |
| `R.gradeEdges` | ends of the graded zones | um |
| `R.depEdges` | edges of the depletion approximation | um |
| `R.cls`, `R.seg` | region class per node; `[x0 x1 class]` shading segments | |
| `R.iv` | current-voltage results | A/cm^2 |
| `R.cv` | capacitance-voltage results | F/cm^2 |
| `R.summary` | cell array of text lines | |
| `R.iter` | Newton iterations used | |
| `R.C` | constants struct | |

## Using the simulator from a script

```matlab
addpath core plots
M   = jsim_load_materials(pwd);                       % run from the project folder
cfg = jsim_config(M, {'Si','Si'}, 'pn', [1e17 1e16], 0.5);
R   = jsim_simulate(cfg);
fprintf('%s\n', R.summary{:});                        % text results
figure; jsim_plot_bands(gca, R);                      % any plot in any axes
```

`tests/run_examples.m` is a longer example.

## Adding things

| To add... | Do this |
| --- | --- |
| a material | copy a file in `materials/`, change the numbers and the function name, restart the app ([materials.md](materials.md)) |
| a measured band offset | add a row to `materials/pairs/band_offsets.m` |
| a built-in preset | add a row to the table in `presets()` at the bottom of `JunctionSimulatorApp.m` |
| a new plot | write `jsim_plot_xxx(ax, R)` in `plots/` (start with `jsim_prep_axes`), add one line to `drawAll`, one name to `plotNames` and one entry to the `fcn` list in `openPlot` |
| a new calculated quantity | compute it in `core/`, store it in `R`, read it in the plot |

## Conventions that matter

- **Forward bias** means the p side is positive. For an isotype junction it means the right-hand layer is positive. In a transistor J1 is base-emitter and J2 is base-collector, so normal operation is J1 forward and J2 reverse for both npn and pnp.
- **Vacuum level** is $-q\psi$, so $E_c = -\psi - \chi$ and a higher potential means *lower* bands.
- **Layer 1** sets the Fermi-level zero; every other layer is referenced to it through the biases.
- **Uniform layers**, joined by abrupt or graded junctions (set per junction; abrupt is the default). Everything is at 300 K.
