# KiCad hardware

Open [audio_filter.kicad_pro](audio_filter.kicad_pro) in KiCad 9 for the [schematic](audio_filter.kicad_sch) and the [74 × 47 mm two-layer board](audio_filter.kicad_pcb). All parts are through-hole. The bottom copper layer includes a ground plane.

![Top of the PCB showing the jumper rows, connector signals, and component references](../docs/board.png)

## Connect and set cutoff

| Connector | Pin 1 (square pad) | Pin 2 | Pin 3 |
| --- | --- | --- | --- |
| J1 input | Mono line signal | Ground | |
| J2 output | Filtered line signal | Ground | |
| J3 split supply | +9 V DC | Ground | −9 V DC |

With power off, install one 2.54 mm shunt across each header's selected row. Match the row on JP1 and JP2.

| Board marking | Pins shorted on each header | Nominal cutoff |
| --- | --- | ---: |
| LOW | 1–2 | 347 Hz |
| MID | 3–4 | 1.02 kHz |
| HIGH | 5–6 | 3.04 kHz |

Use a high-impedance line input or oscilloscope for the output. See the [bench guide](../docs/bench.md) for supply wiring and a measurement procedure.

## Parts

| References | Value or part | Footprint and selection |
| --- | --- | --- |
| R1, R4 | 47 kΩ | Axial DIN0207, 7.62 mm pitch, 1% |
| R2, R5 | 16 kΩ | Axial DIN0207, 7.62 mm pitch, 1% |
| R3, R6 | 5.36 kΩ | Axial DIN0207, 7.62 mm pitch, 1% |
| R7 | 100 Ω | Axial DIN0207, 7.62 mm pitch, 1% |
| C1, C2 | 10 nF, 3.9 nF | 7.2 × 2.5 mm film body, 5 mm pitch |
| C3, C4 | 4.7 nF, 2.2 nF | 7.2 × 2.5 mm film body, 5 mm pitch |
| C5, C6 | 100 nF | Ceramic disc, 5 mm pitch, 25 V or higher |
| C7, C8 | 10 µF, 25 V | 5 mm diameter radial electrolytic, 2 mm pitch |
| U1 | TL072 | DIP-8, 7.62 mm row spacing |
| J1, J2 | 1×2 pin header | 2.54 mm pitch |
| J3 | 1×3 pin header | 2.54 mm pitch |
| JP1, JP2 | 2×3 pin header and one shunt each | 2.54 mm pitch |

For the filter capacitors, use 5% film parts or tighter where practical and check the body and lead pitch when ordering. C7's positive lead connects to +9 V. **C8's positive lead connects to ground** and its negative lead connects to −9 V.

## Verify and export

Run these checks from this directory with the default KiCad symbol and footprint libraries installed:

```sh
kicad-cli sch erc --exit-code-violations audio_filter.kicad_sch
kicad-cli pcb drc --schematic-parity --exit-code-violations audio_filter.kicad_pcb
```

KiCad 9.0.2 reported zero ERC and DRC violations, zero unconnected pads, and zero schematic-to-PCB parity issues. For manufacturing, plot Gerbers and generate the Excellon drill files from PCB Editor, then open them in Gerber Viewer. The layout is digitally verified and awaits prototype assembly and bench measurements.
