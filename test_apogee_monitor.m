function test_apogee_monitor()
%TEST_APOGEE_MONITOR Exercise the actual subsystem in a standalone harness.
%   Tests monitoring only. It does not run or validate the inherited dynamics.
folder = fileparts(mfilename('fullpath')); addpath(folder);
source = 'simpleTVCRocketModel';
if bdIsLoaded(source) && ~strcmpi(get_param(source,'FileName'),fullfile(folder,[source '.slx']))
    error('Apogee:OtherModelOpen','Close your other model copy first.');
end
load_system(fullfile(folder,[source '.slx']));
[~,name] = fileparts(tempname);
harness = ['apogee_test_' name];
new_system(harness);
cleanup = onCleanup(@() close_system(harness,0)); %#ok<NASGU>
add_block('simulink/Sources/From Workspace',[harness '/Input'], ...
    'VariableName','test_altitude','Interpolate','off', ...
    'OutputAfterFinalValue','Holding final value','SampleTime','0.01');
monitor = find_system(source,'SearchDepth',1,'BlockType','SubSystem', ...
    'Tag','ApogeeAnalysisMonitor');
if isempty(monitor)
    monitor = {[source '/Apogee Monitor']};
end
assert(numel(monitor)==1,'Expected one apogee monitor.');
add_block(monitor{1},[harness '/Monitor']);
add_block('simulink/Sinks/To Workspace',[harness '/Height'], ...
    'VariableName','height_result','SaveFormat','Timeseries');
add_block('simulink/Sinks/To Workspace',[harness '/Time'], ...
    'VariableName','time_result','SaveFormat','Timeseries');
add_line(harness,'Input/1','Monitor/1');
add_line(harness,'Monitor/1','Height/1');
add_line(harness,'Monitor/2','Time/1');
set_param(harness,'SolverType','Fixed-step','Solver','FixedStepDiscrete','FixedStep','0.01');
cases = {[0;3;7;7;2],[-5;-2;-3;-4;-5],[0;1;2;3;4],ones(5,1)};
for k = 1:numel(cases)
    h = cases{k}; t = (0:numel(h)-1).'*0.01;
    input = Simulink.SimulationInput(harness);
    input = input.setVariable('test_altitude',[t h]);
    input = input.setModelParameter('StopTime',num2str(t(end),'%.15g'), ...
        'ReturnWorkspaceOutputs','on');
    output = sim(input);
    expectedHeight = cummax(h);
    expectedTime = zeros(size(t)); previous = -inf; peakTime = 0;
    for j = 1:numel(t)
        if h(j) > previous, previous = h(j); peakTime = t(j); end
        expectedTime(j) = peakTime;
    end
    actualHeight = output.get('height_result'); actualTime = output.get('time_result');
    for j = 1:numel(t)
        [delta,idx] = min(abs(actualHeight.Time-t(j)));
        assert(delta<1e-10);
        assert(abs(actualHeight.Data(idx)-expectedHeight(j))<1e-10);
        assert(abs(actualTime.Data(idx)-expectedTime(j))<1e-10);
    end
end
fprintf('All four Simulink monitor cases passed.\n');
end
