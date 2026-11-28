# `jsim_solve_poisson` - the numerical band diagram

**File:** `core/jsim_solve_poisson.m`  **Called by:** `jsim_simulate`  **Calls:** `jsim_fd12`, `jsim_dfd12`

This is the heart of the simulator. It finds the electrostatic potential $\psi(x)$ through the whole layer stack by solving Poisson's equation with Fermi-Dirac carrier statistics, then derives every curve the plots need (bands, field, charge, carriers, region shading). Nothing in the band diagram is drawn by hand: spikes, notches, Debye tails and accumulation layers all come out of the solution.

## The equation

$$\frac{d}{dx}\!\left(\varepsilon\,\frac{d\psi}{dx}\right) = -q\,\big(p - n + N_d - N_a\big)$$

with the carrier densities

$$n = N_c\,F_{1/2}\!\left(\frac{E_{Fn} - E_c}{kT}\right), \qquad p = N_v\,F_{1/2}\!\left(\frac{E_v - E_{Fp}}{kT}\right)$$

and the band edges tied to the potential by taking the vacuum level as $-q\psi$:

$$E_c = -\psi - \chi, \qquad E_v = E_c - E_g$$

Because $\chi$ and $E_g$ jump at a heterointerface, $E_c$ and $E_v$ jump with them. That is where the band offsets enter the solution. $\varepsilon$ also changes from layer to layer.

## Step 1: the grid

A coarse grid of 1500 uniform points covers the whole device. Around each interface, 90 more points on each side are spaced logarithmically from 0.1 nm out to the smaller of 0.3 um and 45% of the thinner neighbouring layer. This resolves the sharp features at the junction without needing a huge uniform grid. Points are sorted, duplicates and points closer than 0.02 nm are removed, and no node is allowed to sit exactly on an interface (the interface falls inside a cell, and the permittivity of that cell is taken at its midpoint).

A graded junction adds 300 uniform points across its graded zone, and there $\chi$, $E_g$, $N_c$, $N_v$, $\varepsilon$ and the doping become functions of $x$ ([grading.md](grading.md)).

## Step 2: the quasi-Fermi levels are *imposed* (Shockley picture)

The solver does **not** solve the continuity equations. Instead the quasi-Fermi levels are set up front from the textbook low-injection assumptions, and then Poisson's equation is solved with them fixed:

1. In each neutral layer the **majority** quasi-Fermi level is flat at that layer's Fermi level (`EF` from `jsim_build_device`).
2. **Both** quasi-Fermi levels are flat across a pn depletion region.
3. In a neutral region the **minority** carrier density follows the diffusion solution with finite width $W_q$ between the two edges ($s$ measured from the left edge):

$$\Delta m(s) = \frac{\Delta m_L\,\sinh\!\big((W_q - s)/L\big) + \Delta m_R\,\sinh(s/L)}{\sinh(W_q/L)}$$

At a depletion edge next to a pn junction $\Delta m = m_0\,(e^{qV_{jn}/kT} - 1)$, where $V_{jn}$ is the Fermi-level split across that junction (forward bias gives injection, reverse bias gives extraction down to $-m_0$). At an ohmic contact $\Delta m = 0$. The ratio of sinh functions is computed without overflow in `sinhratio`.

The minority quasi-Fermi level then follows from the density: $E_{Fn} = E_F + kT\ln(n/n_0)$ in a p layer, $E_{Fp} = E_F - kT\ln(p/p_0)$ in an n layer. The depletion edges used here come from `jsim_junction`.

If a neutral region is thinner than 1 nm after subtracting the depletion regions, the layer is flagged as **punched through** (`dev.punch`), a small artificial width is used so the formula stays finite, and the app shows a warning.

## Step 3: Newton iteration for $\psi$

On the grid, Poisson's equation becomes a tridiagonal system (finite volumes with the cell permittivity $\varepsilon$):

$$c^+_i(\psi_{i+1} - \psi_i) - c^-_i(\psi_i - \psi_{i-1}) + q\,\rho_i = 0$$

with $c^{\pm}$ from the permittivity and spacing. The two end points are fixed to the neutral-contact values $\psi = \eta\,kT - E_F - \chi$ of the first and last layers (Dirichlet boundary conditions: ohmic contacts).

- **Initial guess:** local charge neutrality, layer by layer.
- **Jacobian:** analytic, with $\partial n/\partial\psi$ and $\partial p/\partial\psi$ from `jsim_dfd12`. It is assembled as a sparse tridiagonal matrix.
- **Damping:** each update is compressed as $\delta \to \mathrm{sign}(\delta)\,kT\ln(1 + |\delta|/kT)$, so a huge first step cannot throw the iteration off.
- **Stop:** when the largest update is below $10^{-10}$ V, or after 400 iterations (then the Notes box says *Poisson solver did not fully converge*).

## Step 4: outputs

All lengths in the result are **micrometres** (the grid is converted at the end).

| Field | Meaning |
| --- | --- |
| `x`, `xm`, `xi` | grid nodes, cell midpoints, interface positions (um) |
| `lay` | layer index of each node |
| `psi` | potential relative to the left contact (V) |
| `Ec`, `Ev` | band edges (eV) |
| `Ei` | intrinsic level $(E_c + E_v)/2 + \tfrac{kT}{2}\ln(N_v/N_c)$ |
| `EFn`, `EFp` | quasi-Fermi levels (eV) |
| `E` | field $-\Delta\psi/\Delta x$ at the cell midpoints (V/cm) |
| `rho` | $\rho/q = p - n + N_d - N_a$ (cm^-3) |
| `n`, `p`, `Nnet`, `ni` | carrier densities, net doping $N_d - N_a$, intrinsic density |
| `iter` | Newton iterations used |

### Depletion-approximation overlay

For each junction the depletion edges are $a = x_i - x_1$ and $b = x_i + x_2$ (from `jsim_junction`). The code builds

- `Edep`: a triangular field, rising linearly from $a$ to the interface and falling to zero at $b$, with each slope set by the doping and permittivity on that side (parabolic inside a doping ramp);
- `rhodep`: the net doping between $a$ and $b$ (a box of $\pm N$ on each side if abrupt);
- `psidep`: the integral of `Edep`, $\psi = -\int \mathcal{E}\,dx$;
- `depEdges`: the edge positions $a$, $b$ that lie inside the device (the dashed brown lines).

### Region classification (the shading)

Each node is classified from the Poisson solution:

| Class | Name | Rule |
| --- | --- | --- |
| 0 | quasi-neutral (green) | $\lvert \rho/q\rvert  \le 0.1\,\lvert N_d - N_a\rvert$ |
| 1 | depleted space charge (orange) | $\lvert \rho/q\rvert  > 0.1\,\lvert N_d - N_a\rvert$ |
| 2 | mobile-charge space charge (purple) | class 1 **and** (majority density $> 1.1\,\lvert N_d - N_a\rvert$ **or** minority density $> \lvert N_d - N_a\rvert$): an accumulation or inversion layer |

`segments` then merges contiguous nodes of the same class into `[x_start, x_end, class]` rows (`R.seg`), with the boundaries placed halfway between nodes. `jsim_prep_axes` paints these as patches.

## Why the numerical and the approximate curves differ

The depletion approximation assumes a sharp edge at $-x_p$ and $x_n$. The numerical solution has smooth Debye tails beyond them, a field peak slightly lower than $q N x/\varepsilon$, and (at a heterojunction) charge from mobile carriers in the notch. Seeing both on the same plot is the point of the app.
