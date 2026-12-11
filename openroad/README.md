# OpenROAD cutoff selector

This optional digital companion selects the two matched resistors for each cutoff. Each active-high enable controls a pair of external analog switch channels. The current KiCad board selects the resistor pairs with jumpers. A board revision would need the analog switches, any required level translation, and a bias or mute path for the op-amp input while the switches are open.

| `mode` | `select_en[2:0]` after settling | Resistors | Approximate cutoff |
| --- | --- | --- | --- |
| 00 | 001 | 47 kΩ each | 347 Hz |
| 01 | 010 | 16 kΩ each | 1.019 kHz |
| 10 | 100 | 5.36 kΩ each | 3.043 kHz |
| 11 | 000 | All channels open | — |

The outputs register on the rising clock edge. Assert the active-high synchronous reset at startup. A transition between enabled modes opens all switches for one full clock period before enabling the requested pair. The mode input must be synchronous and stable until the requested output is active. A physical switch would need synchronization and debouncing upstream.

The 10 ns clock constraint is a digital timing target for the example flow. For hardware integration, select the clock period using the analog switch's worst-case turn-off time and the output delay budget. The switch signal range must accommodate the bipolar audio; the digital logic uses standard-cell supply levels.

## RTL simulation

With Icarus Verilog installed, run from the repository root.

```sh
iverilog -g2012 -s cutoff_selector_tb -o /tmp/cutoff_selector_tb \
  openroad/cutoff_selector.v openroad/cutoff_selector_tb.v
vvp /tmp/cutoff_selector_tb
```

The testbench checks all 16 mode transitions, reset, and a new request during the open interval.

## Run the physical design flow

Use [OpenROAD Flow Scripts](https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts) with its Nangate45 platform, Yosys, and KLayout. From the repository root, point `/path/to/OpenROAD-flow-scripts` at your installed checkout:

```sh
make -C /path/to/OpenROAD-flow-scripts/flow \
  DESIGN_CONFIG="$PWD/openroad/config.mk" \
  WORK_HOME="$PWD/openroad/build" NUM_CORES=2 finish
```

The run produces `6_final.gds`, `6_final.def`, and `6_final.v` under
`openroad/build/results/nangate45/cutoff_selector/base/`.

The reference run used ORFS commit `08c0a549d2d84bfefa84d3b16454856ed515eca7`,
OpenROAD `2.0-12381-g01bba3695`, and Yosys `0.38+92`. It completed synthesis,
placement, clock-tree synthesis, detailed routing, and GDS export.

| Post-route metric | Result |
| --- | ---: |
| Die size | 60 × 60 µm |
| Clock period | 10 ns |
| Worst setup slack | +8.814 ns |
| Setup and hold violations | 0 |
| Detailed routing violations | 0 |

![Metal and via layers in the routed cutoff selector GDS](layout.png)

These checks cover the digital example with Nangate45. Fabrication would require a production process and its signoff checks.
