// =========================================================================
// VibroLab core - physics engine (GUI-independent, unit-testable)
// =========================================================================
// Single-degree-of-freedom spring-mass-damper system:
//
//        m*x'' + c*x' + k*x = F(t)
//
// These functions are pure computation so they can be tested headlessly
// with scilab-cli (see tests/test_core.sce) and reused by the GUI layer.
// =========================================================================

function [wn, zeta, wd] = vl_modal(m, c, k)
    // Natural frequency, damping ratio and damped natural frequency
    wn   = sqrt(k / m);
    zeta = c / (2 * sqrt(k * m));
    if zeta < 1 then
        wd = wn * sqrt(1 - zeta^2);
    else
        wd = 0;
    end
endfunction

function F = vl_force(t, p)
    // Excitation force F(t) for the selected excitation type
    select p.excitation
    case 1 then                       // Free vibration
        F = 0;
    case 2 then                       // Step force
        F = p.F0;
    case 3 then                       // Harmonic force
        F = p.F0 * sin(p.wf * t);
    case 4 then                       // Impulse (short half-sine pulse)
        tp = 0.05 * (2 * %pi / p.wn); // pulse width: 5% of natural period
        if t <= tp then
            F = p.F0 * sin(%pi * t / tp);
        else
            F = 0;
        end
    end
endfunction

function xdot = vl_rhs(t, x, p)
    // State-space form: x(1) = displacement, x(2) = velocity
    F = vl_force(t, p);
    xdot = [x(2); (F - p.c * x(2) - p.k * x(1)) / p.m];
endfunction

function [t, x, v] = vl_simulate(p)
    // Integrate the equation of motion with Scilab's ODE solver
    [wn, zeta, wd] = vl_modal(p.m, p.c, p.k);
    p.wn = wn;
    Tn = 2 * %pi / wn;                // natural period
    T  = max(10 * Tn, 4 / max(zeta * wn, 0.05)); // long enough to settle
    T  = min(T, min(60 * Tn, 120));   // keep cycles readable on screen
    t  = linspace(0, T, 1200);
    if p.excitation == 1 then
        x0 = [p.x0; p.v0];
    else
        x0 = [0; 0];
    end
    deff('xd = f(t, x)', 'xd = vl_rhs(t, x, p)');
    sol = ode('stiff', x0, 0, t, f);
    x = sol(1, :);
    v = sol(2, :);
endfunction

function [w, H] = vl_frf(p)
    // Steady-state receptance |X/F0| of the forced system
    [wn, zeta, wd] = vl_modal(p.m, p.c, p.k);
    w = linspace(0.01 * wn, 3 * wn, 600);
    H = 1 ./ sqrt((p.k - p.m * w.^2).^2 + (p.c * w).^2);
endfunction

function [ts, xpk] = vl_metrics(t, x)
    // Peak amplitude and 2% settling time of the response
    xpk = max(abs(x));
    band = 0.02 * max(xpk, %eps);
    ts = t($);
    idx = find(abs(x) > band);
    if idx <> [] & idx($) < length(t) then
        ts = t(idx($));
    end
endfunction

function p = vl_preset(n)
    // Returns [m, c, k, F0, freq_ratio, excitation] for each scenario
    select n
    case 1 then  p = [1.0,  0.6, 40,  5,  1.0, 3]; // Custom / default
    case 2 then  p = [4.0,  9.0, 900, 40, 0.35, 2]; // Car suspension (scaled)
    case 3 then  p = [8.0,  1.2, 350, 25, 0.97, 3]; // Building near resonance
    case 4 then  p = [0.5,  0.05, 80,  3,  1.0, 1]; // Guitar string pluck
    case 5 then  p = [2.0, 18.0, 160, 10, 1.0, 4]; // Door closer (impulse)
    end
endfunction
