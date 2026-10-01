function rxSym = receiver_mrt(rxSig, pathGains)
% RECEIVER_MRT Simple receiver combining that complements precoding_mrt.
% Inputs:
%   rxSig     - received complex samples (1 x samples) or (Nr x samples)
%   pathGains - channel path gains (Nt x Nr) or (Nt x 1)
% Output:
%   rxSym     - combined received symbols (1 x samples)
%
% If pathGains available, use conjugate combining.

if nargin >=2 && ~isempty(pathGains)
    H = pathGains; % attempt to use path gains as the channel
else
    H = ones(size(rxSig,1),1); % fallback
end

% If rxSig is a row vector make column
if size(rxSig,1) > size(rxSig,2)
    % already column wise samples per column
else
    % transpose if needed so rxSig is Nr x samples
    if size(rxSig,1) == 1 && size(H,1) > 1
        rxSig = repmat(rxSig, size(H,1), 1);
    end
end

% Combining vector: conjugate of H (for single user)
w = conj(H);
w = w ./ sqrt(sum(abs(w).^2)); % normalize

% Combine: result is 1 x samples
rxSym = w' * rxSig;
end
