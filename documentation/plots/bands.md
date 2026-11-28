# Band diagram - `jsim_plot_bands`

**File:** `plots/jsim_plot_bands.m`  **Data:** `R.x`, `R.Ec`, `R.Ev`, `R.Ei`, `R.EFn`, `R.EFp`

The main plot: energy against position through the whole device.

## How it is built

1. **Limits.** `jsim_ylim(Ec, Ev, EFn, EFp)` pads the data, then the bottom is lowered by another 14 % of the range to make room for the layer labels.
2. **Canvas.** `jsim_prep_axes` paints the QNR/SCR shading, the interface lines and the depletion edges.
3. **Curves** (all from the Poisson solution, in eV):

| Curve | Style | Source |
| --- | --- | --- |
| $E_c$ | blue, thick | $-\psi - \chi$ |
| $E_v$ | red, thick | $E_c - E_g$ |
| $E_i$ | grey dotted | $(E_c + E_v)/2 + \tfrac{kT}{2}\ln(N_v/N_c)$ (the intrinsic level) |
| $E_{Fn}$ | green dashed | quasi-Fermi level of electrons |
| $E_{Fp}$ | magenta dash-dot | quasi-Fermi level of holes |
| $E_0$ | black dash-dot | vacuum level, **lowered** (see below) |

4. **Vacuum level $E_0$.** The true vacuum level is $E_0 = E_c + \chi$, about 4 eV above $E_c$, which would squash the bands into a thin strip at the bottom of the plot. So it is drawn **lowered by a constant**: $E_0 = E_c + \chi(x) - \min\chi + g$, with the gap $g$ equal to 12 % of the energy range of the bands. Its *shape* is the true one (it follows the band bending, is continuous across heterointerfaces, and the distance to $E_c$ changes by $\chi_1 - \chi_2$ at each interface), but its *height* is not to scale; the legend says "lowered".
5. **Region legend.** `jsim_region_legend` adds the three colour swatches; the legend is placed outside the axes on the east side.
6. **Layer labels.** Along the bottom, centred in each layer, `type-material doping` (for example `n-InP 5e+17`). The labels alternate between two heights so thin layers do not overlap their neighbours.

## How to read it

- **Equilibrium:** $E_{Fn} = E_{Fp}$ and flat across the whole device; the band bending equals $qV_{bi}$.
- **Forward bias:** the two quasi-Fermi levels separate by $qV$ across the depletion region; the minority quasi-Fermi level slopes through the neutral region (the injected-carrier diffusion profile).
- **Reverse bias:** the bands bend by $q(V_{bi} + |V|)$.
- **Heterojunction:** $E_c$ and $E_v$ jump abruptly by $\Delta E_c$, $\Delta E_v$ (smoothly over the graded zone if the composition is graded). A *spike* appears where the conduction band bends up past the interface and a *notch* where it dips.
- **Where $E_{Fn}$ is above $E_i$** the material is n-type in that region and where $E_{Fp}$ is below $E_i$ it is p-type.
