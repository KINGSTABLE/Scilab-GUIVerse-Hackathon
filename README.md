# VibroLab — Interactive Vibration & Resonance Virtual Laboratory

**A Scilab GUI application built for the Scilab GUIVerse Hackathon (FOSSEE, IIT Bombay)**

> Theme: **Science & Engineering Simulators** (with strong Interactive STEM Education crossover)

VibroLab turns the classic spring–mass–damper equation

```
m·x'' + c·x' + k·x = F(t)
```

into a live, hands-on virtual laboratory. Drag a slider and the time
response, frequency response and phase portrait all update instantly —
letting students *see* resonance, damping regimes and settling behaviour
instead of just reading formulas.

![Main window — harmonic forcing at resonance](screenshots/01_main_harmonic_resonance.png)

---

## Problem Statement

Vibration is one of the most important — and most misunderstood — topics in
engineering. Resonance failures (bridges, machine mounts, building floors)
happen because the interaction between mass, stiffness, damping and forcing
frequency is hard to build intuition for from static textbook plots.
Standard Scilab scripts can simulate these systems, but a static script
shows one answer to one question.

**VibroLab** solves this by wrapping a numerically accurate ODE simulation
in a fully interactive GUI: every parameter is a live control, every plot
reacts immediately, and real-world presets connect the mathematics to
things students already know (car suspensions, guitar strings, building
floors, door closers).

See [`docs/PROBLEM_STATEMENT.md`](docs/PROBLEM_STATEMENT.md) for the full
write-up.

---

## Features

- **Live simulation** — the equation of motion is integrated with Scilab's
  stiff ODE solver on every parameter change; no "run" button needed
  (though one is provided).
- **Four excitation types** — free vibration, step force, harmonic forcing
  `F0·sin(ωt)`, and an impulse (hammer-hit) pulse.
- **Three synchronized views**
  - *Time response* `x(t)` with optional exponential decay envelope
  - *Frequency response* |X/F| with the resonance peak marked (`o`) and the
    current forcing frequency marked (`x`)
  - *Phase portrait* (velocity vs. displacement)
- **Live system analysis** — natural frequency ωₙ / fₙ, damping ratio ζ,
  damping regime classification (under / critically / over-damped), peak
  response and 2 % settling time, recomputed on every change.
- **Five real-world scenario presets** — custom system, car suspension
  (quarter model), building floor near resonance, guitar-string pluck, and
  a door closer.
- **Data export** — one click writes the simulated response and FRF to CSV
  and snapshots the plots to PNG (`results/` folder).
- **Robust input handling** — sliders and numeric edit boxes are
  bidirectionally synced; non-numeric or out-of-range typed values are
  clamped/rejected safely.
- **Unit-tested physics core** — the simulation engine is a pure-function
  module verified against closed-form analytic solutions (14 automated
  checks).

## GUI Components Used

The hackathon rules require at least **three** distinct GUI components.
VibroLab uses **eight**:

| # | Component (`uicontrol` style) | Where |
|---|---|---|
| 1 | `slider` | m, c, k, F0, ω/ωₙ parameter controls |
| 2 | `edit` | numeric entry boxes synced with each slider |
| 3 | `popupmenu` | scenario presets, excitation type |
| 4 | `checkbox` | decay envelope toggle, grid toggle |
| 5 | `pushbutton` | Simulate, Export CSV, Export PNG, Reset, About/Help |
| 6 | `text` | headers, labels, live analysis panel (HTML), status bar |
| 7 | `frame` | header banner, control panel background |
| 8 | `messagebox` | About / Help dialog |

Plus three programmatically laid-out **graphics axes** (`newaxes`) with
live redraw via `drawlater`/`drawnow`.

---

## Screenshots

