function w = smi_beamformer(X, steering_vec, delta)
% SMI_BEAMFORMER Sample Matrix Inversion MVDR weights with diagonal loading
% X: N x L, steering_vec: N x 1 look direction vector
if nargin < 3; delta = 1e-3; end
[N, L] = size(X);
Rxx = (X * X')/L;
Rxx = Rxx + delta * eye(N);
w = (Rxx \ steering_vec) / (steering_vec' * (Rxx \ steering_vec));
end
