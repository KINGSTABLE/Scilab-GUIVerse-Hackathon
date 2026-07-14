# VibroLab User Guide

## Launching

From the repository root, in the Scilab console:

```scilab
exec('src/VibroLab.sce', -1);
```

Requires Scilab 6.1+ (tested on 2024.0). The window opens with the default
custom system already simulated.

## The window at a glance

```
┌────────────────────────────────────────────────────────────────┐
│  Header: title + governing equation                            │
├───────────────┬────────────────────────────────────────────────┤
│ SCENARIO      │                                                │
│ EXCITATION    │           Time response  x(t)                  │
│               │                                                │
│ 5 sliders +   ├───────────────────────┬────────────────────────┤
│ edit boxes    │                       │                        │
│               │  Frequency response   │    Phase portrait      │
│ options,      │  |X/F| with markers   │    (v vs x)            │
│ analysis,     │                       │                        │
│ buttons       │                       │                        │
└───────────────┴────────────────────────────────────────────────┘
```

## Controls

| Control | Effect |
|---|---|
| **Scenario preset** (popup) | Loads m, c, k, F0, ω/ωₙ and the excitation type for a real-world example |
| **Excitation type** (popup) | Free vibration / Step force / Harmonic force / Impulse |
| **Mass m** [kg] | 0.1 – 20 |
| **Damping c** [N·s/m] | 0 – 60 |
| **Stiffness k** [N/m] | 5 – 2000 |
| **Force amplitude F0** [N] | 0 – 100 (ignored for free vibration) |
| **Forcing frequency ratio ω/ωₙ** | 0.05 – 3 (used by harmonic forcing) |
| **Show decay envelope** | Overlays ±x₀·e^(−ζωₙt) on under-damped free vibration |
| **Grid** | Toggles plot grids |
| **Simulate** | Forces a re-simulation (everything also updates automatically) |
| **Export CSV** | Writes `results/vibrolab_response.csv` and `results/vibrolab_frf.csv` |
| **Export PNG** | Writes `results/vibrolab_plots.png` |
| **Reset** | Returns to the default custom system |
| **About / Help** | Quick usage summary |

Each slider has a numeric edit box: type an exact value and press Enter.
Out-of-range values are clamped; non-numeric input is rejected.

## Reading the analysis panel

- **ωₙ, fₙ** — undamped natural frequency in rad/s and Hz: ωₙ = √(k/m).
- **ζ** — damping ratio c / 2√(km).
  - ζ < 1: **under-damped** — oscillatory decay
  - ζ = 1: **critically damped** — fastest non-oscillatory return
  - ζ > 1: **over-damped** — slow creep, no oscillation
- **|x|max** — largest displacement magnitude in the simulated window.
- **Settling time (2 %)** — last time the response leaves a ±2 % band of
  its peak.

## Five experiments to try

1. **Find resonance.** Excitation = *Harmonic*, damping c = 0.6. Slide
   ω/ωₙ from 0.3 up to 1.0 and watch the steady-state amplitude grow by an
   order of magnitude; the `x` marker climbs to the FRF peak (`o`).
2. **Tame it with damping.** Stay at ω/ωₙ = 1 and increase c. The FRF peak
   collapses — this is why shock absorbers exist.
3. **Damping regimes.** Excitation = *Free vibration*. With m = 1,
   k = 100, try c = 2 (rings), c = 20 (critical, since 2√(km) = 20) and
   c = 50 (creeps). Watch the phase portrait change from spiral to node.
4. **Static deflection.** Excitation = *Step force*. The response settles
   exactly at F0/k — verify with the analysis panel.
5. **Resonance below ωₙ.** Set ζ close to 0.6 and look at the FRF: the
   peak sits at ωr = ωn·√(1−2ζ²), *below* the natural frequency — a detail
   many students miss.

## Exported files

- `vibrolab_response.csv` — columns `time_s, displacement_m, velocity_m_s`
  (1200 rows)
- `vibrolab_frf.csv` — columns `frequency_rad_s, receptance_m_per_N`
  (600 rows)
- `vibrolab_plots.png` — snapshot of the three plots

## Troubleshooting

- **Window opens but plots stay empty** — your Scilab needs working OpenGL
  rendering; update graphics drivers, or on a remote/headless Linux box
  ensure GLX is available.
- **Sliders feel slow on old machines** — click the slider trough (page
  step) instead of dragging, or type values into the edit boxes.
