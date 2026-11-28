# Electric field, potential and charge density

All three compare the **Poisson solution** (solid) with the **depletion approximation** (brown dashed). Each starts from `jsim_prep_axes`, so the shading, interfaces and depletion edges are the same as in the band diagram. See [shared-machinery.md](shared-machinery.md).

## Electric field - `jsim_plot_field`

**Data:** `R.xm`, `R.E`, `R.Edep`

- The field lives on the **cell midpoints** `R.xm` (one fewer point than the nodes), because it is the difference quotient $\mathcal{E} = -\Delta\psi/\Delta x$.
- Both curves are divided by 1000 to show kV/cm.
- A thin black line marks $\mathcal{E} = 0$.
- The y-label and title use the LaTeX interpreter for $\mathcal{E}$, except in Octave (`jsim_isoctave`), where plain text is used.

**What to look for:** the approximate field is a triangle (linear on each side of the interface, peak at the interface). The numerical field rounds the corners; at a heterojunction the field jumps at the interface because $\varepsilon_1\mathcal{E}_1 = \varepsilon_2\mathcal{E}_2$ (continuity of displacement), so the peak is on the lower-permittivity side.

## Electrostatic potential - `jsim_plot_potential`

**Data:** `R.x`, `R.psi`, `R.psidep`

- $\psi(x) - \psi(0)$ in volts, referenced to the left contact.
- The approximate curve is the numerical integral of the approximate field, $\psi = -\int\mathcal{E}\,dx$.
- The title reminds you that $E_{vac} = -q\psi$, so the potential is the band diagram turned upside down and without the material steps.

**What to look for:** the total drop between the two flat regions equals $V_{bi} - V_a$ (this is one of the automated checks in `tests/run_tests.m`).

## Charge density - `jsim_plot_charge`

**Data:** `R.x`, `R.rho`, `R.rhodep`

- $\rho/q = p - n + N_d - N_a$ in cm^-3, from the converged solution.
- The approximate curve is a box: $+N_d$ on the n side of the depletion region and $-N_a$ on the p side, zero outside.
- A thin black line marks zero.

**What to look for:** the charge in the depletion region is nearly rectangular with sharp edges in the approximation but has smooth tails in the numerical result. In a heterojunction with an accumulation layer, a sheet of charge of the opposite sign appears next to the interface. The areas under the positive and negative parts are equal (overall neutrality).
