function w = gradient_beamformer(X, d, alpha, iters)
% GRADIENT_BEAMFORMER Batch gradient descent to solve Rxx w = p
% X: N x L, d: 1 x L desired, alpha: step size, iters: iterations
if nargin < 3; alpha = 1e-3; end
if nargin < 4; iters = 500; end
[N, L] = size(X);
Rxx = (X * X')/L;
p = (X * d.').' ; % N x 1
w = zeros(N,1);
for t=1:iters
    grad = Rxx * w - p;
    w = w - alpha * grad;
end
end
