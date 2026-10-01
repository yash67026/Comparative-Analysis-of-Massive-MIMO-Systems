clc; clear; close all;

%% Parameters
N = 4;                % Number of antenna elements (1x4 ULA)
mu = 0.01;            % Step size (learning rate)
L = 2000;             % Number of samples
theta_s = 10*pi/180;  % Desired signal direction (10°)
theta_i = -30*pi/180; % Interferer direction (-30°)
SNR_dB = 20;          % Signal-to-noise ratio

%% Steering vector function (half-wavelength spacing)
a = @(N,theta) exp(-1j*pi*(0:N-1)'*sin(theta));

a_s = a(N,theta_s);   % Steering vector for desired signal
a_i = a(N,theta_i);   % Steering vector for interferer

%% Generate baseband signals
s = (randn(L,1) + 1j*randn(L,1)) / sqrt(2);  % Desired signal
i = (randn(L,1) + 1j*randn(L,1)) / sqrt(2);  % Interfering signal

%% Noise generation
noise_var = 10^(-SNR_dB/10);
noise = sqrt(noise_var/2) * (randn(N,L) + 1j*randn(N,L));

%% Initialize weights and storage
w = zeros(N,1);
w_hist = zeros(N,L);  % To track weight convergence

%% Adaptive LMS loop
for n = 1:L
    x = a_s*s(n) + a_i*i(n) + noise(:,n);   % Received array signal
    y = w' * x;                             % Beamformer output
    e = s(n) - y;                           % Error (difference)
    w = w + mu * x * conj(e);               % LMS update rule
    w_hist(:,n) = w;                        % Store weights
end

%% Plot 1: Weight magnitude convergence
figure;
plot(abs(w_hist.'), 'LineWidth', 1.2);
xlabel('Iteration (n)');
ylabel('|w_i(n)|');
title('LMS Weight Magnitude Convergence (1×4 ULA)');
legend('w_1','w_2','w_3','w_4');
grid on;

%% Beam pattern evaluation
theta_scan = -90:0.5:90;
AF = zeros(size(theta_scan));
for k = 1:length(theta_scan)
    a_theta = exp(-1j*pi*(0:N-1)'*sin(theta_scan(k)*pi/180));
    AF(k) = abs(w' * a_theta);
end

%% Plot 2: Normalized Beam Pattern
figure;
plot(theta_scan, 20*log10(AF/max(AF)), 'b', 'LineWidth', 1.5);
xlabel('Angle (degrees)');
ylabel('Normalized Gain (dB)');
title('LMS Adaptive Beam Pattern (1×4 ULA)');
axis([-90 90 -60 0]); grid on;
