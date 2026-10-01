function create_massive_mimo_model()
%CREATE_MASSIVE_MIMO_MODEL Programmatically creates a Simulink model for a
%simple Massive-MIMO-like chain with QPSK -> Precoding -> MIMO Fading -> AWGN -> Rx combining -> Demod -> BER
%
% Requirements: MATLAB R2025a, Communications Toolbox (for PSK Modulator blocks and MIMO Fading/AWGN blocks).
%
% Usage: run create_massive_mimo_model from the folder containing this file
% and the helper functions precoding_mrt.m and receiver_mrt.m

% Model and block names
model = 'massive_mimo_simulink';
new_system(model);
open_system(model);

% Short helper to add block with try/catch so user sees missing-block errors
function addblk(libpath, name, pos)
    try
        add_block(libpath, [model '/' name], 'Position', pos);
    catch ME
        warning('Could not add block "%s" from "%s". Error: %s', name, libpath, ME.message);
        % Add a placeholder Subsystem so model remains consistent
        add_block('simulink/Ports & Subsystems/Subsystem', [model '/' name], 'Position', pos);
    end
end

% Positions (x1 y1 x2 y2) for blocks
x = 30; y = 30; dx = 160; dy = 100;

% Add blocks (these library paths are standard when Communications Toolbox is installed)
addblk('comm/Random Integer Generator', 'RandomBits', [x y x+120 y+60]); x = x + dx;
addblk('comm/PSK Modulator Baseband', 'QPSKMod', [x y x+140 y+60]); x = x + dx;
% We will use Interpreted MATLAB Function blocks for precoding & receiver
addblk('simulink/User-Defined Functions/Interpreted MATLAB Function', 'Precoding_MRT', [x y x+160 y+80]); x = x + dx;
addblk('comm/MIMO Fading Channel', 'MIMO_Fading', [x y x+160 y+100]); x = x + dx;
addblk('comm/AWGN Channel', 'AWGN', [x y x+140 y+60]); x = x + dx;
addblk('simulink/User-Defined Functions/Interpreted MATLAB Function', 'Receiver_MRT', [x y x+160 y+80]); x = x + dx;
addblk('comm/PSK Demodulator Baseband', 'QPSKDemod', [x y x+140 y+60]); x = x + dx;
addblk('comm/Error Rate Calculation', 'BER', [x y x+150 y+80]);

% Add Scopes / displays
add_block('simulink/Sinks/Scope', [model '/Scope_BER'], 'Position', [x+180 y x+260 y+80]);

% Now set parameters for some blocks (if available)
try
    set_param([model '/RandomBits'], 'M', '4', 'SamplesPerFrame','256','OutputDataType','uint8');
catch; end
try
    set_param([model '/QPSKMod'], 'M','4','PhaseOffset','pi/4'); % QPSK with pi/4 offset
catch; end
try
    % Configure MIMO Fading Channel block: Use a simple flat Rayleigh setting
    set_param([model '/MIMO_Fading'], 'NumTransmitAntennas','4','NumReceiveAntennas','1', ...
        'PathGainsOutputPort','on','NormalizePathGains','on','SampleRate','1e6');
catch; end
try
    set_param([model '/AWGN'], 'SNR','20','SNRMode','Signal to noise ratio (dB)','InputSignalPower','1');
catch; end
try
    set_param([model '/QPSKDemod'], 'M','4','PhaseOffset','pi/4');
catch; end
try
    set_param([model '/BER'], 'ReceiveDelay','0');
catch; end

% Configure the Interpreted MATLAB Function blocks to call helper functions
% The block parameter is 'MATLABFcn' (function name string)
try
    set_param([model '/Precoding_MRT'], 'MATLABFcn', 'precoding_mrt', 'MaskDisplay','precoding');
catch; end
try
    set_param([model '/Receiver_MRT'], 'MATLABFcn', 'receiver_mrt', 'MaskDisplay','rxcomb');
catch; end

% Connect blocks with lines (best-effort; some library blocks may have different port names)
lines = {
    'RandomBits/1','QPSKMod/1';
    'QPSKMod/1','Precoding_MRT/1';
    'MIMO_Fading/2','Precoding_MRT/2';  % attempt to connect H path (path gains output) to precoder (if available)
    'Precoding_MRT/1','MIMO_Fading/1';
    'MIMO_Fading/1','AWGN/1';
    'AWGN/1','Receiver_MRT/1';
    'MIMO_Fading/2','Receiver_MRT/2';  % path gains output to receiver block (if available)
    'Receiver_MRT/1','QPSKDemod/1';
    'QPSKDemod/1','BER/1';
    'RandomBits/1','BER/2';
    'BER/1','Scope_BER/1'
};

for i=1:size(lines,1)
    try
        add_line(model, lines{i,1}, lines{i,2}, 'autorouting','on');
    catch
        % Try alternative splitting of port names or warn
        warning('Could not connect %s -> %s (block may have different ports in your MATLAB installation).', lines{i,1}, lines{i,2});
    end
end

% Save and open model
save_system(model);
open_system(model);

fprintf('Model "%s" created and saved as %s.slx in current folder.\n', model, model);
fprintf('Make sure the helper functions precoding_mrt.m and receiver_mrt.m are in the same folder or on MATLAB path.\n');
end
