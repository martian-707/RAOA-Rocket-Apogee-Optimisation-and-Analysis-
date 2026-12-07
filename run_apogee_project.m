function results = run_apogee_project(variantMode)
%RUN_APOGEE_PROJECT Run the inherited example and analyse its altitude log.
%   results = run_apogee_project(1) selects Simscape (default).
%   results = run_apogee_project(0) selects Aerospace Blockset.
%   Analysis extension by Mars Burke; original model by MathWorks.
if nargin < 1, variantMode = 1; end
validateattributes(variantMode, {'numeric'}, {'scalar','integer','>=',0,'<=',1});
projectFolder = fileparts(mfilename('fullpath'));
addpath(projectFolder);
model = 'simpleTVCRocketModel';
modelFile = fullfile(projectFolder, [model '.slx']);
if bdIsLoaded(model)
    loadedFile = get_param(model,'FileName');
    if ~strcmpi(loadedFile,modelFile)
        error('Apogee:OtherModelOpen', ...
            'Close your other simpleTVCRocketModel copy before running this project.');
    end
end
load_system(modelFile);
% The inherited PostLoadFcn selects mode 0. Override it after loading.
assignin('base','VSS_MODE',variantMode);
input = Simulink.SimulationInput(model);
input = input.setVariable('VSS_MODE',variantMode);
input = input.setModelParameter('ReturnWorkspaceOutputs','on');
open_system(model);
out = sim(input);
altitude = out.get('apogee_altitude');
metrics = out.get('apogee_metrics');
results = analyse_apogee(altitude);
monitorData = squeeze(metrics.Data);
if size(monitorData,2) ~= 2 && size(monitorData,1) == 2
    monitorData = monitorData.';
end
assert(size(monitorData,2) == 2, 'Unexpected peak-metrics dimensions.');
results.MonitorPeak_m = monitorData(end,1);
results.MonitorPeakTime_s = monitorData(end,2);
results.MonitorSampleTime_s = 0.01;
implementations = ["Aerospace Blockset","Simscape"];
results.Implementation = implementations(variantMode+1);
results.EndTime_s = double(altitude.Time(end));
outputFolder = fullfile(projectFolder,'results');
if ~isfolder(outputFolder), mkdir(outputFolder); end
time = double(altitude.Time(:));
height = double(altitude.Data(:));
writetable(table(time,height,'VariableNames',{'Time_s','Altitude_m'}), ...
    fullfile(outputFolder,'altitude.csv'));
summary = struct2table(results);
writetable(summary,fullfile(outputFolder,'summary.csv'));
save(fullfile(outputFolder,'simulation.mat'),'out','results');
f = figure('Name','Apogee analysis - Mars Burke','Color','w');
plot(time,height,'LineWidth',1.5); hold on; grid on;
plot(results.PeakTime_s,results.PeakAltitude_m,'o','MarkerSize',7,'LineWidth',1.5);
xlabel('Simulation time (s)'); ylabel('Model altitude Pz (m)');
title('Maximum recorded altitude in the inherited example');
legend('Altitude','Maximum recorded sample','Location','best');
exportgraphics(f,fullfile(outputFolder,'altitude.png'),'Resolution',150);
disp(summary);
fprintf('Results written to %s\n',outputFolder);
if ~results.DescentObserved
    warning('Apogee:UnconfirmedPeak', ...
        ['No lower altitude was recorded after the maximum. ', ...
        'This is the maximum of the available record, not confirmed apogee.']);
end
end
