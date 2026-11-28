# User guide

## Starting the app

Open MATLAB (R2020b or newer, no toolboxes needed), make the project folder the current folder, and run

```matlab
JunctionSimulatorApp
```

In MATLAB Online, open the repository with the *Open in MATLAB Online* button in the README (or upload the folder to MATLAB Drive), open the folder in the Current Folder panel, and run the same command.

## Building a device

1. Pick a **preset** to start, or set the layers yourself. Whenever you edit a control the Preset box switches to `(custom)`.
2. **Layers** (left to right): material, donors or acceptors, doping $N$ in cm^-3 (type it like `1e17`; allowed range $10^{12}$ to $10^{21}$), and width $W$ in um. Set layer 3 to `none` for a two-layer junction. Tick **Automatic layer widths** to let the app choose widths that leave room for the depletion regions.
3. **Junction bias:** enter the magnitude and choose *Forward* or *Reverse*. Forward means the p side is positive (for an isotype junction, the right layer is positive). In a transistor J1 is base-emitter and J2 is base-collector; normal operation is J1 *Forward*, J2 *Reverse*.
4. **Junction profile:** leave each junction *Abrupt*, or grade its doping, its composition, or both over a width in nm. See [core/grading.md](core/grading.md).
5. With **Live update** ticked the plots refresh after every change (0.2 to 1 s; graded transistors take longer). Untick it to change several things first, then press **Update**.

What you can build:

| Layers | Types | Device |
| --- | --- | --- |
| 2 | p, n (either order) | pn junction (homo- or heterojunction) |
| 2 | n, n or p, p | isotype junction (n-N, p-P) with an accumulation layer |
| 3 | n, p, n or p, n, p | BJT or HBT (SHBT, DHBT), with I-V |
| 3 | anything else | a three-layer stack: band and position plots, C-V of any pn junction, no I-V |

## Reading the plots

The **Bands and electrostatics** tab shows six position plots. All of them share the same shading:

| Colour | Meaning |
| --- | --- |
| green | quasi-neutral region (QNR) |
| orange | space-charge region, depleted |
| purple | space charge from mobile carriers (accumulation or inversion) |
| dashed brown vertical lines | edges of the depletion approximation |
| solid black vertical lines | the interfaces between layers |
| dotted grey vertical lines | the ends of a graded zone |

Solid curves are the numerical Poisson solution; dashed brown curves are the depletion approximation. The other tabs are **I-V**, **C-V** and **Summary** (numbers: $V_{bi}$, widths, peak field, $C_j$, current, $\beta$). The **Notes** box lists warnings, for example that a layer is degenerate, that forward bias is close to $V_{bi}$, or that a layer is fully depleted.

How each plot is built is explained in [plots/](plots/).

## One plot in its own window

To look at, compare or screenshot a single plot:

- **Right-click** any plot and choose *Open in new window*, or
- pick the plot in the **Plot** list in the control panel and press **Open in window**.

Each window holds one plot and has the axes toolbar (zoom, pan, data tips, export) when you hover over it. Windows are snapshots: they keep the values from the moment you opened them, so you can change the inputs and open the same plot again to compare two devices or two biases side by side.

## Presets

- **Save preset...** asks for a name and stores the current materials, doping, widths, biases and junction profiles as a `.json` file in `presets/`. Saved presets appear in the Preset list marked with `*`.
- **Delete preset** removes the selected saved preset (built-in presets cannot be deleted).
- To share a preset, send the `.json` file; the other person puts it in their `presets/` folder.

Built-in presets: Si pn diode (equilibrium, 0.5 V forward, 5 V reverse), N-AlGaAs / p-GaAs, n-InP / n-InGaAs isotype, Si npn and pnp BJT, InP/InGaAs SHBT, InP/InGaAs/InP DHBT, GaInP/GaAs HBT, Si/SiGe/Si HBT.

## Saving figures

| Where | How |
| --- | --- |
| any MATLAB | open the plot in its own window and use the export button in the axes toolbar |
| desktop MATLAB | **Save PNGs...** writes three files (bands and electrostatics, I-V, C-V) to a folder you choose |
| scripts | `tests/run_examples.m` writes PNGs to `figs/` |

## Things to try

1. **Preset: Si pn diode, reverse 5 V.** Compare the field and potential plots with the equilibrium preset: the depletion region widens as $\sqrt{V_{bi} + V_R}$ and $C_j$ falls.
2. **Change the doping** of one side by a factor of 100 and watch the depletion region move almost entirely into the lighter side (one-sided junction).
3. **N-AlGaAs / p-GaAs:** the step in $E_c$ at the interface comes from the band offset. (For a purple accumulation region use the isotype preset.)
4. **Isotype preset:** there is no pn junction, so the C-V tab says so, but the carriers plot shows an electron accumulation layer.
5. **Si npn BJT:** raise the reverse bias on J2 and see the neutral base shrink and $\beta$ rise (Early effect).
6. **DHBT vs SHBT:** compare the conduction-band spike at the base-collector junction.
7. **Si pn diode, graded doping, 300 nm:** the charge becomes a ramp, the peak field drops, and $1/C_j^2$ is no longer a straight line.
8. **DHBT, graded composition, 30 nm on both junctions:** the conduction-band spikes disappear.
9. In the C-V tab of an abrupt junction, read $V_{bi}$ from the intercept of the $1/C_j^2$ line.

## Troubleshooting

| Problem | Cause and fix |
| --- | --- |
| "Doping of layer k should be between 1e12 and 1e21" | the doping box is outside the allowed range or not a number |
| a *Simulation error* alert | read the message; most often a bad doping value |
| "forward bias reaches V_bi" | the depletion approximation fails; lower the forward bias |
| "forward bias too high for the graded depletion approximation" | the ramp is too wide for this bias; use a narrower grade or less forward bias |
| "reverse bias ... is ABOVE the estimated breakdown voltage" | a real junction would break down; the plotted current does not include it ([core/breakdown.md](core/breakdown.md)) |
| "grading width reduced" | the grade did not fit the hand-set layer widths |
| "layer is degenerate" | $E_F$ is inside a band: the plots are still valid (Fermi-Dirac statistics), but textbook formulas lose accuracy |
| "A layer is fully depleted (punch-through)" | a layer is too thin for its bias; make it wider or lower the reverse bias |
| a preset says a material is not found | the material file was removed or renamed in `materials/` |
| a new material is missing in the list | restart the app; materials are read at start-up |
| a plot window does not open | run a simulation first (the window needs a result) |
| **Save PNGs...** does nothing in MATLAB Online | it needs desktop MATLAB; use a plot window and its toolbar instead |
