# Rocket apogee analysis in MATLAB and Simulink

Apogee monitoring and postprocessing using the MathWorks thrust vector
controlled rocket example. Project work by Mars Burke includes sampled peak
altitude measurement, earliest peak-time extraction, results export and
synthetic-data tests.

## Run

Set MATLAB's current folder to this repository. Save and close any other open
copy of `simpleTVCRocketModel`, then run:

```matlab
results = run_apogee_project(1);
```

Mode `1` selects Simscape. Mode `0` selects the alternative Aerospace Blockset
implementation. The runner selects the requested implementation after the
model loads. It uses the block arrangement already saved in the model.

For a manual Simscape run:

```matlab
open_system('simpleTVCRocketModel.slx');
VSS_MODE = 1;
```

Then press Run in Simulink.

The runner exports an altitude plot, time/height CSV, summary CSV and simulation
MAT file to `results/`. Repeated runs replace those outputs. The source model
uses `Rocket.stl` from the repository folder for its rocket geometry.

## Tests

```matlab
test_apogee_analysis
test_apogee_monitor
```

The analysis tests use synthetic altitude records. The monitor test copies the
actual monitor into a temporary harness, which is removed after testing.
These tests check the measurement logic, not flight stability.

The Simulink monitor samples altitude every 0.01 s and retains its running
maximum. Peak time updates only when a strictly larger altitude is observed,
so equal maxima retain their earliest occurrence. Postprocessing finds the
earliest maximum in the logged record and checks for later descent.

The monitor and postprocessor use different sample grids, so their maximum
values can differ. A recorded maximum without later descent is reported as
unconfirmed apogee.

## Requirements and scope

- MATLAB and Simulink. The supplied model identifies MATLAB R2026b Update 1.
- Simscape and Simscape Multibody for the Simscape implementation and animation.
- Aerospace Blockset for the alternative implementation.

The project measures and analyses altitude. Numerical optimisation and active
flight control are future work. The two dynamics variants use different
physical parameters and are not a matched validation pair.

## Attribution and licence

Original model and rocket geometry: Copyright (c) 2020, The MathWorks, Inc.

Source: [Modeling a thrust vector controlled rocket](https://github.com/mathworks/Modeling-TVCd-Rocket-in-Simulink).

The original terms are retained in [license.txt](license.txt). They apply to
redistribution, including use in conjunction with MathWorks products and
service offerings. The analysis additions use the same terms.
