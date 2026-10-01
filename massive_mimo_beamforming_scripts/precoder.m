function txSig = precoder(txSym, H)
% PRECODER simple wrapper used by interpreted block if needed
if isempty(H)
    H = ones(4,1);
end
w = conj(H(:,1));
w = w / norm(w);
txSig = w * txSym;
end
