# Problem Statement

**Project:** VibroLab — Interactive Vibration & Resonance Virtual Laboratory
**Hackathon theme:** Science & Engineering Simulators
**Secondary theme:** Interactive STEM Education

## 1. The problem

Mechanical vibration is a core topic in every mechanical, civil and
aerospace engineering curriculum, and resonance is one of its most
consequential phenomena: suspension design, machine foundations,
earthquake engineering and rotating machinery all hinge on it. Yet the
topic is notoriously hard to internalise, because the behaviour of the
single-degree-of-freedom oscillator

```
m·x'' + c·x' + k·x = F(t)
```

depends on the *interaction* of four quantities — mass, damping,
stiffness and forcing frequency — through derived parameters (natural
frequency ωₙ = √(k/m), damping ratio ζ = c / 2√(km)) that students cannot
easily "feel" from equations or static textbook figures.

Typical difficulties:

- Students can compute ζ but cannot predict whether a system will ring,
  creep or overshoot.
- The dramatic sensitivity of the response near ω/ωₙ = 1, and how damping
  tames it, is invisible in static plots.
- The connection between the *time domain* (decaying oscillation), the
  *frequency domain* (FRF peak) and the *state space* (spiralling phase
  portrait) is rarely shown simultaneously.

Static Scilab scripts can produce any one of these plots, but each new
question ("what if damping doubles?") means editing code and re-running —
a workflow that kills exploration.

## 2. The solution

VibroLab wraps a numerically accurate simulation of the SDOF oscillator
in a fully interactive Scilab GUI:

- Every physical parameter (m, c, k, F0, ω/ωₙ) is a **slider with a synced
  numeric edit box**; every change re-simulates and redraws immediately.
- Three views update **simultaneously**: time response, frequency response
  function with the resonance peak marked, and the phase portrait — so the
  student sees the same physics from three angles at once.
- A **live analysis panel** reports ωₙ, fₙ, ζ, the damping-regime
  classification, peak response and 2 % settling time.
- **Four excitation types** (free, step, harmonic, impulse) cover the
  standard curriculum cases.
- **Five real-world presets** (car suspension, building floor near
  resonance, guitar-string pluck, door closer) anchor the mathematics in
  everyday experience.
- **CSV/PNG export** lets students take the data into lab reports.

## 3. Who is it for?

- Undergraduate students studying mechanical vibrations, dynamics or
  control systems.
- Educators demonstrating resonance, damping regimes and frequency
  response live in a lecture.
- Practising engineers who want a quick "what-if" tool for SDOF
  approximations.

## 4. Why Scilab GUI?

The project deliberately exercises the breadth of Scilab's GUI toolkit —
sliders, edit boxes, popup menus, checkboxes, pushbuttons, frames, text
labels, message boxes and multiple programmatic axes with live redraw —
demonstrating that serious, polished scientific applications can be built
entirely with free and open-source Scilab.

## 5. Correctness

The physics core is isolated in a pure-function module and validated by
14 automated headless tests against closed-form results: the analytic
damped free-vibration solution, energy conservation, static deflection
under step load, and the analytic resonance-peak frequency
ωr = ωn·√(1 − 2ζ²).
