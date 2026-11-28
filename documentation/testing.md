# Tests and examples

Both scripts live in `tests/` and work from any current folder: they find the project folder from their own location. They need no GUI. `run_tests.m` passes all 28 checks in GNU Octave 10.2.

```matlab
run('tests/run_tests.m')
run('tests/run_examples.m')
```

## `tests/run_tests.m` - physics checks

Compares the simulator with closed-form textbook results (Muller & Kamins Ch. 4). Each line prints `got`, `want` and `ok` or `FAIL`. The tolerance is a relative error.

| # | Check | Tolerance |
| --- | --- | --- |
| 1 | built-in voltage $V_{bi} = kT\ln(N_aN_d/n_i^2)$ for a Si pn diode ($N_a = 10^{17}$, $N_d = 10^{16}$) | 0.5 % |
| 1 | depletion width $W = \sqrt{2\varepsilon V_{bi}(1/N_a + 1/N_d)/q}$ | 0.5 % |
| 1 | peak field of the depletion approximation | 0.5 % |
| 1 | peak field of the **Poisson** solution against the depletion approximation | 6 % |
| 1 | potential drop from the Poisson solution against $V_{bi}$ | 1 % |
| 1 | $C_j = \varepsilon/W$ | 0.5 % |
| 2 | width ratio at -5 V against $\sqrt{(V_{bi} + 5)/V_{bi}}$ | 0.5 % |
| 2 | potential drop from Poisson at -5 V against $V_{bi} + 5$ | 1 % |
| 3 | InP/InGaAs conduction-band offset against $0.39\,\Delta E_g$ | 0.1 % |
| 4 | quasi-Fermi-level split at the junction at 0.5 V forward against $qV$ | 0.1 % |
| 5 | linearly graded Si junction at -5 V: $W$, peak field and $C_j$ against the textbook formulas | 0.5 % |
| 5 | its Poisson peak field against $qaW^2/8\varepsilon$ | 2 % |
| 6 | a 1 nm grade reproduces the abrupt $W$ and Poisson peak field | 0.1 %, 0.5 % |
| 7 | graded composition leaves no step in $E_c$; the abrupt junction has the full $\Delta E_c$ | 20 meV, 5 % |
| 8 | breakdown: $BV$, critical field, $N^{-3/4}$ scaling and the graded ionisation integral against closed forms | 0.2 % to 0.5 % |
| 8 | breakdown warning at 100 V reverse and none at 5 V | exact |
| 9 | Si values of the book: $n_i$, the $\phi_i = 0.753$ V example (p. 187), $BV = 63$ V at $10^{16}$ and 350 V at $10^{15}$ (Table 4.1) | 0.1 % to 2 % |

Together they test the numerical Poisson solver against the analytic depletion approximation, the bias bookkeeping (Fermi levels), the heterojunction offset rule, and the quasi-Fermi-level construction. A failing line usually means a material number or a sign convention was changed.

## `tests/run_examples.m` - batch run

Simulates four devices without the GUI (Si pn diode at 0.5 V forward and 5 V reverse, InP/InGaAs SHBT and DHBT in active mode), prints each Summary to the command window, and saves three PNG files per device (`<tag>_bands.png`, `<tag>_IV.png`, `<tag>_CV.png`) in `figs/`. Edit the table at the top of the file to try other stacks: each row is a tag, a list of material names, one type letter per layer, the doping vector and the bias vector.

The PNG export uses `figure` and `print`, so it needs desktop MATLAB or Octave; Octave needs its Qt graphics (`octave-gui --no-gui`, not `octave-cli`), and its PNGs may have badly placed legends; MATLAB gives the better figures.

## Adding your own check

Copy a block in `run_tests.m`:

```matlab
R = jsim_simulate(jsim_config(M, {'Si','Si'}, 'pn', [1e17 1e16], 0));
check('what I test', R.dev.J(1).W*1e4, my_expected_value_in_um, 0.005);
```

The helper `check(name, got, want, tol)` prints `ok` when $|got - want| \le tol\cdot|want|$.
