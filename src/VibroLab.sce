// =========================================================================
// VibroLab - Interactive Vibration & Resonance Virtual Laboratory
// =========================================================================
// A GUI application for the Scilab GUIVerse Hackathon (FOSSEE, IIT Bombay)
//
// Simulates a single-degree-of-freedom spring-mass-damper system
//
//        m*x'' + c*x' + k*x = F(t)
//
// and lets the user explore free vibration, step response, harmonic
// forcing and impulse response interactively, with live plots of the
// time response, the frequency response function (FRF) and the phase
// portrait.
//
// Run with:   exec('src/VibroLab.sce', -1);
//
// License: MIT (see LICENSE in the repository root)
// =========================================================================

mode(-1);
clearglobal VL;

// -------------------------------------------------------------------------
// 1. Load the physics engine (pure functions, unit-tested separately)
// -------------------------------------------------------------------------

vl_root = get_absolute_file_path('VibroLab.sce');
exec(vl_root + 'vibrolab_core.sci', -1);

// -------------------------------------------------------------------------
// 2. GUI construction
// -------------------------------------------------------------------------

function vl_build_gui()
    global VL;

    W = 1280; H = 760;
    f = figure('figure_name', 'VibroLab - Vibration & Resonance Virtual Lab', ...
               'position', [30 30 W H], ...
               'background', -2, ...
               'dockable', 'off', ...
               'infobar_visible', 'off', ...
               'toolbar_visible', 'off', ...
               'menubar_visible', 'off');
    VL.fig = f;
    // The axes auto-created with the figure carries the GL canvas;
    // reuse it as the time-response axes and add two more with newaxes.
    VL.ax.time = gca();

    PW = 330;                          // control panel width
    dark  = [0.13 0.17 0.23];
    panel = [0.92 0.94 0.97];
    accent = [0.10 0.45 0.80];

    // ---- Header banner -------------------------------------------------
    uicontrol(f, 'style', 'frame', 'position', [0 H-52 W 52], ...
              'backgroundcolor', dark);
    uicontrol(f, 'style', 'text', 'string', ...
              'VibroLab  |  Interactive Vibration & Resonance Virtual Laboratory', ...
              'position', [16 H-44 760 32], 'fontsize', 15, ...
              'fontweight', 'bold', 'backgroundcolor', dark, ...
              'foregroundcolor', [1 1 1], 'horizontalalignment', 'left');
    uicontrol(f, 'style', 'text', 'string', ...
              'm x'''' + c x'' + k x = F(t)', ...
              'position', [W-330 H-44 310 30], 'fontsize', 13, ...
              'backgroundcolor', dark, 'foregroundcolor', [0.6 0.85 1], ...
              'horizontalalignment', 'right');

    // ---- Control panel -------------------------------------------------
    uicontrol(f, 'style', 'frame', 'position', [0 0 PW H-52], ...
              'backgroundcolor', panel);

    y = H - 92;
    uicontrol(f, 'style', 'text', 'string', 'SCENARIO PRESET', ...
              'position', [16 y 200 20], 'fontsize', 11, 'fontweight', 'bold', ...
              'backgroundcolor', panel, 'foregroundcolor', accent, ...
              'horizontalalignment', 'left');
    y = y - 30;
    VL.h.preset = uicontrol(f, 'style', 'popupmenu', ...
              'string', 'Custom system|Car suspension (quarter model)|Building floor near resonance|Guitar string pluck (free)|Door closer (impulse)', ...
              'position', [16 y PW-32 26], 'fontsize', 11, ...
              'value', 1, 'callback', 'vl_on_preset()');

    y = y - 40;
    uicontrol(f, 'style', 'text', 'string', 'EXCITATION TYPE', ...
              'position', [16 y 200 20], 'fontsize', 11, 'fontweight', 'bold', ...
              'backgroundcolor', panel, 'foregroundcolor', accent, ...
              'horizontalalignment', 'left');
    y = y - 30;
    VL.h.excitation = uicontrol(f, 'style', 'popupmenu', ...
              'string', 'Free vibration (initial displacement)|Step force|Harmonic force  F0*sin(w*t)|Impulse (hammer hit)', ...
              'position', [16 y PW-32 26], 'fontsize', 11, ...
              'value', 3, 'callback', 'vl_on_change()');

    // ---- Sliders --------------------------------------------------------
    y = y - 40;
    uicontrol(f, 'style', 'text', 'string', 'SYSTEM PARAMETERS', ...
              'position', [16 y 220 20], 'fontsize', 11, 'fontweight', 'bold', ...
              'backgroundcolor', panel, 'foregroundcolor', accent, ...
              'horizontalalignment', 'left');

    labels = ['Mass  m  [kg]', 'Damping  c  [N.s/m]', 'Stiffness  k  [N/m]', ...
              'Force amplitude  F0  [N]', 'Forcing frequency ratio  w/wn'];
    mins   = [0.1,   0,    5,    0,   0.05];
    maxs   = [20,   60, 2000,  100,   3];
    vals   = [1.0,  0.6,  40,    5,   1.0];
    tags   = ['m', 'c', 'k', 'F0', 'r'];
    for i = 1:5
        y = y - 26;
        uicontrol(f, 'style', 'text', 'string', labels(i), ...
                  'position', [16 y 220 18], 'fontsize', 10, ...
                  'backgroundcolor', panel, 'horizontalalignment', 'left');
        VL.h.val(i) = uicontrol(f, 'style', 'edit', ...
                  'string', msprintf('%.2f', vals(i)), ...
                  'position', [PW-80 y-2 64 22], 'fontsize', 10, ...
                  'tag', 'edit_' + tags(i), 'callback', 'vl_on_edit(' + string(i) + ')');
        y = y - 24;
        VL.h.sl(i) = uicontrol(f, 'style', 'slider', ...
                  'min', mins(i), 'max', maxs(i), 'value', vals(i), ...
                  'position', [16 y PW-32 18], ...
                  'sliderstep', [(maxs(i)-mins(i))/200 (maxs(i)-mins(i))/20], ...
                  'tag', 'sl_' + tags(i), 'callback', 'vl_on_slider(' + string(i) + ')');
    end
    VL.mins = mins; VL.maxs = maxs;

    // ---- Display options -------------------------------------------------
    y = y - 36;
    uicontrol(f, 'style', 'text', 'string', 'DISPLAY OPTIONS', ...
              'position', [16 y 200 20], 'fontsize', 11, 'fontweight', 'bold', ...
              'backgroundcolor', panel, 'foregroundcolor', accent, ...
              'horizontalalignment', 'left');
    y = y - 26;
    VL.h.envelope = uicontrol(f, 'style', 'checkbox', ...
              'string', 'Show decay envelope', 'value', 1, ...
              'position', [16 y 180 20], 'fontsize', 10, ...
              'backgroundcolor', panel, 'callback', 'vl_on_change()');
    VL.h.grid = uicontrol(f, 'style', 'checkbox', ...
              'string', 'Grid', 'value', 1, ...
              'position', [210 y 100 20], 'fontsize', 10, ...
              'backgroundcolor', panel, 'callback', 'vl_on_change()');

    // ---- System summary ---------------------------------------------------
    y = y - 34;
    uicontrol(f, 'style', 'text', 'string', 'SYSTEM ANALYSIS', ...
              'position', [16 y 200 20], 'fontsize', 11, 'fontweight', 'bold', ...
              'backgroundcolor', panel, 'foregroundcolor', accent, ...
              'horizontalalignment', 'left');
    y = y - 102;
    VL.h.info = uicontrol(f, 'style', 'text', 'string', '...', ...
              'position', [16 y PW-32 98], 'fontsize', 10, ...
              'backgroundcolor', [1 1 1], 'horizontalalignment', 'left');

    // ---- Action buttons ----------------------------------------------------
    y = y - 38;
    uicontrol(f, 'style', 'pushbutton', 'string', 'Simulate', ...
              'position', [16 y 92 30], 'fontsize', 11, 'fontweight', 'bold', ...
              'backgroundcolor', accent, 'foregroundcolor', [1 1 1], ...
              'callback', 'vl_on_change()');
    uicontrol(f, 'style', 'pushbutton', 'string', 'Export CSV', ...
              'position', [116 y 92 30], 'fontsize', 11, ...
              'callback', 'vl_export_csv()');
    uicontrol(f, 'style', 'pushbutton', 'string', 'Export PNG', ...
              'position', [216 y 92 30], 'fontsize', 11, ...
              'callback', 'vl_export_png()');
    y = y - 34;
    uicontrol(f, 'style', 'pushbutton', 'string', 'Reset', ...
              'position', [16 y 92 30], 'fontsize', 11, ...
              'callback', 'vl_reset()');
    uicontrol(f, 'style', 'pushbutton', 'string', 'About / Help', ...
              'position', [116 y 192 30], 'fontsize', 11, ...
              'callback', 'vl_about()');

    // ---- Status bar (bottom of the plot area) ---------------------------------
    VL.h.status = uicontrol(f, 'style', 'text', 'string', 'Ready.', ...
              'position', [PW+16 4 W-PW-32 18], 'fontsize', 9, ...
              'backgroundcolor', [1 1 1], 'foregroundcolor', [0.3 0.3 0.3], ...
              'horizontalalignment', 'left');

    // ---- Plot axes -------------------------------------------------------------
    // axes_bounds are relative to the whole figure [x y w h], y from top
    px = PW / W;                        // panel width as fraction

    VL.ax.time.axes_bounds = [px 0.07 1-px 0.46];
    VL.ax.time.font_size = 2;

    VL.ax.frf = newaxes(f);
    VL.ax.frf.axes_bounds = [px 0.54 (1-px)/2 0.44];
    VL.ax.frf.font_size = 2;

    VL.ax.phase = newaxes(f);
    VL.ax.phase.axes_bounds = [px+(1-px)/2 0.54 (1-px)/2 0.44];
    VL.ax.phase.font_size = 2;
endfunction

// -------------------------------------------------------------------------
// 3. Parameter handling
// -------------------------------------------------------------------------

function p = vl_read_params()
    global VL;
    v = [];
    for i = 1:5
        v(i) = get(VL.h.sl(i), 'value');
    end
    p = struct();
    p.m  = v(1);
    p.c  = v(2);
    p.k  = v(3);
    p.F0 = v(4);
    [wn, zeta, wd] = vl_modal(p.m, p.c, p.k);
    p.wn = wn;
    p.wf = v(5) * wn;                  // forcing frequency from ratio
    p.excitation = get(VL.h.excitation, 'value');
    p.x0 = 0.1;                        // initial displacement for free vibration
    p.v0 = 0;
endfunction

function vl_on_slider(i)
    global VL;
    v = get(VL.h.sl(i), 'value');
    set(VL.h.val(i), 'string', msprintf('%.2f', v));
    vl_on_change();
endfunction

function vl_on_edit(i)
    global VL;
    v = strtod(get(VL.h.val(i), 'string'));
    if isnan(v) then
        v = get(VL.h.sl(i), 'value');   // reject non-numeric input
    end
    v = max(VL.mins(i), min(VL.maxs(i), v));
    set(VL.h.sl(i), 'value', v);
    set(VL.h.val(i), 'string', msprintf('%.2f', v));
    vl_on_change();
endfunction

function vl_on_preset()
    global VL;
    n = get(VL.h.preset, 'value');
    q = vl_preset(n);
    for i = 1:5
        v = max(VL.mins(i), min(VL.maxs(i), q(i)));
        set(VL.h.sl(i), 'value', v);
        set(VL.h.val(i), 'string', msprintf('%.2f', v));
    end
    set(VL.h.excitation, 'value', q(6));
    vl_on_change();
endfunction

function vl_reset()
    global VL;
    set(VL.h.preset, 'value', 1);
    vl_on_preset();
endfunction

// -------------------------------------------------------------------------
// 4. Simulation + plotting
// -------------------------------------------------------------------------

function vl_on_change()
    global VL;
    set(VL.h.status, 'string', 'Simulating...');
    p = vl_read_params();
    [wn, zeta, wd] = vl_modal(p.m, p.c, p.k);
    [t, x, v] = vl_simulate(p);
    [w, Hf] = vl_frf(p);
    [ts, xpk] = vl_metrics(t, x);
    VL.last = struct('t', t, 'x', x, 'v', v, 'w', w, 'H', Hf, 'p', p);

    if zeta < 1 then     cls = 'UNDER-damped (oscillatory)';
    elseif zeta == 1 then cls = 'CRITICALLY damped';
    else                 cls = 'OVER-damped (no oscillation)';
    end
    // Swing text controls render HTML, which is the reliable way to get
    // multi-line labels in a Scilab uicontrol
    info = '<html>' ...
         + msprintf('Natural freq &nbsp;wn = %.3f rad/s<br>', wn) ...
         + msprintf('&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;fn = %.3f Hz<br>', wn/(2*%pi)) ...
         + msprintf('Damping ratio &nbsp;zeta = %.4f<br>', zeta) ...
         + msprintf('Regime: <b>%s</b><br>', cls) ...
         + msprintf('Peak response &nbsp;|x|max = %.4f m<br>', xpk) ...
         + msprintf('Settling time (2%%) = %.2f s', ts) ...
         + '</html>';
    set(VL.h.info, 'string', info);

    drawlater();

    // ---- Time response ----
    sca(VL.ax.time);
    delete(VL.ax.time.children);
    plot2d(t, x, style = color(26, 115, 204));
    e = gce(); e.children.thickness = 2;
    if get(VL.h.envelope, 'value') == 1 & zeta < 1 & zeta > 0 ...
       & p.excitation == 1 then
        env = p.x0 * exp(-zeta * wn * t);
        plot2d(t, env, style = color(220, 60, 60));
        plot2d(t, -env, style = color(220, 60, 60));
    end
    if get(VL.h.grid, 'value') == 1 then xgrid(color(210,210,210)); end
    xtitle('Time response  x(t)', 'time  [s]', 'displacement  [m]');
    VL.ax.time.tight_limits = 'on';
    ymax = max(abs(x)) * 1.1 + %eps;
    VL.ax.time.data_bounds = [0 -ymax; t($) ymax];

    // ---- Frequency response ----
    sca(VL.ax.frf);
    delete(VL.ax.frf.children);
    plot2d(w / wn, Hf * 1000, style = color(26, 115, 204));
    e = gce(); e.children.thickness = 2;
    if zeta < 1/sqrt(2) then
        wr = wn * sqrt(1 - 2*zeta^2);   // resonance peak location
        Hr = 1 / sqrt((p.k - p.m*wr^2)^2 + (p.c*wr)^2);
        plot2d(wr/wn, Hr*1000, style = -3);
    end
    if p.excitation == 3 then
        // mark the current forcing frequency
        Hc = 1 / sqrt((p.k - p.m*p.wf^2)^2 + (p.c*p.wf)^2);
        plot2d(p.wf/wn, Hc*1000, style = -5);
    end
    if get(VL.h.grid, 'value') == 1 then xgrid(color(210,210,210)); end
    xtitle('Frequency response  |X/F|', ...
           'frequency ratio  w/wn   (o resonance, x forcing)', ...
           'receptance  [mm/N]');
    VL.ax.frf.tight_limits = 'on';
    VL.ax.frf.data_bounds = [0 0; 3 max(Hf)*1100];

    // ---- Phase portrait ----
    sca(VL.ax.phase);
    delete(VL.ax.phase.children);
    plot2d(x, v, style = color(46, 155, 97));
    e = gce(); e.children.thickness = 2;
    if get(VL.h.grid, 'value') == 1 then xgrid(color(210,210,210)); end
    xtitle('Phase portrait', 'displacement  [m]', 'velocity  [m/s]');
    VL.ax.phase.tight_limits = 'on';
    xm = max(abs(x)) * 1.15 + %eps;  vm = max(abs(v)) * 1.15 + %eps;
    VL.ax.phase.data_bounds = [-xm -vm; xm vm];

    drawnow();
    set(VL.h.status, 'string', msprintf( ...
        'Done. wn=%.2f rad/s, zeta=%.3f, %d samples.', wn, zeta, length(t)));
endfunction

// -------------------------------------------------------------------------
// 5. Export + about
// -------------------------------------------------------------------------

function vl_export_csv()
    global VL;
    if ~isfield(VL, 'last') then vl_on_change(); end
    d = 'results';
    if ~isdir(d) then mkdir(d); end
    fn = d + '/vibrolab_response.csv';
    M = [VL.last.t(:) VL.last.x(:) VL.last.v(:)];
    lines = ['time_s,displacement_m,velocity_m_s'; ...
             msprintf('%.6e,%.6e,%.6e\n', M)];
    mputl(lines, fn);
    fn2 = d + '/vibrolab_frf.csv';
    lines2 = ['frequency_rad_s,receptance_m_per_N'; ...
              msprintf('%.6e,%.6e\n', [VL.last.w(:) VL.last.H(:)])];
    mputl(lines2, fn2);
    set(VL.h.status, 'string', 'Exported: ' + fn + '  and  ' + fn2);
endfunction

function vl_export_png()
    global VL;
    d = 'results';
    if ~isdir(d) then mkdir(d); end
    fn = d + '/vibrolab_plots.png';
    xs2png(VL.fig.figure_id, fn);
    set(VL.h.status, 'string', 'Exported: ' + fn);
endfunction

function vl_about()
    msg = ['VibroLab - Vibration & Resonance Virtual Laboratory'; ...
           ''; ...
           'Simulates   m x'''' + c x'' + k x = F(t)'; ...
           ''; ...
           'HOW TO USE'; ...
           '1. Pick a scenario preset or set m, c, k with the sliders.'; ...
           '2. Choose an excitation: free, step, harmonic or impulse.'; ...
           '3. Watch the time response, frequency response and phase'; ...
           '   portrait update live.'; ...
           '4. Try the frequency ratio w/wn = 1 to hit resonance!'; ...
           ''; ...
           'Built for the Scilab GUIVerse Hackathon (FOSSEE, IIT Bombay).'];
    messagebox(msg, 'About VibroLab', 'info');
endfunction

// -------------------------------------------------------------------------
// 6. Launch
// -------------------------------------------------------------------------

vl_build_gui();
vl_on_change();
