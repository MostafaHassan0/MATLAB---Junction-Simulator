# `jsim_breakdown` - breakdown voltage estimate

**File:** `core/jsim_breakdown.m`  **Called by:** `jsim_build_device`  **Calls:** `jsim_junction`, `jsim_ramp`

Estimates the avalanche breakdown voltage of each pn junction from the doping and warns when the reverse bias comes close. It is an **estimate and a warning only**: the I-V curves do not break down.

## Critical field from the doping

The critical field of a one-sided abrupt junction rises slowly with doping:

$$\mathcal{E}_c(N) = \mathcal{E}_{c,16}\left(\frac{N}{10^{16}\ \text{cm}^{-3}}\right)^{1/8}$$

$\mathcal{E}_{c,16}$ is `Ec16` in each material file. The one-sided breakdown voltage (applied plus built-in) then falls as $N^{-3/4}$:

$$BV + V_{bi} = \frac{\varepsilon\,\mathcal{E}_c^2}{2qN}$$

## Any junction: the ionisation integral

The 1/8 power is the same as an ionisation coefficient $\alpha = A\mathcal{E}^7$ with $A = 8q\cdot10^{16}/(\varepsilon\,\mathcal{E}_{c,16}^8)$. The code looks for the reverse voltage at which

$$\int \alpha\,dx = 1$$

over the depletion region of `jsim_junction`, with each side using its own material.

| Junction | What the integral gives |
| --- | --- |
| one-sided abrupt | $\mathcal{E}_{max} = \mathcal{E}_c(N)$ of the light side |
| two-sided, same material | the same formula with $N = N_aN_d/(N_a + N_d)$ |
| abrupt heterojunction | $(\mathcal{E}_1/\mathcal{E}_{c1})^8 + (\mathcal{E}_2/\mathcal{E}_{c2})^8 = 1$, with the field and critical field of each side |
| graded doping | the integral over the ramp, done numerically |
| graded composition | same as the abrupt heterojunction (approximation) |
| isotype | no estimate |

## Critical field values

| Material | $\mathcal{E}_c$ at $10^{16}$ cm^-3 (V/cm) | Origin |
| --- | --- | --- |
| Si | $4.41\times10^5$ | Muller & Kamins Table 4.1 (63 V) |
| Ge | $2.0\times10^5$ | normalised measured data |
| GaAs | $5.4\times10^5$ | normalised measured data |
| InP | $5.0\times10^5$ | normalised measured data |
| In0.53Ga0.47As | $2.8\times10^5$ | normalised measured data |
| Al0.3Ga0.7As | $8.3\times10^5$ | **scaled** from GaAs |
| Ga0.51In0.49P | $9.2\times10^5$ | **scaled** from GaAs |
| In0.52Al0.48As | $5.6\times10^5$ | **scaled** from GaAs |
| Si0.8Ge0.2 | $2.7\times10^5$ | **scaled** from the Hollis value for Si |

Source for all but Si: M. Hollis et al., *Dependence of Critical Electric Field on Semiconductor Bandgap*, SAND2020-13717C, 2020 ([OSTI 1835966](https://www.osti.gov/servlets/purl/1835966)). Its "our analysis" column gives the measured values, and its band-gap trend $\mathcal{E}_c \propto E_g^{1.84}$ is used for the scaled ones. A material file without `Ec16` is scaled from Si. The Summary tab says *rough* when a scaled value is involved.

## Avalanche or tunnelling

| $BV$ | Label |
| --- | --- |
| above $6E_g/q$ | avalanche |
| $4E_g/q$ to $6E_g/q$ | mixed |
| below $4E_g/q$ | tunnelling |

$E_g$ is the gap of the side that contributes most. These are the usual textbook limits. For *mixed* and *tunnelling* the avalanche number is unreliable. If the field is critical without any bias (very heavy doping on both sides), no voltage is given.

## Where it shows up

- **Summary tab:** $BV$, its label, the peak field and the depletion depths at $BV$.
- **Notes box:** a warning when the reverse bias is above $BV$ or within 20 % of it.

## How far to trust it

- **Expect tens of percent.** Published critical fields differ: for Si at $10^{16}$ cm^-3 the book (Table 4.1) gives $BV = 63$ V, which is $4.41\times10^5$ V/cm (used here). Newer normalised data (Hollis et al.) give $3.7\times10^5$ V/cm, about 44 V. The book's 63 V and 350 V at $10^{16}$ and $10^{15}$ follow the $N^{-3/4}$ law used here; its text quotes $N^{-2/3}$ for practical diodes.
- **Thick layers are assumed.** If a hand-set layer or the base would be fully depleted before $BV$, the Summary says so and the real limit is lower. An automatic end layer is taken to be as thick as needed.
- **Flat junctions only:** no edge or corner effects, which lower $BV$ in real devices.
- **Transistors:** the J2 value is the collector-base limit $BV_{CBO}$. The open-base limit $BV_{CEO}$ is lower and is not estimated.
- One field power law for electrons and holes, at 300 K.

## Output `dev.BD(j)`

`BV` (V; `NaN` isotype, `0` critical without bias, `Inf` above $10^5$ V), `Emax` (V/cm, left side of the interface), `x1`, `x2` (cm), `mech`, `est`, `thin`.
