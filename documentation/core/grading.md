# `jsim_grading` and `jsim_ramp` - abrupt and graded junctions

**Files:** `core/jsim_grading.m`, `core/jsim_ramp.m`  **Used by:** `jsim_build_device`, `jsim_junction`, `jsim_solve_poisson`, `jsim_iv`, `jsim_cv`

Each junction has its own profile and its own grading width $w$ (nm):

| Profile | Doping | Material ($\chi$, $E_g$, $N_c$, $N_v$, $\varepsilon$) |
| --- | --- | --- |
| Abrupt (default) | steps at the interface | steps at the interface |
| Graded doping | linear ramp | steps |
| Graded composition | steps | changes smoothly from one material to the other |
| Graded doping + comp. | linear ramp | changes smoothly |

## Graded doping

For a pn junction the net doping is one straight line through the interface, clipped at the two layer dopings:

$$N_d - N_a = a\,x, \qquad a = \frac{N_1 + N_2}{w}$$

The metallurgical junction stays at the interface, and the ramp reaches $r_1 = w N_1/(N_1 + N_2)$ into the left layer and $r_2 = w N_2/(N_1 + N_2)$ into the right layer, so most of it is in the heavily doped layer. An isotype junction changes linearly from $N_1$ to $N_2$ over $w$, centred on the interface.

### Depletion approximation

`jsim_ramp(s, N, r)` returns, for one side, the charge $Q = \int_0^s N\,dt$ and the moment $M = \int_0^s t\,N\,dt$. Both sides hold the same charge, and the total drop fixes it:

$$\frac{q M_1}{\varepsilon_1} + \frac{q M_2}{\varepsilon_2} + kT\ln\frac{N_1}{N(x_1)} + kT\ln\frac{N_2}{N(x_2)} = V_{bi} - V_a$$

$V_{bi}$ is the drop between the two *uniform* layers. The logarithms are the part of it that falls in the neutral part of the ramp when a depletion edge is still inside the ramp; they are zero once the edges reach the uniform layers. If both edges are inside a symmetric ramp this is the textbook linearly graded junction:

$$W = \left(\frac{12\,\varepsilon\,V_j}{q a}\right)^{1/3}, \qquad V_j = \frac{2kT}{q}\ln\frac{aW}{2n_i} - V_a, \qquad \mathcal{E}_{max} = \frac{q a W^2}{8\varepsilon}$$

For every profile $C_j = 1/(x_1/\varepsilon_1 + x_2/\varepsilon_2)$. The equation is solved for $Q$ with Newton steps in `jsim_junction`. At high forward bias it has no solution; the Notes box says so, and the C-V curve stops there.

## Graded composition

$\chi$, $E_g$ and $\varepsilon$ change linearly, and $N_c$ and $N_v$ geometrically, over the width $w$. The grade is split like the depletion region, $c_1 : c_2 = N_2 : N_1$, so it lies mostly in the **lightly doped** layer (half and half for equal doping). Real HBTs are graded this way: inside the heavily doped layer the valence (or conduction) band is pinned, and the change of gap would appear as a barrier for minority carriers.

With the InP/InGaAs/InP DHBT preset and 30 nm on both junctions, the highest point of $E_c$ drops from 0.265 eV (abrupt, with spikes) to 0.068 eV (the base itself). Between two layers of the same material, grading the composition does nothing, and the Notes box says so.

## Layer widths

Automatic widths make room for the grade. Hand-set widths do not change, so a grade that would not fit (more than 80 % of an end layer, or 45 % of a middle layer) is shortened and the Notes box reports the new width. Dotted grey lines on the plots mark the ends of each graded zone.

## What is approximate

- **I-V:** grading enters only through the depletion widths (neutral widths and space-charge recombination). The injected minority density uses the uniform layer's value, and there is no field-aided transport in a graded base. A thicker automatic base also lowers $\beta$, so compare devices with hand-set widths.
- **Composition grading does not change the depletion approximation or the current of a fixed-width device.** Thermionic emission over a spike is not modelled, so removing the spike has no current to restore.
- **Overlay:** the dashed curves use the layer permittivities with a step at the interface. With a depletion edge inside the ramp, the dashed potential stops short of the full drop, because the rest lies in the neutral ramp.
- **Isotype junctions:** the dashed overlay is always the abrupt one. The solid curves use the real profile.
- **Region colours:** where the ramp passes through zero doping, a node takes the class of the nearest node with more than 5 % of the lighter doping.

## From a script

```matlab
% widths [] = automatic, one profile and one width (nm) per junction
cfg = jsim_config(M, {'Si','Si'}, 'pn', [1e18 1e18], -5, [], {'doping'}, 600);
cfg = jsim_config(M, {'InP','In0.53Ga0.47As','InP'}, 'npn', [5e17 1e19 5e16], [0.7 -1.5], ...
                  [], {'composition', 'composition'}, [30 30]);
```

The profile names are `'abrupt'`, `'doping'`, `'composition'` and `'both'`.
