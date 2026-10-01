clc;
clear;
close all;

% Number of samples
N = 200;

% Input signal
x = randn(1, N);

% Desired signal with noise
noise = 0.1 * randn(1, N);
d = x + noise;

% Sample autocorrelation matrix
R = (x' * x) / N;

% Cross-correlation vector
p = (x * d') / N;

% SMI weight calculation
w = pinv(R) * p;

% Filter output (dot product form)
y = (w.' .* x);

% Error signal
e = d - y;

% Plot error magnitude
figure;
plot(abs(e));
title('Error Magnitude using SMI');
xlabel('Samples');
ylabel('Error');
grid on;

% Plot desired vs output signal
figure;
plot(d, 'b');
hold on;
plot(y, 'r');
legend('Desired Signal', 'SMI Output');
title('Desired Signal vs SMI Output');
xlabel('Samples');
ylabel('Amplitude');
grid on;

