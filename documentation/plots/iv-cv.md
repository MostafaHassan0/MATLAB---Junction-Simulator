# I-V and C-V plots

Both functions draw **two** axes at once, because each pair is one computation: `jsim_plot_iv(ax1, ax2, R)` and `jsim_plot_cv(ax1, ax2, R)`. They do not use the shaded canvas (the horizontal axis is voltage, not position). Each starts by resetting both axes: remove the legend, `cla`, hold on, box on, grid on, linear y-scale. The separate plot windows of the app draw both axes and then delete the one you did not ask for.

The numbers come from `R.iv` ([core/iv.md](../core/iv.md)) and `R.cv` ([core/cv.md](../core/cv.md)).

## I-V - `jsim_plot_iv`

### Diode (`R.iv.type = 'diode'`)

| Axes | Content |
| --- | --- |
| 1: *Diode I-V (log scale)* | $\lvert J\rvert$ total (black), diffusion/Shockley part (blue dashed), space-charge recombination-generation part (orange dash-dot), on a log y-axis. A red dot marks the applied bias (shown only when $J \neq 0$). |
| 2: *Diode I-V (linear)* | $J$ against $V$ on a linear axis, starting from -0.2 V so the knee is visible. The operating point is a red dot. |

The log plot makes the two ideality regimes visible: at low forward bias the $e^{qV/2kT}$ recombination term dominates, at higher bias the $e^{qV/kT}$ diffusion term takes over. In reverse bias the generation term makes the current rise slowly with $|V|$ instead of saturating.

### Transistor (`R.iv.type = 'bjt'`)

| Axes | Content |
| --- | --- |
| 1: *Gummel plot* | $\lvert J_C\rvert$ (blue) and $\lvert J_B\rvert$ (red) against $V_{BE}$ on a log y-axis at the applied $V_{BC}$. The title carries $V_{BC}$ and $\beta$ at the operating point; the dots mark the operating $V_{BE}$. |
| 2: *Output characteristics* | $J_C$ against $\lvert V_{CE}\rvert$ for up to four $V_{BE}$ values around the operating one (one line each); the black dot is the operating point. The y-axis runs from -10 % to +125 % of the highest curve so the small negative $J_C$ in saturation is visible. |

The Gummel plot shows the ideal region where $J_C$ and $J_B$ are straight lines of slope $q/kT$ (and $q/2kT$ for the SCR part of $J_B$ at low $V_{BE}$); $\beta$ is the vertical gap between them. The output curves rise with $V_{CE}$ in the active region because the neutral base shortens (Early effect).

### No I-V

For an isotype junction or an unsupported 3-layer stack the axes show the message from `iv.msg` in the middle and have no ticks.

## C-V - `jsim_plot_cv`

For each pn junction (two curves at most, blue for J1 and red for J2):

| Axes | Content |
| --- | --- |
| 1: *Depletion capacitance* | $C_j$ in nF/cm^2 against $V$; a filled dot at the applied bias |
| 2: *$1/C_j^2$* | $1/C_j^2$ against $V$; the legend gives each junction's $V_{bi}$ |

The second plot is a straight line (for a single-doping junction) whose slope gives the doping and whose zero crossing is $V_{bi}$. If there is no pn junction (isotype stack) both axes show *no pn junction*.
