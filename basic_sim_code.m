clear;
close all;
clc;

% Set parameters
Kp = 1;
simTime = 20;

% Load and run your Simulink model
model = 'Basic_Model'; 
load_system(model);
simOut = sim(model, 'StopTime', num2str(simTime));

% Extract data from both scopes
time = simOut.tout;
R_data = simOut.sineramp;
Y_data = simOut.Y_Output; 

% Create figure with two y-axes
figure;
yyaxis left; % Left y-axis for Y_output
plot(time, Y_data(:, 2), 'b-');
ylabel('System Output');

yyaxis right; % Right y-axis for Hz/R_data
plot(time, 120 + R_data(:, 2), 'r-');
ylabel('Hz (Reference Signal)');
ylim([115, 125]); % Adjust based on your expected range

% Common properties
xlabel('Time (s)');
%title('Proportional Control: System Output vs Reference Hz');
grid on;

% Add legend
legend('System Output Y(s)', 'Reference Hz Signal', 'Location', 'best');