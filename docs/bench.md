# Prototype and bench measurements

## Build and power up

1. On a breadboard, wire the TL072 DIP-8 with pin 8 at +9 V, pin 4 at −9 V, and the supply midpoint at signal ground. Two 9 V batteries in series can provide these three nodes.
2. Connect pin 1 to pin 2 for the follower. Use two 16 kΩ resistors in series from the input to pin 3. Connect 10 nF and 3.9 nF in parallel from the resistor junction to pin 1, and 4.7 nF and 2.2 nF in parallel from pin 3 to ground.
3. Connect pin 7 to pin 6 and ground pin 5 to park the unused amplifier. Place a 100 nF ceramic capacitor from each rail to ground close to the IC. Fit 100 Ω in series between pin 1 and the output connector.
4. With the source disconnected, verify the supply voltages relative to ground, then check that the output sits close to 0 V with the input grounded.
5. Connect a ground-referenced mono source. For a phone or stereo jack, use one channel. Feed the output to a scope, powered speaker with a line input, or audio interface line input. A high-impedance load of 100 kΩ or greater matches the reference conditions closely. Turn off phantom power before attaching an audio interface.

## Measure a sweep

- Start with a 1 V peak-to-peak sine and a source impedance near 50 Ω. Use two scope channels and measure the actual input and output amplitudes at each frequency. Attach both probe ground clips to the circuit's signal ground.
- Measure at 50, 100, 200, 346, 500, 700, 1016, 1500, 2200, 3032, 4500, 6000, 10000, and 15000 Hz. Add points near each cutoff if you want a better estimate. Repeat for all three settings.
- Compute gain as `20*log10(Vout/Vin)` using the same amplitude units for each channel. Find where the gain falls 3.01 dB below that setting's measured low-frequency gain. To estimate the cutoff between two samples, interpolate gain against log frequency.
- If you measure with an audio interface, use 48 kHz or higher and capture input and output simultaneously if possible. A loopback can reveal interface roll-off near the ends of the sweep.
- To hear the difference, play speech or music at low volume and compare the same passage at each setting. Power off before changing jumper positions or rewiring. Fit both shunts in the row for the same setting, one on each header.

## Save and compare

Log measured gain in a CSV with `frequency_hz`, `gain_db`, and `setting_hz` columns. Use `350`, `1000`, or `3000` as the setting label for each row. Keep your raw amplitude readings with the test notes so you can recalculate gain. Record the supply voltages, load, and actual capacitor values if measured.

A cutoff that shifts between models and bench measurements can come from resistor or capacitor tolerance. A peak near cutoff points to a change in Q, so check both capacitor placements and verify the selector configuration. A clipped output calls for a lower input amplitude and a check of both supply rails.
