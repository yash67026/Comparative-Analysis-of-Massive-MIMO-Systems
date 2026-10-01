function [w_out, y] = lms_beamformer(X, d, mu)
% LMS_BEAMFORMER Normalized LMS applied to snapshots
% X: N x L snapshot matrix (N antennas), d: desired signal (1 x L)
% mu: step size scalar
if nargin < 3; mu = 0.01; end
[N, L] = size(X);
w = zeros(N,1);
y = zeros(1,L);
for n=1:L
    x = X(:,n);
    y_n = w' * x;
    e = d(n) - y_n;
    w = w + mu * (x * conj(e)) / (x'*x + 1e-9);
    y(n) = y_n;
end
w_out = w;
end
