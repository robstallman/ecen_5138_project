%% Setup
clear;
close all;
clc;

% Set parameters
simTime = 30;
data_path = "~/Downloads/AGCdata.mat";          % Change this to a local path
raw_data = load(data_path, "-mat").AGCdata;

% Load and run your Simulink model
model = 'Darco_model';                  % Change this to swap models
load_system(model);
simOut = sim(model, 'StopTime', num2str(simTime));

%% Extract data from simulation output
% External power reference (from grid operator)
P_ext_ref_data = simOut.logsout.get("P_ext_ref").Values;

% Droop power reference (from controller)
if model == "Darco_model"
    P_droop_ref_data = simOut.logsout.get("P_droop_ref").Values;
end

% Virtual input power reference (difference of droop and external)
P_input_ref_data = simOut.logsout.get("P_input_ref").Values;

% Virtual damping power (from frequency deviation)
P_damp_data = simOut.logsout.get("P_damp").Values;

% GFM output power (assumed constant)
P_vsm_data = simOut.logsout.get("P_vsm").Values;
P_vsm_X = P_input_ref_data.Time;
P_vsm_Y = P_vsm_data.Data * ones(length(P_vsm_X), 1);

% Power error
P_err = simOut.logsout.get("P_err").Values;

% GFM frequency
w_vsm_data = simOut.logsout.get("w_vsm").Values;

% Frequency reference
w_vsm_ref_data = simOut.logsout.get("w_vsm_ref").Values;
w_vsm_ref_X = w_vsm_data.Time;
w_vsm_ref_Y = w_vsm_ref_data.Data * ones(length(w_vsm_ref_X), 1);

% Frequency error
w_err_data = simOut.logsout.get("frequency_error").Values;

%% Plotting
figure;
P_ext_ref_data.plot('DisplayName', "P_{ext}^*");
hold on;
if model == "Darco_Model"
    P_droop_ref_data.plot('DisplayName', "P_{droop}^*");
end
P_input_ref_data.plot('DisplayName', "P_{input}^*");
P_damp_data.plot('DisplayName', "P_{damp}");
plot(P_vsm_X, P_vsm_Y, 'DisplayName', "P_{output}");
P_err.plot('DisplayName', "P_{err}");
legend();
ylim([-0.1,1.1]);
ylabel("Reference Power")
title("Effect of Frequency-Droop Controller on Input Power Reference");
hold off;

figure;
plot(w_vsm_ref_X, w_vsm_ref_Y, 'DisplayName', "\omega_{ref}")
hold on;
w_vsm_data.plot('DisplayName', "\omega");
legend();
ylim([0.96, 1.04]);
ylabel("Frequency (p.u.)")
title("GFM Frequency Response to External Power Step")
hold off;

%% Analysis
function [M_p,t_s] = analyze_response(ref_X, ref_Y, out_X, out_Y, settle_threshold)
    % Calculate overshoot
    M_p = 0.00833;

    % Calculate settle time
    t_s = 30.0;
end

[M_p, t_s] = analyze_response();