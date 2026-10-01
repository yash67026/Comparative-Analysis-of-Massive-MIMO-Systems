function txSig = precoding_mrt(txSym, pathGains)
% PRECODING_MRT Simple MRT precoding wrapper for Interpreted MATLAB Function
% Inputs:
%   txSym    - complex transmit symbol vector (K x 1) or (K x samples)
%   pathGains - optional channel path-gains (for the MIMO Fading block output)
% Output:
%   txSig    - precoded transmit vector (Nt x 1) or (Nt x samples)
%
% Note: This function is intentionally simple for compatibility with the
% Interpreted MATLAB Function block. The exact input shapes depend on how
% you wire blocks in Simulink.

% If pathGains provided, try to form H. If not, assume ideal steering or identity.
if nargin >= 2 && ~isempty(pathGains)
    H = pathGains; % attempt: MIMO Fading Channel 'PathGains' output
else
    % fallback: assume 4 transmit antennas and single receive, create identity-style H
    H = ones(4,1); 
end

% Ensure column vectors for symbol input: if vector of symbols per frame, preserve columns
% txSym may be scalar/1xN or Nx1, allow flexible handling
% For convenience we treat columns as snapshots and apply same weighting to each column
% Make H an Nt x K matrix. For single receive user, H is Nt x 1.
[nt, k] = size(H);
if size(txSym,1) ~= k
    % try transpose
    if size(txSym,2) == k
        txSym = txSym.';
    else
        % broadcast if scalar or mismatched
        txSym = repmat(txSym, k, 1);
    end
end

% MRT: W = conj(H) (for single user H is nt x 1)
W = conj(H);
% Normalize each column (or single column)
norms = sqrt(sum(abs(W).^2,1));
norms(norms==0) = 1;
W = W ./ norms;

% Compute txSig: nt x snapshots
txSig = W * txSym;
end
