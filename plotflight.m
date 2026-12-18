clc; close all;

out = sim('rocket_1D');
t = out.h_log.Time(:);
h = out.h_log.Data(:);
v = out.v_log.Data(:);
a = out.a_log.Data(:);


[h_max, idx_apogee] = max(h);
t_apogee = t(idx_apogee);

[v_max, idx_vmax] = max(v);
t_vmax = t(idx_vmax);

[a_max, idx_amax] = max(a);
t_amax = t(idx_amax);
a_min  = min(a);

t_total     = t(end);
v_touchdown = v(end);
h_final     = h(end);


fprintf('\n===== ESTES C6 1D FLIGHT SUMMARY =====\n');
fprintf('Apogee:            %.2f m   at t = %.2f s\n', h_max, t_apogee);
fprintf('Peak Velocity:     %.2f m/s (%.1f km/h) at t = %.2f s\n', v_max, v_max * 3.6, t_vmax);
fprintf('Peak Acceleration: %.2f m/s^2 (%.1f G)  at t = %.2f s\n', a_max, a_max / 9.81, t_amax);
fprintf('Peak Decel:        %.2f m/s^2\n', a_min);
fprintf('Total Flight Time: %.2f s\n', t_total);
fprintf('Touchdown Speed:   %.2f m/s (final h = %.3f m)\n', v_touchdown, h_final);
fprintf('======================================\n\n');


if ~exist('t_burn', 'var')
    t_burn = 1.860;
end


fig1 = figure('Name', 'Full Flight Profile', 'Position', [100 100 850 680]);
tiledlayout(3, 1, 'TileSpacing', 'compact', 'Padding', 'compact');

nexttile;
plot(t, h, 'LineWidth', 1.8); hold on;
plot(t_apogee, h_max, 'o', 'MarkerSize', 6, ...
    'MarkerFaceColor', [0.85 0.33 0.10], 'Color', [0.85 0.33 0.10]);
legend('Altitude', sprintf('Apogee (%.1f m @ %.2f s)', h_max, t_apogee), ...
    'Location', 'northeast', 'AutoUpdate', 'off');
xline(t_apogee, '--', 'Color', [0.5 0.5 0.5]);
grid on; xlim([0, t_total]);
ylabel('Altitude h (m)');
title(sprintf('1D Model Rocket Full Flight Profile (Estes C6, Apogee = %.1f m)', h_max));

nexttile;
plot(t, v, 'LineWidth', 1.8, 'Color', [0.85 0.33 0.10]); hold on;
yline(0, '-', 'Color', [0.5 0.5 0.5], 'LineWidth', 0.8);
xline(t_apogee, '--', 'Color', [0.5 0.5 0.5]);
grid on; xlim([0, t_total]);
ylabel('Velocity v (m/s)');

nexttile;
plot(t, a, 'LineWidth', 1.8, 'Color', [0.49 0.18 0.56]); hold on;
yline(0, '-', 'Color', [0.5 0.5 0.5], 'LineWidth', 0.8);
xline(t_apogee, '--', 'Color', [0.5 0.5 0.5]);
grid on; xlim([0, t_total]);
xlabel('Time (s)');
ylabel('Acceleration a (m/s^2)');


fig2 = figure('Name', 'Launch & Ascent Zoom', 'Position', [150 130 850 680]);
tiledlayout(3, 1, 'TileSpacing', 'compact', 'Padding', 'compact');

t_zoom = min(t_total, 10);

nexttile;
plot(t, h, 'LineWidth', 1.8); hold on;
plot(t_apogee, h_max, 'o', 'MarkerSize', 6, ...
    'MarkerFaceColor', [0.85 0.33 0.10], 'Color', [0.85 0.33 0.10]);
xline(t_burn, ':', sprintf('Burnout (%.2f s)', t_burn), ...
    'Color', [0.5 0.5 0.5], 'LabelVerticalAlignment', 'bottom');
xline(t_apogee, '--', sprintf('Apogee (%.2f s)', t_apogee), ...
    'Color', [0.5 0.5 0.5], 'LabelVerticalAlignment', 'bottom');
grid on; xlim([0, t_zoom]);
ylabel('Altitude h (m)');
title('Launch, Burnout, Coast & Parachute Deployment (0 to 10 s)');

nexttile;
plot(t, v, 'LineWidth', 1.8, 'Color', [0.85 0.33 0.10]); hold on;
plot(t_vmax, v_max, 'o', 'MarkerSize', 6, ...
    'MarkerFaceColor', [0 0.45 0.74], 'Color', [0 0.45 0.74]);
legend('Velocity', sprintf('Max v (%.1f m/s)', v_max), ...
    'Location', 'northeast', 'AutoUpdate', 'off');
yline(0, '-', 'Color', [0.5 0.5 0.5], 'LineWidth', 0.8);
xline(t_burn, ':', 'Color', [0.5 0.5 0.5]);
xline(t_apogee, '--', 'Color', [0.5 0.5 0.5]);
grid on; xlim([0, t_zoom]);
ylabel('Velocity v (m/s)');

nexttile;
plot(t, a, 'LineWidth', 1.8, 'Color', [0.49 0.18 0.56]); hold on;
plot(t_amax, a_max, 'o', 'MarkerSize', 6, ...
    'MarkerFaceColor', [0.85 0.33 0.10], 'Color', [0.85 0.33 0.10]);
legend('Acceleration', sprintf('Peak a (%.1f m/s^2)', a_max), ...
    'Location', 'northeast', 'AutoUpdate', 'off');
yline(0, '-', 'Color', [0.5 0.5 0.5], 'LineWidth', 0.8);
xline(t_burn, ':', 'Color', [0.5 0.5 0.5]);
xline(t_apogee, '--', 'Color', [0.5 0.5 0.5]);
grid on; xlim([0, t_zoom]);
xlabel('Time (s)');
ylabel('Acceleration a (m/s^2)');


exportgraphics(fig1, 'rocket_full_flight.png', 'Resolution', 300);
exportgraphics(fig2, 'rocket_launch_zoom.png', 'Resolution', 300);