function test_apogee_analysis()
%TEST_APOGEE_ANALYSIS Verify edge cases using synthetic data, not flight data.
t = (0:0.01:0.04).';
r = analyse_apogee(timeseries([0;3;7;7;2],t));
assert(r.PeakAltitude_m == 7 && abs(r.PeakTime_s-0.02)<1e-12);
assert(r.DescentObserved);
r = analyse_apogee(timeseries([0;1;2;3;4],t));
assert(r.PeakAltitude_m == 4 && ~r.DescentObserved);
r = analyse_apogee(timeseries([-5;-2;-3;-4;-5],t));
assert(r.PeakAltitude_m == -2 && abs(r.PeakTime_s-0.01)<1e-12);
r = analyse_apogee(timeseries(ones(5,1),t));
assert(r.PeakTime_s == 0 && ~r.DescentObserved);
try
    analyse_apogee(timeseries([0;1;NaN;0;0],t));
    error('Apogee:TestFailed','Nonfinite data was incorrectly accepted.');
catch err
    assert(strcmp(err.identifier,'Apogee:InvalidSamples'));
end
fprintf('Apogee postprocessing tests passed.\n');
end
