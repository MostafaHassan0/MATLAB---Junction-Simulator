# `jsim_summary` - the Summary tab

**File:** `core/jsim_summary.m`  **Called by:** `jsim_simulate`

Turns the result `R` into a cell array of text lines (`R.summary`), shown in the **Summary** tab of the app and printed by `tests/run_examples.m`. It calculates nothing new; it reads the numbers the other core files already produced.

## What each block contains

| Block | Lines | Source |
| --- | --- | --- |
| Device | `dev.kind` | `jsim_build_device` |
| Per layer | material, type, doping, width; $E_g$, $\chi$ actually used, $n_i$, $E_F - E_c$; minority-carrier $m_0$, $D$, $\tau$, $L$ | `dev.L(k)` |
| Per junction | $\Delta E_c$, $\Delta E_v$ and which offset rule was used; $V_{bi}$, applied voltage, total drop $V_t$; depletion depths $x_{left}$, $x_{right}$ and width $W$; peak field (depletion approximation) in kV/cm; $C_j$ in nF/cm^2; breakdown estimate | `dev.J`, `dev.J0`, `dev.BD` |
| Numerical field | the largest $\lvert \mathcal{E}\rvert$ from the Poisson solution and the Newton iteration count | `R.E`, `R.iter` |
| Current | diode: $J$ and its diffusion/SCR parts; transistor: $\lvert J_C\rvert$, $\lvert J_B\rvert$, $\beta$, emitter efficiency, base transport factor, neutral base width in nm | `R.iv` |
| Warnings | punch-through and the messages collected in `dev.warn` (degenerate layers, forward bias near $V_{bi}$, isotype note, Poisson not converged) | `dev.warn`, `dev.punch` |

All lengths are printed in um (or nm for the base width) and densities in cm^-3.

## Comparing the two peak-field lines

The summary prints the peak field twice on purpose: once from the depletion approximation (`peak field (approx)`) and once from the Poisson solution (`Numerical peak |field|`). They should agree within a few percent for a long, well-defined depletion region; larger differences show where the approximation is breaking down (very thin layers, strong forward bias, accumulation layers).
