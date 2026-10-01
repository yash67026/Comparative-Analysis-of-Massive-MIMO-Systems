function txOut = beamformer_switch(txSym, H, mode)
% BEAMFORMER_SWITCH Interprets mode string and runs chosen beamformer/precoder
% txSym : K x snapshots (K=1 in single-user template)
% H : channel path gains (Nt x Nr) or Nt x 1 for single user
% mode: string: 'MRT','LMS','SMI','GD' - selects algorithm
% Output txOut: Nt x snapshots precoded transmit signal

if nargin < 3; mode = 'MRT'; end
if isempty(H); Nt = 4; else Nt = size(H,1); end
% Default: single-user, so steering_vec = conj(H) if H given
if isempty(H)
    steering_vec = ones(Nt,1);
else
    steering_vec = conj(H(:,1));
end

switch upper(mode)
    case 'MRT'
        W = steering_vec / norm(steering_vec);
        txOut = W * txSym;
    case 'SMI'
        % Use smi_beamformer to compute weights
        % assume txSym is 1 x L and we can form snapshots X from txSym and H (simple template)
        Xsim = repmat(txSym, Nt, 1); % placeholder snapshots matrix
        w = smi_beamformer(Xsim, steering_vec);
        txOut = w * txSym;
    case 'LMS'
        Xsim = repmat(txSym, Nt, 1);
        d = txSym(1,:);
        [w, ~] = lms_beamformer(Xsim, d, 0.01);
        txOut = w * txSym;
    case 'GD'
        Xsim = repmat(txSym, Nt, 1);
        d = txSym(1,:);
        w = gradient_beamformer(Xsim, d, 1e-3, 200);
        txOut = w * txSym;
    otherwise
        W = steering_vec / norm(steering_vec);
        txOut = W * txSym;
end
end
