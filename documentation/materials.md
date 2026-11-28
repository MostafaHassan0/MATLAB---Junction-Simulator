# Materials and band offsets

## One file per material

Every `*.m` file in `materials/` is a function that returns a struct at 300 K. `jsim_load_materials` reads them all at start-up, so a new file simply appears in the layer drop-downs after you restart the app.

| Field | Meaning | Unit |
| --- | --- | --- |
| `name` | text shown in the selectors; also the key used for band-offset pairs and presets | |
| `Eg` | band gap | eV |
| `chi` | electron affinity | eV |
| `eps_r` | relative permittivity | |
| `Nc`, `Nv` | effective densities of states | cm^-3 |
| `mu_n`, `mu_p` | structs `mu_max`, `mu_min`, `N_ref`, `alpha` for the Caughey-Thomas mobility | cm^2/V s |
| `tau_n0`, `tau_p0`, `N_srh` | lifetime $\tau = \tau_0/(1 + N/N_{srh})$ | s, cm^-3 |
| `ni` | computed from $N_c$, $N_v$, $E_g$ | cm^-3 |
| `ni_override` | empty, or a number that replaces $n_i$ | cm^-3 |

`ni_override` rescales **both** $N_c$ and $N_v$ by the same factor so $n_i$ becomes the number you give while the intrinsic level stays where it was. Example: the Muller & Kamins book uses $n_i = 1.45\times10^{10}$ for Si; set `m.ni_override = 1.45e10;` in `Si.m` to reproduce its answers (the file default is the Sze value, about $1.1\times10^{10}$).

Included materials: Si, Ge, GaAs, Al0.3Ga0.7As, In0.53Ga0.47As (lattice matched to InP), InP, Ga0.51In0.49P, In0.52Al0.48As and strained Si0.8Ge0.2. The source of the numbers is in the header comment of each file. The ternary and strained values are approximate; check them against the Ioffe database before quoting results.

## Adding a material

1. Copy `materials/Si.m` to a new file, for example `materials/GaN.m`.
2. Rename the function inside the file to match the file name (`function m = GaN()`).
3. Change `m.name` and the numbers. Keep the `m.ni` and `m.ni_override` lines at the end.
4. Restart the app. The new material is listed alphabetically.

A file name must be a valid MATLAB function name (no dots or dashes); the dots in `Al0p3Ga0p7As.m` are written as `p`, and the readable name `Al0.3Ga0.7As` is the `name` field.

## Band offsets between materials

Each layer's electron affinity is chosen as the stack is built (see [core/build_device.md](core/build_device.md)):

- **Default: Anderson's rule.** $\Delta E_c = \chi_{left} - \chi_{right}$. Only the files' `chi` and `Eg` values matter.
- **Measured pairs override it.** `materials/pairs/band_offsets.m` returns a table with one row per pair `{material A, material B, ratio}`. The conduction-band offset is then `ratio * |Eg_A - Eg_B|` and the wider-gap side has the higher conduction band. The pair works in either order.

Currently listed:

| Pair | $\Delta E_c/\Delta E_g$ | Source |
| --- | --- | --- |
| InP / In0.53Ga0.47As | 0.39 (about 0.23 eV) | Forrest et al., Appl. Phys. Lett. 1984 |
| In0.52Al0.48As / In0.53Ga0.47As | 0.73 (about 0.52 eV) | Ioffe / People 1983 |
| Al0.3Ga0.7As / GaAs | 0.65 | the "65/35 rule" |

To add a pair, append a row such as `'Si', 'Si0.8Ge0.2 (strained on Si)', 0.2` with the exact `name` strings of both materials. The Summary tab shows which rule applied to each junction (`measured dEc/dEg = 0.39` or `Anderson (electron affinity)`), and the band line-up plot shows the resulting $\Delta E_c$ and $\Delta E_v$.
