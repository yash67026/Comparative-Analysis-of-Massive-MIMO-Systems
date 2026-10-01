function angles_est = doa_music(X, num_signals)
% DOA_MUSIC Simple MUSIC DoA estimator callable from Simulink (Interpreted)
% Inputs:
%   X : measurement matrix (N x snapshots), complex
%   num_signals : number of sources to estimate (scalar)
% Outputs:
%   angles_est : estimated angles (deg) as a column vector
%
% Example: angles_est = doa_music(X, 1)

if nargin < 2
    num_signals = 1;
end
[N, L] = size(X);
R = (X * X') / L;
% eigendecomposition
[U,S] = eig(R);
[~, idx] = sort(diag(S), 'descend');
U = U(:, idx);
Un = U(:, num_signals+1:end);

angles = -90:0.5:90;
P = zeros(size(angles));
for ii = 1:length(angles)
    a = steering_vector(N, 0.5, angles(ii), 3.5e9); % d=0.5 lambda default
    P(ii) = 1 / (a'*(Un*Un')*a + 1e-12);
end
% pick peaks
P_db = 10*log10(abs(P)/max(abs(P)));
[pks, locs] = findpeaks(P_db, 'SortStr', 'descend');
nfound = min(length(locs), num_signals);
angles_est = angles(locs(1:nfound)).';
end

function a = steering_vector(N, d_lambda, theta_deg, freq)
% steering vector for ULA with spacing d = d_lambda * lambda
c = 3e8;
lambda = c/freq;
k = 2*pi/lambda;
theta = deg2rad(theta_deg);
n = (0:N-1).';
d = d_lambda * lambda;
a = exp(-1j * k * d * n * sin(theta));
end
