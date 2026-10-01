clc; clear; close all;

%% Parameters
N = 4;                % Number of antenna elements (1x4 ULA)
mu = 0.01;            % Step size
L = 2000;             % Number of samples
theta_s = 10*pi/180;  % Desired signal direction (10°)
theta_i = -30*pi/180; % Interferer direction (-30°)
SNR_dB = 20;          % Signal-to-noise ratio
plot_update_interval = 100;  % Update animation every N iterations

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

%% Initialize weights
w = zeros(N,1);

%% Beam pattern setup
theta_scan = -90:0.5:90;
figure('Color','w');
h = plot(theta_scan, zeros(size(theta_scan)), 'b', 'LineWidth', 1.5);
xlabel('Angle (degrees)');
ylabel('Normalized Gain (dB)');
title('Adaptive LMS Beamforming (1×4 ULA)');
axis([-90 90 -60 0]);
grid on;
hold on;

% Mark desired & interference directions
plot([theta_s*180/pi theta_s*180/pi], [-60 0], 'g--', 'LineWidth', 1.2);
plot([theta_i*180/pi theta_i*180/pi], [-60 0], 'r--', 'LineWidth', 1.2);
legend('Beam Pattern','Desired Signal (+10°)','Interferer (-30°)','Location','SouthEast');

%% Adaptive LMS loop
for n = 1:L
    x = a_s*s(n) + a_i*i(n) + noise(:,n);   % Received array vector
    y = w' * x;                             % Beamformer output
    e = s(n) - y;                           % Error
    w = w + mu * x * conj(e);               % LMS update

    % Update beam pattern every few iterations
    if mod(n, plot_update_interval) == 0
        AF = zeros(size(theta_scan));
        for k = 1:length(theta_scan)
            a_theta = exp(-1j*pi*(0:N-1)'*sin(theta_scan(k)*pi/180));
            AF(k) = abs(w' * a_theta);
        end
        set(h, 'YData', 20*log10(AF/max(AF)));
        title(sprintf('Adaptive LMS Beamforming (Iteration: %d)', n));
        drawnow;
    end
end

%% Final Beam Pattern
AF_final = zeros(size(theta_scan));
for k = 1:length(theta_scan)
    a_theta = exp(-1j*pi*(0:N-1)'*sin(theta_scan(k)*pi/180));
    AF_final(k) = abs(w' * a_theta);
end

figure;
plot(theta_scan, 20*log10(AF_final/max(AF_final)), 'b', 'LineWidth', 1.5);
xlabel('Angle (degrees)');
ylabel('Normalized Gain (dB)');
title('Final Converged LMS Beam Pattern (1×4 ULA)');
axis([-90 90 -60 0]); grid on;
hold on;
plot([theta_s*180/pi theta_s*180/pi], [-60 0], 'g--', 'LineWidth', 1.2);
plot([theta_i*180/pi theta_i*180/pi], [-60 0], 'r--', 'LineWidth', 1.2);
legend('Final Pattern','Desired (+10°)','Interferer (-30°)','Location','SouthEast');
