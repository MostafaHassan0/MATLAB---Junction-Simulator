# `jsim_cv` - depletion capacitance

**File:** `core/jsim_cv.m`  **Called by:** `jsim_simulate`  **Calls:** `jsim_junction`

For every **pn** junction in the stack it sweeps the voltage and records the depletion capacitance per unit area. Isotype junctions are skipped (there is no depletion capacitance formula for them), so a pure n-N device gives an empty result and the plot says *no pn junction*. A transistor gives two curves: J1 (emitter-base) and J2 (base-collector).

## What it computes

For each pn junction $j$ between layers A and B:

1. Voltage axis: 300 points from $-\max(3,\ -V_j + 1)$ V up to $V_{bi} - 0.05$ V (forward positive).
2. For each voltage the Fermi levels are set the same way as in `jsim_build_device` and `jsim_junction` returns $C_j$:

$$C_j(V) = \sqrt{\frac{q\,\varepsilon_1\varepsilon_2 N_1 N_2}{2\,(\varepsilon_1 N_1 + \varepsilon_2 N_2)\,(V_{bi} - V)}}$$

This is $C_j = \varepsilon/W$ for a homojunction: a parallel-plate capacitor whose gap is the depletion width $W(V)$.

## Output

`CV.j{k}` for each pn junction, a struct with:

| Field | Meaning |
| --- | --- |
| `V`, `C` | voltage (V) and capacitance (F/cm^2) |
| `Vbi` | built-in voltage of this junction at equilibrium |
| `Vop`, `Cop` | applied voltage and its capacitance (the dot on the plot) |
| `name` | label such as `J1 (InP/In0.53Ga0.47As)` |

With graded doping the capacitance comes from the ramp ([grading.md](grading.md)); it is `NaN` (not drawn) where the forward bias is too high for a solution.

## Why also plot $1/C_j^2$?

$$\frac{1}{C_j^2} = \frac{2\,(\varepsilon_1 N_1 + \varepsilon_2 N_2)}{q\,\varepsilon_1\varepsilon_2 N_1 N_2}\,(V_{bi} - V)$$

is a **straight line** in $V$ for an abrupt junction. (For a linearly graded one it is $1/C_j^3$ that is nearly straight.) Its slope gives the doping (for a one-sided junction, $N = 2/(q\varepsilon\,|d(1/C^2)/dV|)$) and the intercept with the voltage axis is $V_{bi}$. That is how $N$ and $V_{bi}$ are extracted from a C-V measurement.

The capacitance grows without bound as $V \to V_{bi}$ in this model; the sweep stops at $V_{bi} - 0.05$ V to keep the plot readable. Real forward-bias capacitance is dominated by diffusion capacitance, which is not modelled.
