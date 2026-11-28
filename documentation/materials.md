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
| `Ec16` | critical field at $10^{16}$ cm^-3, for the [breakdown estimate](core/breakdown.md) | V/cm |
| `Ec16_est` | true if `Ec16` is scaled from another material | |
| `ni` | computed from $N_c$, $N_v$, $E_g$ | cm^-3 |
| `ni_override` | empty, or a number that replaces $n_i$ | cm^-3 |

`ni_override` rescales **both** $N_c$ and $N_v$ by the same factor so $n_i$ becomes the number you give while the intrinsic level stays where it was. `Si.m` uses it.

### Silicon follows the course book

`Si.m` uses Muller & Kamins, 3rd ed. (M&K):

| Quantity | Value | Where in M&K |
| --- | --- | --- |
| $E_g$, $\chi$, $\varepsilon_r$ | 1.124 eV, 4.05 eV, 11.7 | Table 1.3 |
| $N_c$, $N_v$ | $2.8\times10^{19}$, $1.04\times10^{19}$ cm^-3 | Table 1.3 |
| $n_i$ | $1.45\times10^{10}$ cm^-3 | Table 1.3 |
| electron mobility | arsenic set: 1417, 52.2, $9.68\times10^{16}$, 0.680 | Fig. 1.16 |
| hole mobility | boron set: 470.5, 44.9, $2.23\times10^{17}$, 0.719 | Fig. 1.16 |
| critical field at $10^{16}$ | $4.41\times10^5$ V/cm, from $BV = 63$ V | Table 4.1, example p. 209 |
| lifetimes | not from the book | |

- **$n_i$ against $N_c$, $N_v$, $E_g$:** the book's own $N_c$, $N_v$ and $E_g$ give $n_i = 6.2\times10^9$, not $1.45\times10^{10}$. The app keeps $n_i$, the value the book uses in its problems, so it works with $N_c = 6.6\times10^{19}$ and $N_v = 2.4\times10^{19}$. $V_{bi}$ follows the book; $E_F - E_c$ differs by about 22 meV from a hand calculation with $N_c = 2.8\times10^{19}$.
- **Mobility:** Table 1.1 of the book differs from its own formula by up to about 3.5 % (for holes at $10^{16}$: 444 in the table, 429 from the formula). The app uses the formula.

Included materials: Si, Ge, GaAs, Al0.3Ga0.7As, In0.53Ga0.47As (lattice matched to InP), InP, Ga0.51In0.49P, In0.52Al0.48As and strained Si0.8Ge0.2. The source of the numbers is in the header comment of each file. The ternary and strained values are approximate; check them against the Ioffe database before quoting results.

## Adding a material

1. Copy `materials/GaAs.m` (not `Si.m`, which forces its own $n_i$) to a new file, for example `materials/GaN.m`.
2. Rename the function inside the file to match the file name (`function m = GaN()`).
3. Change `m.name` and the numbers, including `m.Ec16`. Keep the `m.ni` and `m.ni_override` lines at the end.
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
