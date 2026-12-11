# Tunable analog audio filter

A mono, second-order Sallen–Key low-pass filter for line-level audio. Three settings move the cutoff from about 347 Hz to 3 kHz. The circuit uses a TL072 on ±9 V with unity passband gain and an approximately Butterworth response.

| Setting | Each series resistor | Nominal cutoff | What you should hear |
| --- | ---: | ---: | --- |
| Low | 47 kΩ | 347 Hz | Mostly bass |
| Mid | 16 kΩ | 1.019 kHz | Bass and lower mids |
| High | 5.36 kΩ | 3.043 kHz | More speech clarity, with reduced treble |

![Magnitude response for the three cutoff settings, comparing the ideal transfer function and the TL072 model](docs/frequency-response.png)

The plot overlays the ideal transfer function with the [TL072 simulation data](ltspice/ngspice_reference.csv). Bench measurements can be added with the MATLAB analysis script.

## Start here

1. In [MATLAB](matlab/), change into the `matlab` directory and run `analyze_filter` to plot the response and estimate the effect of component tolerances. Run `build_filter_model(1000)` to create a Simulink model with a built-in chirp. The [MATLAB guide](matlab/README.md) shows how to run an audio clip and overlay measurement data.
2. Follow the [LTspice guide](ltspice/) to fetch TI’s TL072 model and run the AC and transient decks. Compare the cutoff with the MATLAB prediction.
3. Open the [KiCad design](kicad/) to review the schematic and layout. Prototype the mid setting with two fixed 16 kΩ resistors before using the selector. On the board, power off and place both shunts on the same row before changing the cutoff.
4. Sweep the prototype using the [bench procedure](docs/bench.md). Overlay your measured gain with the model curves to see where they differ.

The optional [OpenROAD cutoff selector](openroad/) implements the three settings as a digital block for a future board with analog switches. The example includes RTL, simulation, and a routed Nangate45 layout.

## Circuit design

The input feeds two series resistors, R₁ then R₂, into the op-amp's noninverting input. The op-amp is wired as a voltage follower. C₁ connects the resistor junction to the op-amp output, before the 100 Ω output resistor. C₂ connects the noninverting input to ground.

```text
H(s) = 1 / [1 + s C2 (R1 + R2) + s² R1 R2 C1 C2]
f0   = 1 / (2π sqrt(R1 R2 C1 C2))
Q    = sqrt(R1 R2 C1 C2) / [C2 (R1 + R2)]
```

With equal resistors and nominal C₁ = 13.9 nF and C₂ = 6.9 nF, Q is 0.7097 and the −3 dB cutoff is within 0.4% of the natural frequency. On the PCB, the feedback pair C1/C2 implements C₁ with 10 nF and 3.9 nF. The pair C3/C4 implements C₂ with 4.7 nF and 2.2 nF. Doubling both series resistors halves the cutoff while leaving Q unchanged. Use matching resistor values for each setting. The TL072 drives a high-impedance line input through the 100 Ω series resistor.

The ideal response is flat well below cutoff and approaches −40 dB per decade well above it. The physical circuit adds component tolerances, source and load impedance, and the finite bandwidth and output swing of the op-amp.
