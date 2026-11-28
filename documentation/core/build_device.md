# `jsim_build_device` - from your choices to a device description

**File:** `core/jsim_build_device.m`  **Called by:** `jsim_simulate`  **Calls:** `jsim_eta_neutral`, `jsim_fd12`, `jsim_mobility`, `jsim_junction`, `band_offsets`

This is the bookkeeping step. It takes the layer list you picked in the app (material, dopant type, doping, width) and the bias of each junction, and computes everything that is *per layer* or *per junction* before any differential equation is solved. The output `dev` is used by every later step.

## Input: `cfg`

| Field | Meaning |
| --- | --- |
| `cfg.layers(k).mat` | material struct from `jsim_load_materials` |
| `cfg.layers(k).type` | `'n'` (donors) or `'p'` (acceptors) |
| `cfg.layers(k).N` | doping, cm^-3 |
| `cfg.layers(k).W` | width in um, `NaN` = choose automatically |
| `cfg.V(j)` | bias on junction `j`, volts, forward positive |

`jsim_config` builds this struct for scripts and tests (the app builds it in `readUI`).

## Step 1: per-layer quantities

For each layer `k` (stored as `dev.L(k)`):

| Quantity | How it is computed |
| --- | --- |
| `Nd`, `Na` | `N` goes to `Nd` for n-type, to `Na` for p-type |
| `eps` | $\varepsilon = \varepsilon_r\,\varepsilon_0$ in F/cm |
| `ni` | $n_i = \sqrt{N_c N_v}\,e^{-E_g/2kT}$ |
| `chi` | electron affinity, see "Band offsets" below |
| `eta` | $(E_F - E_c)/kT$ of the neutral layer, from `jsim_eta_neutral` |
| `Wf` | work function $W = \chi - \eta\,kT$ (eV) |
| `n0`, `p0` | equilibrium densities $n_0 = N_c F_{1/2}(\eta)$ and $p_0 = N_v F_{1/2}(-\eta - E_g/kT)$ |
| `mun`, `mup` | Caughey-Thomas mobility at this doping (`jsim_mobility`) |
| `taun`, `taup` | $\tau = \tau_0/(1 + N/N_{srh})$ |
| `Dn`, `Dp` | Einstein relation $D = \mu\,kT/q$ (cm^2/s) |
| `Ln`, `Lp` | diffusion lengths $L = \sqrt{D\tau}$ |
| `m0`, `Dm`, `Lm`, `taum` | the **minority-carrier** set: electrons in a p layer, holes in an n layer |
| `tau_gr` | $\sqrt{\tau_n\tau_p}$, used for space-charge recombination |

A layer is flagged *degenerate* (a warning in the Notes box) when $E_F$ lies inside the conduction band ($\eta > 0$) or below the valence band edge. The Fermi-Dirac statistics keep the numbers valid there, but the depletion approximation is less accurate.

### Band offsets

The first layer's electron affinity is taken from its material file. For every following layer there are two cases:

1. **Anderson's rule** (default): the next layer keeps the same *difference* in electron affinity as in the materials' own data, $\chi_{k} = \chi_{k-1} + (\chi^{mat}_k - \chi^{mat}_{k-1})$. So $\Delta E_c = \chi_{k-1} - \chi_k$.
2. **Measured pair** (listed in `materials/pairs/band_offsets.m`): the conduction-band offset is a fixed fraction $r$ of the gap difference, $\chi_k = \chi_{k-1} - r\,(E_{g,k} - E_{g,k-1})$. The wider-gap side gets the higher $E_c$.

The rule used is written to `L.offsetRule` and shows up in the Summary tab.

## Step 2: Fermi level of each layer (the bias)

The Fermi level of layer 1 is the energy zero (`EF = 0`). Going left to right, the Fermi level of layer `j+1` is set from layer `j` and the bias `V` of junction `j` (forward positive):

| Junction | Fermi level of layer j+1 |
| --- | --- |
| n then p | $E_{F,j+1} = E_{F,j} - V$ |
| p then n | $E_{F,j+1} = E_{F,j} + V$ |
| same type (isotype) | $E_{F,j+1} = E_{F,j} - V$ (the right side is positive for "forward") |

This is the whole meaning of "applied voltage" in the model: the difference between the Fermi levels of the two neutral layers is $qV$. A transistor with VBE = 0.7 V and VBC = -1.5 V gets $E_{F,B} = E_{F,E} - 0.7$ and $E_{F,C} = E_{F,B} + 1.5$ (npn).

## Step 3: junctions

For every junction two depletion-approximation results are stored (`jsim_junction`):

- `dev.J(j)` at the **applied bias**
- `dev.J0(j)` at **equilibrium** (both Fermi levels 0)

`J0` is needed for the built-in voltage and for choosing automatic widths.

## Step 4: automatic layer widths

If a width is `NaN` (the *Automatic layer widths* box is ticked) it is chosen so the picture has room:

- **end layers (emitter, collector, or either side of a diode):** $W = \max(0.3\ \mu m,\ 3\,(d_{left} + d_{right}))$, or twice the graded zone if that is larger, where $d$ are the depletion depths into that layer (the larger of the biased and equilibrium values).
- **middle layer of a transistor (base):** equilibrium depletion (or the graded zone, if larger) into the base from both sides, plus 100 nm. That makes the neutral base thin, so reverse-biasing the collector visibly narrows it (the Early effect).

Widths are rounded up to 0.01 um. If you untick the box, your typed widths are used as they are.

`dev.xi` holds the interface positions (cm) and `dev.Ltot` the total length.

## Step 5: device classification

`dev.kind` is a readable label used in the title area of the app:

- 2 layers: `homo`/`hetero` + `pn junction` or `isotype junction`
- 3 layers, types `npn` or `pnp`: `BJT` (all three materials the same), `single-heterojunction HBT (SHBT)` (emitter differs), `double-heterojunction HBT (DHBT)` (emitter and collector both differ from the base), or an HBT with the heterojunction only at the base-collector side
- any other 3-layer stack (for example `nnp`) is labelled "not a bipolar transistor" and gets no I-V

`dev.isBJT` is true for 3-layer `npn`/`pnp`.

The last step calls `jsim_breakdown`, which adds the breakdown estimates `dev.BD(j)` ([breakdown.md](breakdown.md)).

## Output `dev`

`dev.nL`, `dev.L(k)` (all fields above plus `EF`, `width` in cm, `Wum` in um), `dev.V`, `dev.J`, `dev.J0`, `dev.xi`, `dev.Ltot`, `dev.kind`, `dev.isBJT`, `dev.warn` (cell array of messages). `jsim_solve_poisson` later adds `dev.punch`.
