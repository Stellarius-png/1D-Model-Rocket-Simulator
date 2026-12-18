# 1D Model Rocket Trajectory Simulator (MATLAB / Simulink)

A 1D vertical flight dynamics simulator built from scratch in MATLAB and Simulink using real Estes C6 motor thrust data, variable propellant mass, signed quadratic aerodynamic drag, automatic apogee parachute deployment, and ground-impact termination.

![Launch and Ascent Zoom (0–10 s)](rocket_launch_zoom.png)

> **Status:** `v1.0` — Complete baseline simulator with exported flight metrics and plots. A **parachute diameter trade study** is planned for `v1.1`.

---

## Key Features

- Real 25-point **Estes C6** thrust curve (`NAR` RASP `.eng` data, `1.860 s` burn time, `14.090 N` ignition peak)
- Time-varying rocket mass during motor burn (linear mass depletion from wet mass to dry mass)
- Signed quadratic aerodynamic drag using v|v| so drag correctly opposes motion during both ascent and descent
- Automated **apogee parachute deployment** via a Simulink `Switch` block triggered when $v < 0$
- Automated **ground-impact termination** guarded past liftoff ($h \le 0$ **AND** $t > 2\text{ s}$)
- MATLAB post-processing script (`plotflight.m`) that prints key flight metrics and exports high-resolution plots (`300 dpi`)

---

## Repository Structure

```text
1D-Model-Rocket-Simulator/
├── rocket_params.m          # Environment, geometry, Estes C6 RASP data, and parachute parameters
├── rocket_1D.slx            # Complete 1D Simulink trajectory model
├── plotflight.m             # Extracts logged 'out' data, prints summary, and exports PNGs
├── simulink_model.jpg       # Overview screenshot of rocket_1D.slx
├── rocket_launch_zoom.png   # Zoomed launch & ascent plot (0–10 s)
└── README.md
```

## Physics & Assumptions

### Governing Equations

Applying Newton's Second Law in 1D vertical motion:

$$a(t) = \frac{T(t) - F_d(v)}{m(t)} - g$$

Where aerodynamic drag is modeled using signed velocity:

$$F_d(v) = \frac{1}{2} \rho C_d A \cdot v|v|$$

Using $v|v|$ instead of $v^2$ keeps drag pointing opposite the velocity vector automatically—downward during ascent ($v > 0$) and upward during descent ($v < 0$).

### Simulation Parameters (SI Units)

| Parameter | Symbol | Value | Notes |
| :--- | :---: | :---: | :--- |
| Gravitational acceleration | $g$ | `9.81 m/s²` | Constant |
| Sea-level air density | $\rho$ | `1.225 kg/m³` | Constant |
| Dry mass (airframe + empty casing) | $m_{\text{dry}}$ | `0.055 kg` | Includes `0.0123 kg` empty C6 casing |
| Propellant mass | $m_{\text{prop}}$ | `0.0108 kg` | From RASP header (`0.0231 kg` loaded motor) |
| Wet liftoff mass | $m_{\text{wet}}$ | `0.0658 kg` | $m_{\text{dry}} + m_{\text{prop}}$ |
| Body tube diameter | $d$ | `0.025 m` | Circular frontal area $A = \pi(d/2)^2$ |
| Rocket drag coefficient | $C_d$ | `0.75` | Assumed constant (typical finned model rocket) |
| Parachute diameter | $d_{\text{chute}}$ | `0.30 m` | 12-inch Estes-style parachute |
| Parachute drag coefficient | $C_{d,\text{chute}}$ | `0.8` | Combined descent factor $\approx 0.0349\text{ kg/m}$ |
| Motor burn time | $t_{\text{burn}}$ | `1.860 s` | Estes C6 peak thrust `14.090 N` at `0.192 s` |

### Modeling Assumptions

- **1D vertical flight only** (no launch rod rail constraints, wind, drift, or pitch dynamics)
- **Constant $C_d$ and sea-level $\rho$** (no Mach-number or altitude density variation)
- **Linear propellant mass loss** from `t = 0` to `t_burn = 1.860 s`, clipped at `m_dry` afterward
- **Instantaneous apogee parachute opening** at $v < 0$ (no motor ejection delay charge or inflation transient)

---

## Simulink Model & Solver Setup

![Simulink Model Overview](simulink_model.jpg)

- **Solver:** `ode45` (`VariableStepAuto`), **Max step size** = `0.01 s`
- **Stop Time:** `120 s` (terminates automatically upon touchdown via `Stop Simulation`)
- **Why `Max step size = 0.01 s` matters:** At Simulink's default automatic step size, `ode45` stepped past the narrow `14.090 N` ignition thrust peak near `t = 0.192 s`, under-reporting peak acceleration (`~160 m/s²` instead of `>200 m/s²`). Capping the step size at `0.01 s` resolves the true thrust spike cleanly.

---

## How to Run

1. Open and run **`rocket_params.m`** in MATLAB to load all constants and Estes C6 thrust data into the Workspace.
2. Open and run **`rocket_1D.slx`** in Simulink. Logged signals (`h_log`, `v_log`, `a_log`) are exported to the Workspace inside `out`.
3. Run **`plotflight.m`** (do not clear the Workspace first) to print the flight summary and regenerate `rocket_full_flight.png` and `rocket_launch_zoom.png`.

---

## Results Summary

| Metric | Result (d_chute = 0.30 m) |
| :--- | :--- |
| **Apogee (h_max)** | 302.92 m at t = 7.36 s |
| **Peak Velocity (v_max)** | 97.64 m/s (351.5 km/h) at t = 1.84 s |
| **Peak Acceleration (a_max)** | 201.47 m/s² (20.5 G) at t = 0.19 s |
| **Peak Deceleration (a_min)** | -48.13 m/s² |
| **Touchdown Speed** | -3.93 m/s (final h = -0.000 m) |
| **Total Flight Time** | 84.64 s |


- **Analytical check:** Simulated parachute terminal velocity agrees closely with the steady-state hand calculation $\sqrt{m_{\text{dry}} g / k_{\text{chute}}} \approx 3.93\text{ m/s}$.
- **Effect of aerodynamic drag:** Adding quadratic drag cuts peak altitude sharply compared to an earlier zero-drag vacuum test run (`~975 m` climbing near `t = 15 s` with `~128 m/s` peak speed).



## Planned Upgrades (`v1.1` & `v2.0`)

- [ ] **Parachute diameter trade study (`v1.1`):** Scripted MATLAB sweep across multiple canopy sizes to compare landing speed vs. total descent/drift time
- [ ] **OpenRocket validation:** Rebuild this airframe in OpenRocket and quantify `% error` on apogee and peak velocity
- [ ] **Estes C6-5 ejection delay:** Model a fixed delay charge instead of instantaneous deployment at $v < 0$
- [ ] **Higher-fidelity flight physics:** Altitude-varying air density (standard atmosphere) and CAD-derived mass/area from SolidWorks

---

## Data Source

Estes C6 thrust-vs-time curve and propellant mass specifications sourced from NAR RASP (`.eng`) motor data (e.g., ThrustCurve.org).
