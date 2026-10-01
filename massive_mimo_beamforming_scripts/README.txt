massive_mimo_beamforming - package contents and instructions

Files in this archive:
- create_massive_mimo_model.m     : main MATLAB script that programmatically creates a Simulink model template (massive_mimo_beamforming.slx)
- doa_music.m                    : MUSIC DoA estimator (interpreted)
- lpm_estimate.m                 : placeholder LPM estimator (interpreted)
- lms_beamformer.m               : NLMS beamformer (interpreted)
- gradient_beamformer.m          : gradient descent beamformer (interpreted)
- smi_beamformer.m               : SMI/MVDR beamformer (interpreted)
- beamformer_switch.m            : wrapper to choose beamformer mode (interpreted)
- precoder.m                     : simple precoder wrapper
- receiver_combiner.m            : simple receiver combiner wrapper

How to use:
1) Extract all files into a folder accessible by MATLAB (e.g., C:\Users\you\Documents\MATLAB\massive_mimo).
2) Open MATLAB R2025a and change current folder to that location.
3) Run: create_massive_mimo_model
   This will create and open a Simulink model named 'massive_mimo_beamforming.slx' (template).
4) Open the Simulink model and verify block parameters and ports. Depending on your toolboxes the block library paths may differ; the template uses Communications Toolbox blocks where available.
5) Connect/adjust blocks as needed (e.g., set SamplesPerFrame, SNR, antenna counts). The interpreted MATLAB Function blocks call the helper .m files on the MATLAB path.
6) Run the Simulink model and observe Scope and BER blocks. For advanced experiments, replace the placeholder LPM with a full implementation and refine DoA/beamformer inputs.

Note: This archive contains a template that programmatically generates a Simulink model. Because .slx files are binary and MATLAB-specific, this approach ensures reproducibility across installations: running create_massive_mimo_model creates a model tailored to your MATLAB toolboxes.

If you prefer, I can extend the scripts to generate a more detailed model with GUI switches, runtime parameter tuning, and example preset scenarios (MUSIC+SMI, MUSIC+LMS, etc.).
