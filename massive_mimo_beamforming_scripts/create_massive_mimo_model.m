function create_massive_mimo_model()
%CREATE_MASSIVE_MIMO_MODEL Build a Simulink model for Massive MIMO beamforming.
% This script programmatically creates a Simulink model named
% 'massive_mimo_beamforming' that wires QPSK -> DoA/Beamforming blocks -> MIMO
% Fading -> AWGN -> Receiver. The heavy-lifting algorithm functions are
% provided as interpreted MATLAB function files in the same folder.
%
% Usage:
% 1) Place this file and helper .m files in a folder on the MATLAB path.
% 2) Run create_massive_mimo_model from MATLAB. The script attempts to add
%    Communications Toolbox blocks; if a block is not available a Subsystem
%    placeholder is created and a warning is shown.
% 3) Open and run the created model 'massive_mimo_beamforming.slx'.
%
% Model features (template):
% - 1x4 ULA (Nt = 4) operating at 3.5 GHz (for parameterization only)
% - QPSK source, Interpreted MATLAB Function blocks calling:
%     doa_music, lpm_estimate, lms_beamformer, gradient_beamformer, smi_beamformer
% - MIMO Fading Channel (path gains output used as H), AWGN, PSK Demod, BER
%
% Note: The created Simulink model is a template. Depending on your toolboxes
% and library block names the script will add placeholders for manual edits.

model = 'massive_mimo_beamforming';
% If model already exists in memory, close without saving
if bdIsLoaded(model)
    close_system(model,0);
end
new_system(model);
open_system(model);

% helper to add block or placeholder
function addblk(lib, name, pos)
    try
        add_block(lib, [model '/' name], 'Position', pos);
    catch ME
        warning('Could not add block "%s" from "%s". Adding Subsystem placeholder. (%s)', name, lib, ME.message);
        add_block('simulink/Ports & Subsystems/Subsystem', [model '/' name], 'Position', pos);
    end
end

% positions
x = 30; y = 30; dx = 160; dy = 90;

% Blocks: Random Integer Generator -> QPSK Modulator -> Frame/Routing -> DoA & Beamformer chooser -> MIMO Fading -> AWGN -> Receiver combiner -> Demod -> BER
addblk('comm/Random Integer Generator', 'RandomBits', [x y x+120 y+60]); x = x + dx;
addblk('comm/PSK Modulator Baseband', 'QPSKMod', [x y x+140 y+60]); x = x + dx;
addblk('simulink/Signal Routing/Bus Creator', 'ToDoA_Bus', [x y x+120 y+60]); x = x + dx;
addblk('simulink/User-Defined Functions/Interpreted MATLAB Function', 'DoA_MUSIC', [x y x+160 y+80]); x = x + dx;
addblk('simulink/User-Defined Functions/Interpreted MATLAB Function', 'LPM_Est', [x y x+160 y+80]); x = x + dx;
addblk('simulink/User-Defined Functions/Interpreted MATLAB Function', 'Beamformer_Switch', [x y x+180 y+100]); x = x + dx;
addblk('comm/MIMO Fading Channel', 'MIMO_Fading', [x y x+180 y+100]); x = x + dx;
addblk('comm/AWGN Channel', 'AWGN', [x y x+140 y+60]); x = x + dx;
addblk('simulink/User-Defined Functions/Interpreted MATLAB Function', 'Receiver_Combiner', [x y x+180 y+100]); x = x + dx;
addblk('comm/PSK Demodulator Baseband', 'QPSKDemod', [x y x+140 y+60]); x = x + dx;
addblk('comm/Error Rate Calculation', 'BER', [x y x+150 y+80]); x = x + dx;
add_block('simulink/Sinks/Scope', [model '/Scope1'], 'Position', [x+180 y x+260 y+80]);

% Set some parameters (best-effort)
try; set_param([model '/RandomBits'], 'M', '4', 'SamplesPerFrame','256','OutputDataType','uint8'); end
try; set_param([model '/QPSKMod'], 'M','4','PhaseOffset','pi/4'); end
try; set_param([model '/MIMO_Fading'], 'NumTransmitAntennas','4','NumReceiveAntennas','1','PathGainsOutputPort','on','NormalizePathGains','on'); end
try; set_param([model '/AWGN'], 'SNR','10','SNRMode','Signal to noise ratio (dB)','InputSignalPower','1'); end
try; set_param([model '/QPSKDemod'], 'M','4','PhaseOffset','pi/4'); end
try; set_param([model '/BER'], 'ReceiveDelay','0'); end

% Configure Interpreted MATLAB Function blocks to call the helper .m files
try; set_param([model '/DoA_MUSIC'], 'MATLABFcn', 'doa_music'); catch; end
try; set_param([model '/LPM_Est'], 'MATLABFcn', 'lpm_estimate'); catch; end
try; set_param([model '/Receiver_Combiner'], 'MATLABFcn', 'receiver_combiner'); catch; end
% Beamformer switch block will call a wrapper that selects algorithm; set to 'beamformer_switch' if present
try; set_param([model '/Beamformer_Switch'], 'MATLABFcn', 'beamformer_switch'); catch; end

% Attempt to connect blocks; some library blocks have different port names so wrap in try
connections = {
    'RandomBits/1','QPSKMod/1';
    'QPSKMod/1','ToDoA_Bus/1';
    'ToDoA_Bus/1','DoA_MUSIC/1';
    'ToDoA_Bus/1','LPM_Est/1';
    'ToDoA_Bus/1','Beamformer_Switch/1';
    'Beamformer_Switch/1','MIMO_Fading/1';
    'MIMO_Fading/1','AWGN/1';
    'AWGN/1','Receiver_Combiner/1';
    'MIMO_Fading/2','Receiver_Combiner/2'; % path gains to combiner if available
    'Receiver_Combiner/1','QPSKDemod/1';
    'QPSKDemod/1','BER/1';
    'RandomBits/1','BER/2';
    'BER/1','Scope1/1'
};
for i=1:size(connections,1)
    try
        add_line(model, connections{i,1}, connections{i,2}, 'autorouting','on');
    catch
        warning('Failed to add line: %s -> %s. You may need to connect manually.', connections{i,1}, connections{i,2});
    end
end

% Save and open
save_system(model);
open_system(model);
fprintf('Created model %s.slx (template). Please open in Simulink and verify block ports/parameters.\n', model);
end
