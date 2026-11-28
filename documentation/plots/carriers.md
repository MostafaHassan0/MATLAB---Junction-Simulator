# Carrier densities - `jsim_plot_carriers`

**File:** `plots/jsim_plot_carriers.m`  **Data:** `R.x`, `R.n`, `R.p`, `R.Nnet`, `R.ni`

Electron and hole densities on a **logarithmic** axis, together with the net doping and the intrinsic density.

## How it is built

1. Values are floored at $10^{-5}$ so the log axis never sees zero.
2. **Limits.** The top is the largest of $n$, $p$ and $|N_d - N_a|$; the lower limit is the larger of the data minimum (including $n_i$) and $10^{-30}$ times the top, divided by 10, and never below 1 cm^-3. The top is multiplied by 100 to leave room for the region names (the log-axis version of the padding in `jsim_ylim`).
3. `jsim_prep_axes(ax, R, yl, true)` paints the shading on a log y-axis.
4. Curves:

| Curve | Style |
| --- | --- |
| $n$ | blue, thick |
| $p$ | red, thick |
| $\lvert N_d - N_a\rvert$ | black dashed |
| $n_i$ | grey dotted |

## How to read it

- In a neutral region the majority density follows the doping line and the minority density is $n_i^2/N$.
- Across a depletion region both $n$ and $p$ drop far below the doping (they are "depleted"); the amount depends on the bias.
- Under forward bias the minority density rises above its equilibrium value near the junction edge and decays towards the contact; the density at the edge is $m_0\,e^{qV/kT}$.
- An **accumulation layer** at a heterojunction shows up as a peak of the majority density above the doping line, coloured purple.
- A layer where $n$ and $p$ are both close to $n_i$ is nearly intrinsic.
