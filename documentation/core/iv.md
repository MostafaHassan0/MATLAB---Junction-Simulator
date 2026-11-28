# `jsim_iv` - current-voltage curves

**File:** `core/jsim_iv.m`  **Called by:** `jsim_simulate`  **Calls:** `jsim_junction`

Computes the current of the device with closed-form drift-diffusion results (not a full numerical transport solution). Current densities are in A/cm^2. What you get depends on the device:

| Device | `iv.type` | Result |
| --- | --- | --- |
| 2 layers, pn | `'diode'` | $J(V)$ with its two components |
| 2 layers, isotype | `'none'` | message *I-V not modelled for an isotype junction* |
| 3 layers, npn or pnp | `'bjt'` | Gummel plot, output curves, operating-point numbers |
| any other stack | `'none'` | message *I-V shown only for pn diodes and npn/pnp transistors* |

The depletion widths used inside the current formulas are recomputed at every voltage point with `jsim_junction`, so the neutral widths shrink with bias (Early effect in the transistor).

## Diode

Sweep: from $-V_r$ to $V_{bi} - 0.03$ V, 400 points, where $V_r = \max(2, -V_{applied} + 0.5)$. If the applied voltage is above the end of the sweep it is appended, so the operating point is always on the curve.

At each $V$ the code evaluates, with layer 1 = A, layer 2 = B and $W_1 = W_A - x_1$, $W_2 = W_B - x_2$ the neutral widths:

**Diffusion current** (finite neutral widths, so $\coth$ appears instead of 1):

$$J_{diff} = q\left[\frac{D_A m_{0,A}}{L_A}\coth\frac{W_1}{L_A} + \frac{D_B m_{0,B}}{L_B}\coth\frac{W_2}{L_B}\right]\left(e^{V/kT} - 1\right)$$

($m_0$, $D$, $L$ are the minority-carrier values of each layer). For wide neutral regions ($W \gg L$) $\coth \to 1$ and this is the ordinary Shockley diode.

**Space-charge recombination / generation:**

$$J_{gr} = q\left[\frac{n_{i,A}\,x_1}{2\tau_{gr,A}} + \frac{n_{i,B}\,x_2}{2\tau_{gr,B}}\right]\left(e^{V/2kT} - 1\right)$$

with $\tau_{gr} = \sqrt{\tau_n\tau_p}$. This is positive under forward bias (recombination) and a reverse **generation** current under reverse bias; it makes the reverse current grow with bias because $x_{1,2}$ grows.

$J = J_{diff} + J_{gr}$. The returned fields are `V`, `Jdiff`, `Jgr`, `J`, plus the operating point `Vop`, `Jop`, `Jdiff_op`, `Jgr_op`.

Not included: high injection, series resistance, thermionic emission over a band spike at a heterojunction, and breakdown.

## Transistor (npn or pnp)

Notation: layer 1 emitter E, layer 2 base B, layer 3 collector C. `VBE`, `VBC` are forward-positive junction voltages, so a normal active-mode transistor has VBE > 0 and VBC < 0 for both npn and pnp. The function returns magnitudes so both polarities share one set of formulas.

At each bias the two depletion regions are recomputed. The neutral base width is

$$W_B = W_{base} - x_{2}^{(EB)} - x_{1}^{(BC)}$$

(depletion into the base from the emitter side and from the collector side). Let $u = W_B/L_B$ (minority diffusion length in the base), $e_a = e^{V_{BE}/kT} - 1$, $e_b = e^{V_{BC}/kT} - 1$ and $k_0 = q D_B m_{0,B}/L_B$. Minority carriers in the base give the Ebers-Moll terms

$$J_{nE} = k_0\left(\coth u\; e_a - \frac{e_b}{\sinh u}\right), \qquad J_{nC} = k_0\left(\frac{e_a}{\sinh u} - \coth u\; e_b\right)$$

The carriers injected backwards into the emitter and the collector (finite neutral widths, $\coth$ form):

$$J_{pE} = q\frac{D_E m_{0,E}}{L_E}\coth\frac{W_E}{L_E}\;e_a, \qquad J_{pC} = q\frac{D_C m_{0,C}}{L_C}\coth\frac{W_C}{L_C}\;e_b$$

and recombination in the base-emitter space-charge region

$$J_{re} = q\left[\frac{n_{i,E}\,x_1}{2\tau_{gr,E}} + \frac{n_{i,B}\,x_2}{2\tau_{gr,B}}\right]\left(e^{V_{BE}/2kT} - 1\right)$$

Terminal currents:

$$J_E = J_{nE} + J_{pE} + J_{re}, \qquad J_C = J_{nC} - J_{pC}, \qquad J_B = J_E - J_C$$

Figures of merit at the operating point:

| Quantity | Definition |
| --- | --- |
| emitter efficiency $\gamma$ | $J_{nE}/(J_{nE} + J_{pE})$ |
| base transport factor $\alpha_T$ | $J_{nC}/J_{nE}$ |
| current gain $\beta$ | $J_C/J_B$ |
| neutral base width | $W_B$ |

In a heterojunction bipolar transistor the emitter has a wider gap, so the minority-carrier density $m_{0,E}$ (holes in an n-type emitter) is tiny and $\gamma \to 1$ even when the base is doped more heavily than the emitter. That does not mean the HBT presets have a larger $\beta$: the SHBT preset gives about 314 with a $10^{19}$ cm^-3 base, while the Si npn preset gives about 2100 with a $10^{17}$ cm^-3 base. The benefit is keeping a useful $\beta$ with a heavily doped, low-resistance base. (The Si value is also optimistic, because bandgap narrowing in the $10^{19}$ emitter is not modelled.)

### What is computed

1. **Gummel data.** $V_{BE}$ from 0.1 V to $V_{bi,BE} - 0.02$ V at the applied $V_{BC}$ (300 points): $|J_C|$, $|J_B|$, $|J_E|$. The operating point is marked.
2. **Output characteristics.** For up to four $V_{BE}$ values around the operating one ($V_{BE,op} + [-0.06, -0.03, 0, 0.03]$, the ones too close to $V_{bi}$ are dropped), $J_C$ versus $|V_{CE}|$ from 0 to $\max(3, 1.5\,V_{CE,op})$ V with $V_{BC} = V_{BE} - V_{CE}$. At small $V_{CE}$ both junctions are forward biased (saturation) and $J_C$ falls; at larger $V_{CE}$ the curve rises slightly with $V_{CE}$ because the base narrows (Early effect).

## Graded junctions

The depletion widths come from the graded profile; nothing else in the formulas changes ([grading.md](grading.md)).

## Limits

The ideal-diffusion formulas assume low injection and uniform doping inside each layer. There is no Kirk effect, no emitter series resistance, no thermionic limit at a spike (so the DHBT spike does not reduce the current), no bandgap narrowing and no breakdown current (see [breakdown.md](breakdown.md) for the voltage estimate).
