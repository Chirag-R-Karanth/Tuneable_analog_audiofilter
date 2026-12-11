# LTspice simulation

Run `python ltspice/download_tl072_model.py` from the repository root, then keep the resulting `tl072.lib` beside both decks and `filter_core.inc`. The downloader fetches the [Texas Instruments TL072 PSpice model (SLOJ067)](https://www.ti.com/lit/zip/SLOJ067) and removes its DOS end-of-file byte. Python 3.8 or later works for both scripts.

- Open `audio_filter_ac.cir` in LTspice, run it, and add `V(out)` from **Plot Settings > Add Trace**. With an AC input of 1 V, this is the gain from input to the loaded output. The steps run in order of increasing cutoff, with 47 kΩ, 16 kΩ, and 5.36 kΩ for each filter resistor. The simulation uses a 100 kΩ line-level load and a 100 Ω output isolation resistor.
- Open and run `audio_filter_headroom.cir`, then plot `V(in)` and `V(out)`. The 100 Hz input uses amplitudes of 1 V and 8 V peak at the 350 Hz setting. Open **View > SPICE Error Log** for `output_max` and `output_min`. The transient starts at zero and saves the last 30 ms.

The TI model header specifies ±15 V. The decks use the board's nominal ±9 V supplies, so use the simulated output swing as an estimate and verify it on the bench. The decks keep the source impedance at zero and hold the switch position constant for each run.

## Compare with MATLAB

From the AC waveform window, select **File > Export data as text**, select only `V(out)`, and use the real/imaginary format selector's dB/phase option if offered. Export with all three steps displayed. Convert the text file to the MATLAB overlay format from the repository root:

```sh
python ltspice/export_gain_csv.py path/to/ac-export.txt path/to/ltspice-gain.csv
```

The converter reads the run numbers from this deck's step order. The output columns are `frequency_hz,gain_db,setting_hz` and the setting labels are 350, 1000, and 3000.

## Verification reference

`ngspice_reference.csv` contains the same AC analysis run in ngspice 44.2 with the TI model. Each run replaces the deck's `.step` line with a single `.param RSET=...` and exports `db(v(out))`. The −3.01 dB crossing relative to the 10 Hz gain is about 347 Hz, 1.019 kHz, and 3.043 kHz. The transient check in ngspice replaced `.step` with a single `.param DRIVE=...` and produced output peaks of about ±0.996 V at 1 V peak drive and ±7.45 V at 8 V peak drive. Verify LTspice's waveform and export behavior in your installation.
