# The app: how `JunctionSimulatorApp.m` is organised

The GUI is a single function with nested callbacks. It uses `uifigure`, `uigridlayout` and `uiaxes`, so it needs MATLAB R2020b or newer and runs in desktop MATLAB and MATLAB Online.

## Start-up

1. Find the project folder (`fileparts(mfilename('fullpath'))`) and add `core/` and `plots/` to the path.
2. Load the materials with `jsim_load_materials`.
3. Create the `presets/` folder if it does not exist and read the built-in presets plus every `*.json` file in it.
4. Build the window, select the first preset and run the first simulation.

## Window layout

A 1-by-2 grid: a 350 px control panel on the left and the plots on the right.

**Control panel** (a scrollable 27-row by 4-column grid, from top to bottom):

| Rows | Content |
| --- | --- |
| 1 | Preset drop-down |
| 2-10 | for each of the three layers: a material drop-down, a donor/acceptor drop-down, the doping $N$, the width $W$; then the *Automatic layer widths* box |
| 11-14 | bias of J1 and J2 (magnitude plus Forward/Reverse) and a reminder of the sign convention |
| 15-17 | junction profile of J1 and J2 (abrupt or graded) and the grading width in nm |
| 18 | *Live update* box and *Update* button |
| 19 | *Save preset...* and *Delete preset* |
| 20-21 | the plot chooser and the *Open in window* button |
| 22 | *Save PNGs...* |
| 23-24 | device label, for example `npn double-heterojunction HBT (DHBT): n-InP \| p-In0.53Ga0.47As \| n-InP` |
| 25-27 | Notes box: warnings and, for a transistor, $\beta$ |

**Plot area** (tabs):

| Tab | Content |
| --- | --- |
| Bands and electrostatics | six axes in a 2 by 3 grid: bands, field, potential, charge, carriers, band line-up |
| I-V | two axes |
| C-V | two axes |
| Summary | the text from `jsim_summary` in a monospaced box |

## The flow of a change

```
you change a control
   -> changed()            sets Preset to "(custom)", updates enabled/disabled controls
   -> runSim()  (if Live update is on, or when you press Update)
        -> readUI()        reads the controls, checks the doping, builds cfg
        -> jsim_simulate(cfg)
        -> drawAll()       calls the eight plot functions, fills Notes and Summary
        -> (automatic widths) writes the chosen widths back into the W boxes
```

Errors in `readUI` or in the simulation are shown in an alert box ("Simulation error") and leave the previous plots in place. The pointer shows a watch while a simulation runs.

`enableControls` greys out layer 3 and J2 when layer 3 is `none`, and greys out the width boxes while *Automatic layer widths* is ticked and a grading width while its junction is abrupt.

## Plot windows

`openPlot(idx)` opens one plot alone in its own window. `idx` is the position in `plotNames` (the chooser in the panel) or the index of the axes you right-clicked.

- The window is a new `uifigure` with one `uiaxes`, the same kind of window as the app itself (chosen with MATLAB Online in mind).
- It calls the same plot function as the main window with the **current** result `R`. For the paired plots (I-V, C-V) both axes are drawn into a temporary pair and the one you did not ask for is deleted, so each window shows one plot.
- The window is a **snapshot**: it does not update when you change the inputs. Open it again to refresh. You can open as many windows as you like and compare different results side by side.
- Right-click a plot in the main window and pick *Open in new window* for the same thing. Each `uiaxes` has its own context menu for this.

Windows made by `uifigure` have the axes toolbar (zoom, pan, data tips, export to PNG/PDF) that appears when you hover over a plot.

## Presets

A preset is a small struct: `name`, `mat` (cell array of material names), `type` (`'npn'`, `'np'`, ...), `N` (vector), `V` (signed bias, forward positive), `grade` and `gradeW` (profile and grading width in nm of each junction), and for saved presets also `W` and `auto`.

- **Built-in presets** are the table at the bottom of the file (`presets()`).
- **Saved presets** are JSON files in `presets/`. *Save preset...* reads the controls, asks for a name (`inputdlg`), writes `<name>.json` (characters other than letters, digits, `_`, `-` and space become `_`), and asks before overwriting.
- They appear in the drop-down with a `*` in front of the name, sorted alphabetically after the built-in ones.
- *Delete preset* removes the selected saved preset's file after confirmation; built-in presets cannot be deleted.
- If a preset names a material that no longer exists, an alert explains and nothing changes.

Example file:

```json
{
  "name": "My HBT",
  "mat": ["InP", "In0.53Ga0.47As", "InP"],
  "type": "npn",
  "N": [5e17, 1e19, 5e16],
  "W": [0.3, 0.1, 0.4],
  "V": [0.7, -1.5],
  "auto": true,
  "grade": ["composition", "composition"],
  "gradeW": [30, 30]
}
```

`auto: true` means the widths are chosen automatically when the preset is loaded and the `W` values in the file are ignored; with `auto: false` the box is unticked and the saved widths are used. `grade` entries are `abrupt`, `doping`, `composition` or `both`; files without them (saved before grading existed) load as abrupt. You can edit these files by hand or copy them to another machine (put them in the `presets/` folder next to the app).

## Save PNGs

*Save PNGs...* draws the plots into ordinary figures with `jsim_plot_all(R, 'off')` and prints three PNG files (bands and electrostatics, I-V, C-V) at 150 dpi to the folder you pick. This uses `figure` and `print`, so it works in desktop MATLAB only. In MATLAB Online use the axes toolbar of a plot window to export instead.
