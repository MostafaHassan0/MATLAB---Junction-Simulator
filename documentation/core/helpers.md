# Small helper files in `core/`

These are short, but every other file depends on them.

## `jsim_simulate` - the pipeline

```matlab
R = jsim_simulate(cfg)
```

Runs the whole calculation in order:

1. `jsim_build_device(cfg, C)` returns `dev` (per-layer and per-junction numbers)
2. `jsim_solve_poisson(dev, C)` returns `R` (band diagram, field, charge, carriers, shading)
3. `jsim_iv(R.dev, C)` returns `R.iv`
4. `jsim_cv(R.dev, C)` returns `R.cv`
5. `jsim_summary(R, C)` returns `R.summary`

`R` is what the plot functions draw. See [../architecture.md](../architecture.md) for the full list of fields.

## `jsim_const` - constants

Returns a struct `C` used everywhere:

| Field | Value |
| --- | --- |
| `T` | 300 K (all material files are at 300 K) |
| `kT` | $8.617333262\times10^{-5}\cdot T$ = 0.025852 eV |
| `q` | $1.602176634\times10^{-19}$ C |
| `eps0` | $8.8541878128\times10^{-14}$ F/cm |

Units used in the whole code base: energies in eV, lengths in cm (micrometres only in the final result `R` and in the GUI), densities in cm^-3, permittivity in F/cm, field in V/cm. Because energies are in eV, a potential in volts and an energy in eV are the same number.

## `jsim_fd12` and `jsim_dfd12` - Fermi-Dirac integral

`jsim_fd12(e)` is the normalised Fermi-Dirac integral of order 1/2, $F_{1/2}(\eta)$, with the Aymerich-Humet analytic approximation (error below 1 %):

$$F_{1/2}(\eta) \approx \left[e^{-\eta} + \frac{3\sqrt{\pi/2}}{\left(\eta + 2.13 + \left(|\eta - 2.13|^{2.4} + 9.6\right)^{5/12}\right)^{3/2}}\right]^{-1}$$

It tends to $e^{\eta}$ for $\eta \ll 0$ (Boltzmann statistics, the textbook limit) and to $\tfrac{4}{3\sqrt\pi}\eta^{3/2}$ when $\eta \gg 0$ (degenerate material). It is used as

$$n = N_c\,F_{1/2}\!\left(\frac{E_F - E_c}{kT}\right), \qquad p = N_v\,F_{1/2}\!\left(\frac{E_v - E_F}{kT}\right)$$

`jsim_dfd12` is its derivative by central difference ($h = 10^{-4}$), needed for the Newton Jacobian in `jsim_solve_poisson`.

## `jsim_eta_neutral` - Fermi level in a neutral layer

```matlab
eta = jsim_eta_neutral(L, kT)    % (E_F - E_c)/kT
```

Finds the Fermi level of a uniformly doped, charge-neutral, fully ionised layer by solving $n - p = N_d - N_a$ with bisection (200 steps, search interval $\eta \in [-E_g/kT - 80,\ 80]$). Gives the equilibrium $E_F$ with full Fermi-Dirac statistics, so heavy doping (for example an HBT base at $10^{19}$ cm^-3) is handled correctly. $E_F$ is returned relative to $E_c$ and later becomes the work function $W = \chi - \eta kT$.

## `jsim_mobility` - Caughey-Thomas mobility

$$\mu(N) = \mu_{min} + \frac{\mu_{max} - \mu_{min}}{1 + (N/N_{ref})^{\alpha}} \quad (\text{cm}^2/\text{V s})$$

The parameters are fields of `mu_n` and `mu_p` in each material file. The mobility sets the diffusivity $D = \mu kT/q$, the diffusion length, and therefore the current.

## `jsim_load_materials` - the material list

```matlab
M = jsim_load_materials(root)
```

Looks in `<root>/materials` for every `*.m` file, calls each as a function, stores its file name in `m.file`, and sorts the result alphabetically by `name`. Adds `materials/` and `materials/pairs/` to the path. If a material sets `ni_override`, the effective densities are rescaled by $s = n_{i,override}/n_i$ (both $N_c$ and $N_v$), so the intrinsic Fermi level stays where it was. The app's drop-downs are built from this list, so a new material file appears after restarting the app.

## `jsim_config` - scripting helper

```matlab
cfg = jsim_config(M, {'Si','Si'}, 'pn', [1e17 1e16], 0.5)
```

Builds the `cfg` struct without the GUI (used by the tests and by `run_examples`): look up materials by name, one type letter per layer, doping vector, bias vector (padded with zeros) and optionally widths (default automatic). It raises `jsim:material` if a name is not found.
