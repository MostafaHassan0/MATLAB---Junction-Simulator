# Shared plotting machinery

Every plot function in `plots/` has the form `jsim_plot_xxx(ax, R)`: it draws into **any** axes (an app `uiaxes`, a normal `axes`, a subplot) and reads only the result struct `R`. The same function is therefore used by the main window, by the separate plot windows, by `jsim_plot_all` and by the scripts in `tests/`.

## `jsim_prep_axes(ax, R, yl, logy)` - the shaded canvas

All position plots (everything except the band line-up, I-V and C-V) start with this call. It clears the axes and paints the background before any data is drawn:

1. `jsim_legend_off(ax)` removes an old legend; `cla(ax)` clears the axes; `hold on`, `box on`.
2. If `logy` is true the y-axis is set to log scale (carrier plot), otherwise linear.
3. **Region patches.** For each row `[x0 x1 class]` of `R.seg` (made by `jsim_solve_poisson`) a rectangle from `x0` to `x1` and from `yl(1)` to `yl(2)` is drawn in the colour of its class from `jsim_region_colors`:

| Class | Colour | Meaning |
| --- | --- | --- |
| 0 | light green | quasi-neutral region (QNR) |
| 1 | light orange | depleted space-charge region (SCR) |
| 2 | light purple | space charge from mobile carriers (accumulation or inversion) |

4. **Interface lines.** A solid dark line at each metallurgical interface (`R.xi`).
5. **Depletion-approximation edges.** A dashed brown line at each edge in `R.depEdges` ($-x_p$, $x_n$).
6. **Graded zones.** A dotted grey line at each end of a graded zone (`R.gradeEdges`).
7. **Region names.** `QNR`, `SCR` or `acc.` is written near the top of each region that is wider than 4.5 % of the device length (smaller ones would not fit).
8. Axis limits: x from 0 to the end of the device, y = `yl`; label `x (um)`; grid on.

The data lines are then plotted on top by the specific plot function. Patches and helper lines use `HandleVisibility = 'off'`, so they never appear in a legend by accident.

## `jsim_region_colors` and `jsim_region_legend`

`jsim_region_colors` returns the three colours as a 3x3 matrix (one row per class). They are light and fully opaque, so the data lines stay readable on top.

`jsim_region_legend(ax)` adds three invisible patches (with `NaN` data) whose only job is to put the green/orange/purple swatches into a legend. Only the band diagram uses it, so the legend of that plot doubles as the colour key.

## `jsim_ylim(...)` - padded y-limits

Takes any number of data vectors, ignores non-finite values, and returns `[min - 6 %, max + 16 %]` of the range. The extra 16 % at the top leaves room for the region names; 6 % at the bottom keeps the lowest curve off the frame. If all data are equal it widens the range by +-1.

## `jsim_legend_off` and `jsim_isoctave`

- `jsim_legend_off(ax)` calls `legend(ax, 'off')` inside a `try`, so it works in MATLAB and in Octave and when no legend exists.
- `jsim_isoctave()` returns true in GNU Octave. The field plot uses it to skip the LaTeX interpreter, which Octave does not support.

## `jsim_plot_all(R, visible)` - ordinary figures

Draws everything into three normal `figure` windows (position plots as a 2 by 3 subplot grid, I-V, C-V) and returns the handles. It is used by `Save PNGs...` and by `tests/run_examples.m`. It needs a desktop MATLAB or Octave; in MATLAB Online use the plot windows that the app opens instead.

## Colours used for data

| Quantity | Colour |
| --- | --- |
| $E_c$, electrons, $J_C$ | blue |
| $E_v$, holes, $J_B$ | red |
| $E_{Fn}$ | green dashed |
| $E_{Fp}$ | magenta dash-dot |
| depletion-approximation curves | brown dashed |
| Poisson solution | solid (blue, purple or black depending on the plot) |
