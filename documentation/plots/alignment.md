# Band line-up before contact - `jsim_plot_alignment`

**File:** `plots/jsim_plot_alignment.m`  **Data:** `R.dev.L` (per-layer $\chi$, $E_g$, $W_f$) and `R.dev.J` (offsets)

This is the textbook picture of the isolated layers drawn next to each other, **before** they are joined and equilibrate. It is the only position plot that does not use the Poisson solution or the shaded canvas.

## How it is built

The vacuum level is the energy zero. For each layer $k$:

| Line | Energy | Style |
| --- | --- | --- |
| $E_c$ | $-\chi$ | blue |
| $E_v$ | $-(\chi + E_g)$ | red |
| $E_F$ (isolated layer) | $-W_f$, where $W_f$ is the work function | green dashed |

The layers are drawn as short horizontal bars with a 0.7-bar gap between neighbours. Text on the plot:

- the layer name and type above each bar, staggered in height so neighbours do not collide;
- $E_g$ in the middle of each bar;
- $\chi$ at the left of each bar, with a dotted line from the vacuum level down to $E_c$;
- between neighbours, $\Delta E_c$ and $\Delta E_v$ from `dev.J(j)` (in eV, signed: a positive value means the band is higher on the right).

The y-axis is limited to just above the vacuum level and just below the lowest valence band; the x-axis has no ticks. The legend sits horizontally under the plot.

## What to read from it

- **Which offset rule is in use.** For Anderson's rule $\Delta E_c = \chi_{left} - \chi_{right}$. For a measured pair (for example InP/InGaAs) $\Delta E_c$ is fixed by the ratio in `materials/pairs/band_offsets.m`, and $\chi$ is adjusted accordingly.
- **The built-in voltage.** The difference between the two Fermi-level lines is the work-function difference, which becomes $qV_{bi}$ once the layers touch.
- **Spikes and notches.** The jump $\Delta E_c$ drawn here is what appears as a step in $E_c$ at the interface of the band diagram; whether it ends up as a spike or a notch depends on the band bending next to it, which only the full solution shows.
