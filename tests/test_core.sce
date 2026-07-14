// =========================================================================
// VibroLab - headless unit tests for the physics engine
// Run with:  scilab-cli -nb -f tests/test_core.sce
// =========================================================================

mode(-1);
root = get_absolute_file_path('test_core.sce');
exec(root + '../src/vibrolab_core.sci', -1);

npass = 0; nfail = 0;

function check(name, cond)
    global npass nfail
    if cond then
        npass = npass + 1;
        mprintf('  PASS  %s\n', name);
    else
        nfail = nfail + 1;
        mprintf('  FAIL  %s\n', name);
    end
endfunction
global npass nfail

mprintf('--- VibroLab core tests ---\n');

// 1. Modal parameters: m=1, k=100 -> wn=10 rad/s; c=2 -> zeta=0.1
[wn, zeta, wd] = vl_modal(1, 2, 100);
check('natural frequency wn = 10 rad/s', abs(wn - 10) < 1e-12);
check('damping ratio zeta = 0.1', abs(zeta - 0.1) < 1e-12);
check('damped frequency wd = wn*sqrt(1-zeta^2)', ...
      abs(wd - 10*sqrt(1-0.01)) < 1e-12);

// 2. Critical damping: c = 2*sqrt(k*m) -> zeta = 1, wd = 0
[wn, zeta, wd] = vl_modal(4, 2*sqrt(4*100), 100);
check('critical damping gives zeta = 1', abs(zeta - 1) < 1e-12);
check('critical damping gives wd = 0', wd == 0);

// 3. Free vibration conserves energy when c = 0
p = struct('m', 1, 'c', 0, 'k', 100, 'F0', 0, 'wf', 0, ...
           'excitation', 1, 'x0', 0.1, 'v0', 0, 'wn', 10);
[t, x, v] = vl_simulate(p);
E = 0.5*p.k*x.^2 + 0.5*p.m*v.^2;
check('undamped free vibration conserves energy (<0.5% drift)', ...
      max(abs(E - E(1))) / E(1) < 0.005);
check('undamped amplitude stays at x0', abs(max(abs(x)) - 0.1) < 0.002);

// 4. Damped free vibration matches the analytic solution
p.c = 2;                                  // zeta = 0.1
[t, x, v] = vl_simulate(p);
[wn, zeta, wd] = vl_modal(p.m, p.c, p.k);
xa = p.x0 * exp(-zeta*wn*t) .* (cos(wd*t) + zeta*wn/wd*sin(wd*t));
check('damped response matches analytic solution (<1e-3)', ...
      max(abs(x - xa)) < 1e-3);

// 5. Step response settles at the static deflection F0/k
p2 = struct('m', 1, 'c', 8, 'k', 100, 'F0', 20, 'wf', 0, ...
            'excitation', 2, 'x0', 0, 'v0', 0, 'wn', 10);
[t, x, v] = vl_simulate(p2);
check('step response settles at F0/k = 0.2 m', abs(x($) - 0.2) < 1e-3);

// 6. FRF peak sits at the resonance frequency wn*sqrt(1-2*zeta^2)
p3 = struct('m', 1, 'c', 2, 'k', 100, 'F0', 1, 'wf', 10, ...
            'excitation', 3, 'x0', 0, 'v0', 0, 'wn', 10);
[w, H] = vl_frf(p3);
[Hm, im] = max(H);
wr = 10 * sqrt(1 - 2*0.1^2);
check('FRF peak at resonance frequency (<1% error)', ...
      abs(w(im) - wr) / wr < 0.01);
check('FRF at w->0 tends to 1/k', abs(H(1) - 1/100) / (1/100) < 0.01);

// 7. Metrics: peak of a known signal
tt = linspace(0, 10, 1000);
xx = exp(-tt) .* sin(5*tt);
[ts, xpk] = vl_metrics(tt, xx);
check('peak amplitude detected correctly', abs(xpk - max(abs(xx))) < 1e-12);
check('settling time is positive and below t_end', ts > 0 & ts <= 10);

// 8. All presets return valid, in-range parameter sets
ok = %t;
for n = 1:5
    q = vl_preset(n);
    ok = ok & (length(q) == 6) & (q(1) > 0) & (q(2) >= 0) & (q(3) > 0) ...
            & (q(6) >= 1) & (q(6) <= 4);
end
check('all 5 presets are valid', ok);

mprintf('--- %d passed, %d failed ---\n', npass, nfail);
if nfail > 0 then
    error('Test failures detected.');
end
quit
