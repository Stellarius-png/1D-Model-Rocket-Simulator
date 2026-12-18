clear; clc; close all;

g   = 9.81;       
rho = 1.225;

m_prop = 0.0108;   
m_dry  = 0.055;   
m_wet  = m_dry + m_prop; 

d  = 0.025;       
A  = pi * (d/2)^2; 
Cd = 0.75;

% Exact Estes C6 Thrust Curve Data
t_motor = [0.00, 0.031, 0.092, 0.139, 0.192, 0.209, 0.231, 0.248, ...
    0.292, 0.370, 0.475, 0.671, 0.702, 0.723, 0.850, 1.063, 1.211, ...
    1.242, 1.303, 1.468, 1.656, 1.821, 1.834, 1.847, 1.860];

T_motor = [0.000, 0.946, 4.826, 9.936, 14.090, 11.446, 7.381, 6.151, 5.489, ...
    4.921, 4.448, 4.258, 4.542, 4.164, 4.448, 4.353, 4.353, 4.069, 4.258, ... 
    4.353, 4.448, 4.448, 2.933, 1.325, 0.000];

t_burn = t_motor(end); 

figure;
plot(t_motor, T_motor, '-o', 'LineWidth', 2);
grid on;
xlabel('Time (s)');
ylabel('Thrust (N)');
title('Estes C6 Motor Thrust Curve');

d_chute   = 0.30;                     
Cd_chute  = 0.8;                       
A_chute   = pi * (d_chute/2)^2;        
k_descent = 0.5 * rho * (Cd * A + Cd_chute * A_chute);