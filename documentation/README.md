# Documentation

This folder explains how the Junction Simulator works: what each calculation does, how each plot is built, and how to use and extend the app. The [project README](../README.md) has the quick start.

## Start here

| If you want to... | Read |
| --- | --- |
| use the app (controls, presets, plot windows, MATLAB Online notes) | [user-guide.md](user-guide.md) |
| understand how the pieces fit together | [architecture.md](architecture.md) |
| see the physics, sign conventions and limits | [physics-and-limits.md](physics-and-limits.md) |
| add a material or a measured band offset | [materials.md](materials.md) |
| know how the GUI code is organised | [app-gui.md](app-gui.md) |
| check the numbers against the textbook | [testing.md](testing.md) |

## The calculation (`core/`)

Each file in the project's `core/` folder has a page here. They are listed in the order the simulation runs.

| Page | File | Computes |
| --- | --- | --- |
| [core/helpers.md](core/helpers.md) | `jsim_simulate`, `jsim_const`, `jsim_fd12`, `jsim_dfd12`, `jsim_eta_neutral`, `jsim_mobility`, `jsim_load_materials`, `jsim_config` | the pipeline, constants, Fermi-Dirac integral, neutral Fermi level, mobility, material loading |
| [core/build_device.md](core/build_device.md) | `jsim_build_device` | per-layer constants, band offsets, bias as Fermi levels, automatic widths, device type |
| [core/junction.md](core/junction.md) | `jsim_junction` | $V_{bi}$, depletion widths, peak field, $C_j$ of one junction |
| [core/grading.md](core/grading.md) | `jsim_grading`, `jsim_ramp` | abrupt and graded (doping, composition) junction profiles |
| [core/breakdown.md](core/breakdown.md) | `jsim_breakdown` | doping-based breakdown voltage estimate and warning |
| [core/solve_poisson.md](core/solve_poisson.md) | `jsim_solve_poisson` | quasi-Fermi levels, Newton solution of Poisson's equation, bands, field, charge, carriers, region classification |
| [core/iv.md](core/iv.md) | `jsim_iv` | diode and transistor currents |
| [core/cv.md](core/cv.md) | `jsim_cv` | depletion capacitance versus voltage |
| [core/summary.md](core/summary.md) | `jsim_summary` | the text of the Summary tab |

## The plots (`plots/`)

| Page | Plot |
| --- | --- |
| [plots/shared-machinery.md](plots/shared-machinery.md) | the shaded canvas, colours, limits and helper functions used by all plots |
| [plots/bands.md](plots/bands.md) | band diagram ($E_c$, $E_v$, $E_i$, $E_{Fn}$, $E_{Fp}$) |
| [plots/field-potential-charge.md](plots/field-potential-charge.md) | electric field, potential, charge density |
| [plots/carriers.md](plots/carriers.md) | carrier densities (log scale) |
| [plots/alignment.md](plots/alignment.md) | band line-up before contact |
| [plots/iv-cv.md](plots/iv-cv.md) | I-V (diode, Gummel, output curves) and C-V |

## Symbols and units

| Symbol | Meaning | Unit used in the code |
| --- | --- | --- |
| $q$ | elementary charge | C |
| $kT$ | thermal energy at 300 K = 0.025852 eV | eV |
| $\chi$ | electron affinity | eV |
| $E_g$ | band gap | eV |
| $E_c$, $E_v$, $E_i$ | conduction, valence, intrinsic level | eV (vacuum level = $-q\psi$) |
| $E_F$, $E_{Fn}$, $E_{Fp}$ | Fermi level, electron and hole quasi-Fermi levels | eV |
| $\psi$ | electrostatic potential | V |
| $\mathcal{E}$ | electric field | V/cm (kV/cm in plots) |
| $N_d$, $N_a$, $N$ | donor, acceptor, doping | cm^-3 |
| $n$, $p$, $n_i$ | electron, hole, intrinsic density | cm^-3 |
| $\varepsilon$ | permittivity | F/cm |
| $D$, $L$, $\tau$ | diffusivity, diffusion length, lifetime | cm^2/s, cm, s |
| $x$ | position | cm inside `core/`, um in the result `R` and the plots |
| $J$ | current density | A/cm^2 |
| $C_j$ | depletion capacitance per area | F/cm^2 (nF/cm^2 in plots) |
