clc; clear; close all;

% ----- Parameters -----
N = 4;                  % Number of antenna elements
lambda = 1;             % Wavelength
d = lambda/2;           % Element spacing
theta_d = 10;           % Desired signal direction (degrees)
theta_i = -30;          % Interferer direction (degrees)
mu = 0.05;              % LMS step size
num_iter = 150;         % Number of iterations
SNR_dB = 20;            % SNR of desired signal
INR_dB = 30;            % Interference level

% ----- Derived values -----
theta_scan = -90:0.5:90;
k = 2*pi/lambda;
a_d = exp(1j*k*d*(0:N-1)'*sind(theta_d));  % Desired steering vector
a_i = exp(1j*k*d*(0:N-1)'*sind(theta_i));  % Interferer steering vector

% Signals
num_samples = 200;
s = sqrt(10^(SNR_dB/10)) * exp(1j*2*pi*rand(1, num_samples));  % desired signal
i = sqrt(10^(INR_dB/10)) * exp(1j*2*pi*rand(1, num_samples)); % interference
n = (randn(N, num_samples) + 1j*randn(N, num_samples))/sqrt(2); % noise

x = a_d*s + a_i*i + n;  % received array signal

% ----- LMS Initialization -----
w = ones(N,1)/N;    % initial weights
y = zeros(1, num_samples);
e = zeros(1, num_samples);

% ----- Prepare figure -----
figure('Color','k');
ax = axes('Color','k');
hold on; grid on;
ax.XColor = 'w'; ax.YColor = 'w';
xlabel('Angle (degrees)','Color','w');
ylabel('Normalized Gain (dB)','Color','w');
title('Real-Time LMS Beam Adaptation (1×4 ULA)','Color','w');

% ----- Adaptive Process -----
for n_idx = 1:num_iter
    % Pick one sample at a time (cyclically)
    idx = mod(n_idx-1, num_samples) + 1;
    y(idx) = w' * x(:,idx);             % array output
    e(idx) = s(idx) - y(idx);           % error signal
    w = w + mu * x(:,idx) * conj(e(idx)); % LMS weight update

    % Compute beam pattern every few iterations
    if mod(n_idx, 5) == 0
        AF = zeros(size(theta_scan));
        for th = 1:length(theta_scan)
            a_theta = exp(1j*k*d*(0:N-1)'*sind(theta_scan(th)));
            AF(th) = abs(w' * a_theta);
        end
        AF = AF / max(AF);  % normalize
        plot(theta_scan, 20*log10(AF+eps), 'b', 'LineWidth', 1.5);
        ylim([-60 0]); xlim([-90 90]);
        plot([theta_d theta_d], [-60 0], 'g--', 'LineWidth', 1.5);
        plot([theta_i theta_i], [-60 0], 'r--', 'LineWidth', 1.5);
        legend('Beam Pattern','Desired (+10°)','Interferer (-30°)', ...
               'TextColor','w','Location','southoutside','Orientation','horizontal');
        pause(0.05); % animation speed
    end
end

% ----- Final Pattern -----
AF_final = zeros(size(theta_scan));
for th = 1:length(theta_scan)
    a_theta = exp(1j*k*d*(0:N-1)'*sind(theta_scan(th)));
    AF_final(th) = abs(w' * a_theta);
end
AF_final = AF_final / max(AF_final);

figure('Color','k');
plot(theta_scan, 20*log10(AF_final+eps), 'b', 'LineWidth', 2);
hold on; grid on;
plot([theta_d theta_d], [-60 0], 'g--', 'LineWidth', 1.5);
plot([theta_i theta_i], [-60 0], 'r--', 'LineWidth', 1.5);
xlabel('Angle (degrees)','Color','w');
ylabel('Normalized Gain (dB)','Color','w');
title('Final Converged LMS Beam Pattern (1×4 ULA)','Color','w');
legend('Final Pattern','Desired (+10°)','Interferer (-30°)', ...
       'TextColor','w','Location','southoutside','Orientation','horizontal');
ylim([-60 0]); xlim([-90 90]);
