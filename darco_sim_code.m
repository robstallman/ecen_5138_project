%% Setup
clear;
close all;
clc;

% Set parameters
simTime = 30;

% Load and run your Simulink model
model = 'Darco_model';
load_system(model);
simOut = sim(model, 'StopTime', num2str(simTime));

%% Extract data from simulation output
% External power reference (from grid operator)
P_ext_ref_data = simOut.logsout.get("P_ext_ref").Values;

% Droop power reference (from controller)
P_droop_ref_data = simOut.logsout.get("P_droop_ref").Values;

% Virtual input power reference (difference of droop and external)
P_input_ref_data = simOut.logsout.get("P_input_ref").Values;

% GFM frequency
w_vsm_data = simOut.logsout.get("w_vsm").Values;

% Frequency reference
w_vsm_ref_data = simOut.logsout.get("w_vsm_ref").Values;
w_vsm_ref_X = w_vsm_data.Time;
w_vsm_ref_Y = w_vsm_ref_data.Data * ones(length(w_vsm_ref_X), 1);

%% Plotting
figure;
P_ext_ref_data.plot();
hold on;
P_droop_ref_data.plot();
P_input_ref_data.plot();
legend("P_{ext}^*", "P_{droop}^*", "P_{input}^*");
ylabel("Reference Power")
title("Effect of Frequency-Droop Controller on Input Power Reference");
hold off;

figure;
plot(w_vsm_ref_X, w_vsm_ref_Y, "LineWidth", 1.5)
hold on;
w_vsm_data.plot();
legend("\omega_{ref}", "\omega");
ylabel("Frequency (p.u.)")
title("GFM Frequency Response to External Power Step")
hold off;
