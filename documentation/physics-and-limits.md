# Physics model and its limits

This page summarises the model in plain words. The formulas for each step are in the pages of [core/](core/).

## What is modelled

A one-dimensional stack of 2 or 3 uniformly doped layers joined by abrupt or graded junctions, at 300 K, in steady state, with an ohmic contact at each end and a voltage across each junction.

| Step | Physics | Where |
| --- | --- | --- |
| 1 | Each layer alone: Fermi level from charge neutrality with Fermi-Dirac statistics, work function, minority-carrier parameters | [build_device](core/build_device.md), [helpers](core/helpers.md) |
| 2 | Layers brought together: band offsets from Anderson's rule or measured ratios; bias enters as a Fermi-level difference $qV$ | [build_device](core/build_device.md) |
| 3 | Textbook depletion approximation for each junction ($V_{bi}$, widths, peak field, $C_j$) | [junction](core/junction.md) |
| 4 | Quasi-Fermi levels imposed with the Shockley assumptions | [solve_poisson](core/solve_poisson.md) |
| 5 | Poisson's equation solved numerically for the potential, with carrier statistics included | [solve_poisson](core/solve_poisson.md) |
| 6 | Currents from closed-form diffusion and recombination formulas | [iv](core/iv.md) |
| 7 | Capacitance from the depletion widths | [cv](core/cv.md) |

## Why both a numerical and an approximate solution

The numerical solution (solid curves) includes everything in step 5: smooth edges (Debye tails), heterojunction notches and spikes, accumulation and inversion layers, degenerate doping. The depletion approximation (dashed curves) is the hand-calculation you do in an exam. Plotting them together shows where the textbook model is accurate (the bulk of a long depletion region) and where it is not (near interfaces, at high doping, near $V_{bi}$).

## Sign conventions

- Forward bias: p side positive; isotype: right layer positive; transistor: J1 = base-emitter, J2 = base-collector.
- Vacuum level $= -q\psi$; $E_c = -\psi - \chi$. The bands go **down** where the potential goes up.
- The field is $\mathcal{E} = -d\psi/dx$ and points from n to p inside a pn depletion region (positive for an n-left, p-right device).
- $\Delta E_c > 0$ means the conduction band is higher on the right of the interface.

## Limits to keep in mind

- **No self-consistent transport.** The quasi-Fermi levels are imposed (Shockley), not obtained from the continuity equations. This is fine at low injection and fails at high injection. The app warns when forward bias reaches $V_{bi}$.
- **No thermionic emission or tunnelling** at a conduction-band spike. The DHBT spike appears on the band diagram but does not reduce the I-V.
- **Not modelled:** bandgap narrowing, incomplete ionisation, breakdown current (the app only estimates the breakdown voltage and warns, see [core/breakdown.md](core/breakdown.md)), velocity saturation, the Kirk effect, series resistance, surface effects, diffusion capacitance.
- **Grading is limited to the junctions.** Layers are uniform away from them. In the I-V, grading enters only through the depletion widths. See [core/grading.md](core/grading.md).
- **Temperature fixed at 300 K.** All material files are 300 K values.
- **Ternary and strained-alloy parameters are approximate.** Check them before using results in a report.
- **Si uses the Muller & Kamins values**, with $n_i = 1.45\times10^{10}$ cm^-3. Modern measurements give about $1\times10^{10}$, as the book notes under Table 1.3. See [materials.md](materials.md).
- **Isotype junctions:** the depletion approximation covers only the depleted side; there is no C-V or I-V.
- **Degenerate layers** (Fermi level inside a band) are handled by the Fermi-Dirac statistics in the numerical solution, but the depletion approximation assumes the Boltzmann regime.

## Further reading

The formulas follow Muller & Kamins, *Device Electronics for Integrated Circuits*, Ch. 4 (pn junction electrostatics, in heterojunction form) and Ch. 5 (diode current), and the Ebers-Moll / Gummel treatment of the bipolar transistor. Silicon uses the Muller & Kamins data; the other materials come from Sze & Ng and the Ioffe Institute database; the InP/InGaAs band offset is from Forrest et al., Appl. Phys. Lett. 1984.
