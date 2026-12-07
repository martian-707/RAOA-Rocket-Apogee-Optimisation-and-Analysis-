function result = analyse_apogee(altitude)
%ANALYSE_APOGEE Find the earliest maximum sample and check for later descent.
%   No interpolation, extrapolation or prediction of future altitude is used.
%   Input is a scalar timeseries containing model altitude in metres.
if ~isa(altitude,'timeseries')
    error('Apogee:InputType','Expected a scalar altitude timeseries.');
end
time = double(altitude.Time(:));
height = double(altitude.Data(:));
if isempty(time) || numel(time) ~= numel(height)
    error('Apogee:InputSize','Altitude must contain one scalar per timestamp.');
end
if any(~isfinite(time)) || any(~isfinite(height)) || any(diff(time) < 0)
    error('Apogee:InvalidSamples','Samples must be finite and time must be nondecreasing.');
end
[peak,index] = max(height);  % MATLAB returns the first equal maximum.
tolerance = max(1e-9,1e-8*max(1,max(abs(height))));
descent = any(height(index+1:end) < peak-tolerance);
result = struct('PeakAltitude_m',peak,'PeakTime_s',time(index), ...
    'DescentObserved',descent,'NumberOfSamples',numel(time), ...
    'HeightChangeFromStart_m',peak-height(1));
end
