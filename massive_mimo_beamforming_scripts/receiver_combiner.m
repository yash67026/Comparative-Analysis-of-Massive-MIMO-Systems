function rxSym = receiver_combiner(rxSig, H)
% RECEIVER_COMBINER Combine received vector using conjugate of H (MRT combiner)
if isempty(H)
    H = ones(size(rxSig,1),1);
end
w = conj(H(:,1));
w = w / norm(w);
% If rxSig is Nr x samples and Nr==1 this is simple pass-through
rxSym = w' * rxSig;
end