| Scenario | Screenshot |
|---|---|
| Harmonic forcing at resonance (ω/ωₙ = 1) — note the beat build-up and FRF peak | ![](screenshots/01_main_harmonic_resonance.png) |
| Car suspension quarter model — step response settling | ![](screenshots/02_preset_car_suspension_step.png) |
| Building floor driven near resonance | ![](screenshots/03_preset_building_near_resonance.png) |
| Guitar-string pluck — free vibration with decay envelope | ![](screenshots/04_preset_free_vibration_envelope.png) |
| Door closer — impulse response, heavily damped | ![](screenshots/05_preset_impulse_response.png) |
| CSV/PNG export confirmation in the status bar | ![](screenshots/06_export_status.png) |

## Demo Video

*(1 min 08 s)* — [`demo/demo_video.mp4`](demo/demo_video.mp4) — a screen
recording of the app in action: sweeping the forcing frequency into
resonance, taming the peak with damping, touring the scenario presets and
exporting results.

---

## Getting Started

### Requirements

- Scilab **6.1 or newer** (developed and tested on Scilab 2024.0)
- No external toolboxes needed — pure standard-library Scilab

### Run the app

From the repository root, in the Scilab console:

```scilab
exec('src/VibroLab.sce', -1);
```

The main window opens with the default custom system already simulated.

### Run the tests (headless)

```bash
scilab-cli -nb -f tests/test_core.sce
```

Expected output: `--- 14 passed, 0 failed ---`

---

## How to Use

1. **Pick a scenario preset** (or stay on *Custom system*).
2. **Choose an excitation type** — free vibration, step, harmonic or impulse.
3. **Drag the sliders** (or type exact values) for mass *m*, damping *c*,
   stiffness *k*, force amplitude *F0* and the forcing frequency ratio
   ω/ωₙ. All plots and the analysis panel update live.
4. **Chase resonance:** set the excitation to *Harmonic* and slide ω/ωₙ
   toward 1.0 with small damping — watch the amplitude blow up and the `x`
   marker climb the FRF peak.
5. **Export** your experiment with *Export CSV* / *Export PNG*
   (files land in `results/`).

Full walkthrough with the underlying theory:
[`docs/USER_GUIDE.md`](docs/USER_GUIDE.md)

---

## Repository Structure

```
├── src/
│   ├── VibroLab.sce        # GUI layer: window, controls, callbacks, plots
│   └── vibrolab_core.sci   # Physics engine: pure, unit-testable functions
├── tests/
│   └── test_core.sce       # 14 automated checks vs. analytic solutions
├── docs/
│   ├── PROBLEM_STATEMENT.md
│   └── USER_GUIDE.md
├── screenshots/            # GUI screenshots (all captured from the running app)
├── sample_outputs/         # Example CSV + PNG produced by the Export buttons
└── README.md
```

### Design notes

- **Separation of concerns** — `vibrolab_core.sci` contains only pure
  computation (modal analysis, forcing functions, ODE integration, FRF,
  metrics, presets). `VibroLab.sce` contains only GUI construction,
  callbacks and plotting. This makes the physics independently testable.
- **Correctness** — the ODE solution is validated against the closed-form
  damped free-vibration solution, energy conservation (undamped case),
  static deflection (step response) and the analytic resonance peak
  location `ωr = ωn·√(1−2ζ²)`.
- **Responsiveness** — plots are redrawn inside a
  `drawlater()`/`drawnow()` block to avoid flicker.

---

## Sample Outputs

`sample_outputs/` contains real files produced by the Export buttons for
the *Building floor near resonance* scenario:

- [`vibrolab_response.csv`](sample_outputs/vibrolab_response.csv) — time,
  displacement, velocity (1200 samples)
- [`vibrolab_frf.csv`](sample_outputs/vibrolab_frf.csv) — frequency vs.
  receptance (600 points)
- [`vibrolab_plots.png`](sample_outputs/vibrolab_plots.png) — plot snapshot

---

## License

Open source under the [MIT License](LICENSE) — in line with the
hackathon's policy that approved submissions are published as open-source
projects.

## Acknowledgements

- [FOSSEE](https://fossee.in), IIT Bombay — Scilab GUIVerse Hackathon organisers
- [Scilab](https://www.scilab.org) / [scilab.in](https://scilab.in)
- Spoken Tutorials on Scilab GUI programming (used as the learning
  starting point; all code here is original)
