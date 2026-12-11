# MATLAB and Simulink

Run these commands from the repository root in MATLAB R2021a or later.

```matlab
cd matlab
summary = analyze_filter();
```

The analysis uses base MATLAB. It plots magnitude and phase for each selector
position and prints the nominal cutoff, Q, and the central 95% of cutoffs from
10,000 component tolerance samples per position. The sampled tolerances are
independent uniform distributions within ±1% for resistors and ±5% for
each of the four physical capacitors.

For an overlay, supply SPICE and/or bench CSV files. Each file uses numeric
columns `frequency_hz,gain_db,setting_hz`, with selector labels of 350, 1000,
or 3000 Hz. Compute gain as `20*log10(abs(Vout/Vin))`.

```matlab
analyze_filter("../ltspice/ngspice_reference.csv", "bench.csv");
analyze_filter("", "bench.csv");
```

Generate a Simulink model for one setting using its selector label. Open the
saved model and run it to compare the logarithmic sweep before and after the
filter. The model uses the ideal continuous-time transfer function.

```matlab
modelFile = build_filter_model(1000);
open_system(modelFile);
```

Use a short audio clip to try the filter at the clip's original sample rate.
The run averages stereo channels to mono and returns a timeseries.

```matlab
[~, simRun, sampleRate] = build_filter_model(350, "clip.wav");
sound(simRun.filtered_audio.Data, sampleRate);
```
