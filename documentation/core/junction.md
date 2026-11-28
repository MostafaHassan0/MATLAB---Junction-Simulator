# `jsim_junction` - the depletion approximation for one junction

**File:** `core/jsim_junction.m`  **Called by:** `jsim_build_device`, `jsim_iv`, `jsim_cv`

Given the layer on the left (`A`), the layer on the right (`B`) and the Fermi level of each neutral layer (`EFl`, `EFr`, bias included), it returns the textbook (abrupt, fully depleted) description of that one junction: built-in voltage, depletion widths, peak field and capacitance. These are the *dashed brown* curves in the plots and the numbers in the Summary tab. The numerical Poisson solver (`jsim_solve_poisson`) does not use them to find the potential; it uses them only to place the quasi-Fermi levels and to overlay for comparison.

## Band offsets

$$\Delta E_c = E_c(B) - E_c(A) = \chi_A - \chi_B, \qquad \Delta E_v = E_v(B) - E_v(A) = (\chi_A + E_{g,A}) - (\chi_B + E_{g,B})$$

A positive value means the band is higher on the right.

## Potential drop across the junction

Work functions $W = \chi - (E_F - E_c)$ are stored per layer (`Wf`). The electrostatic potential difference between the two neutral regions is

$$\psi_L - \psi_R = (E_{F,R} + W_B) - (E_{F,L} + W_A)$$

At equilibrium ($E_F = 0$ on both sides) that is $W_B - W_A$, which gives the built-in voltage.

## Case 1: pn junction (opposite types)

Let `s = +1` if the left layer is n-type, `-1` if it is p-type (so the field points from n to p).

- **Built-in voltage:** $V_{bi} = s\,(W_B - W_A)$
- **Forward-positive bias:** $V_a = (E_{F,n} - E_{F,p})$ (positive when the p side is positive)
- **Total drop:** $V_t = V_{bi} - V_a$

If $V_t < 2kT$ the code uses $V_t = 2kT$ and records the warning *forward bias reaches V_bi: depletion approximation no longer valid*. This keeps the square roots real; the numbers beyond that point are not physical.

With $1$ = left layer and $2$ = right layer ($N_1$, $N_2$ doping, $\varepsilon_1$, $\varepsilon_2$ permittivity), the depletion depths are the heterojunction form of the Chapter 4 result in Muller & Kamins:

$$x_1 = \sqrt{\frac{2\,\varepsilon_1\varepsilon_2 N_2 V_t}{q N_1\,(\varepsilon_1 N_1 + \varepsilon_2 N_2)}}, \qquad x_2 = x_1\,\frac{N_1}{N_2}$$

charge neutrality ($N_1 x_1 = N_2 x_2$) fixes the second one. Then:

| Result | Formula |
| --- | --- |
| `W` | total depletion width $x_1 + x_2$ |
| `Emax` | $\mathcal{E}_{max} = q N_1 x_1/\varepsilon_1$ (field on the left side of the interface) |
| `Cj` | $C_j = \sqrt{\dfrac{q\,\varepsilon_1\varepsilon_2 N_1 N_2}{2(\varepsilon_1 N_1 + \varepsilon_2 N_2)\,V_t}}$ in F/cm^2 |
| `V1`, `V2` | share of $V_t$ dropped on each side: $q N_i x_i^2/(2\varepsilon_i)$ |
| `sgn` | `s`, used when drawing the approximate field and charge |

For a homojunction ($\varepsilon_1 = \varepsilon_2$) these reduce to the familiar $W = \sqrt{2\varepsilon V_t (1/N_1 + 1/N_2)/q}$ and $C_j = \varepsilon/W$.

### Graded doping

If the junction has graded doping, `x1`, `x2`, `W`, `Emax`, `Cj`, `V1` and `V2` are replaced by the solution for the doping ramp: see [grading.md](grading.md). `ok` is false when there is no valid depletion solution (forward bias too high).

## Case 2: isotype junction (n-N or p-P)

There is no depletion on both sides. The side that loses carriers is the one whose majority band edge bends away from the Fermi level; the sign of $\psi_L - \psi_R$ decides which. On that side only:

$$x = \sqrt{\frac{2\,\varepsilon\,V_t}{q N}}, \qquad \mathcal{E}_{max} = \frac{q N x}{\varepsilon}$$

The other side forms an accumulation layer, which the depletion approximation cannot describe; it only appears in the numerical Poisson solution. `Cj` is `NaN` (no C-V is drawn) and the warning *isotype junction: depletion approximation only on the depleted side* is attached.

## Output struct `J`

`dEc`, `dEv`, `kind` (two letters such as `'np'`), `isPN`, `Va`, `Vbi`, `Vt`, `x1`, `x2`, `W`, `Emax`, `Cj`, `sgn`, `V1`, `V2`, `ok`, `warn`. Lengths are in cm and fields in V/cm.
