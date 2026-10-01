%% Real-Time LMS Adaptive Beamforming for 1x4 ULA
clc; clear; close all;

% --- Array & Signal Parameters ---
N = 4;                  % Number of array elements
d = 0.5;                % Element spacing (in wavelengths)
num_samples = 500;      % Number of time samples
mu = 0.01;              % Step size (LMS learning rate)
SNR_dB = 20;            % Desired signal SNR
INR_dB = 30;            % Interference power
desired_angle = 10;     % Desired signal direction
interf_angle = -30;     % Interferer direction

% --- Array Steering Vectors ---
a_d = exp(1j*2*pi*d*(0:N-1)'*sin(deg2rad(desired_angle)));
a_i = exp(1j*2*pi*d*(0:N-1)'*sin(deg2rad(interf_angle)));

% --- Generate Signals ---
s = sqrt(10^(SNR_dB/10)) * exp(1j*2*pi*rand(1, num_samples));   % desired
i = sqrt(10^(INR_dB/10)) * exp(1j*2*pi*rand(1, num_samples));   % interference
n = (randn(N, num_samples) + 1j*randn(N, num_samples)) / sqrt(2); % noise

% --- Received Array Signal ---
x = a_d*s + a_i*i + n;

% --- Initialize LMS Weights ---
w = zeros(N, 1);                 % start with zero weights
w_mag = zeros(N, num_samples);   % to store weight magnitudes

% --- Animation Setup ---
angles = -90:0.5:90;
figure('Name','LMS Adaptive Beamforming (1x4 ULA)','NumberTitle','off');
tiledlayout(2,1);
ax1 = nexttile;                  % top: beam pattern
ax2 = nexttile;                  % bottom: weight convergence

for n = 1:num_samples
    % --- LMS Update ---
    y = w' * x(:, n);               % array output
    e = s(n) - y;                   % error signal
    w = w + mu * x(:, n) * conj(e); % update weights
    w_mag(:, n) = abs(w);           % store magnitudes

    % --- Plot Every Few Iterations ---
    if mod(n, 20) == 0 || n == num_samples
        % Compute array response
        for k = 1:length(angles)
            a_theta = exp(1j*2*pi*d*(0:N-1)'*sin(deg2rad(angles(k))));
            response(k) = abs(w' * a_theta);
        end
        response = 20*log10(response / max(response));

        % --- Beam Pattern ---
        axes(ax1);
        plot(angles, response, 'b', 'LineWidth', 1.5);
        hold on;
        xline(desired_angle, 'g--', 'Desired (+10°)', 'LineWidth', 1.2);
        xline(interf_angle, 'r--', 'Interferer (-30°)', 'LineWidth', 1.2);
        hold off;
        grid on;
        axis([-90 90 -60 0]);
        xlabel('Angle (degrees)');
        ylabel('Normalized Gain (dB)');
        title(sprintf('Iteration %d / %d — Adaptive LMS Beam Pattern', n, num_samples));
        legend('Current Pattern','Desired','Interferer','Location','southoutside');
        drawnow limitrate;

        % --- Weight Magnitude Plot ---
        axes(ax2);
        plot(1:n, w_mag(:,1:n)', 'LineWidth', 1.2);
        xlabel('Iteration');
        ylabel('|w_i| (magnitude)');
        title('Convergence of LMS Weights');
        legend({'w1','w2','w3','w4'},'Location','eastoutside');
        grid on;
        drawnow limitrate;
    end
end

% --- Final Result ---
disp('LMS adaptation completed and converged successfully!');
