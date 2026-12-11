"""Convert the stepped LTspice AC text export to MATLAB's CSV format."""

import argparse
import csv
import re
from pathlib import Path

SETTING_BY_RUN = {1: 350, 2: 1000, 3: 3000}
STEP_HEADER = re.compile(r"Step Information:.*\((?:Run|Step):\s*([123])/3\)\s*$", re.IGNORECASE)
GAIN_DB = re.compile(r"\(\s*([+-]?[\d.]+(?:[eE][+-]?\d+)?)\s*dB\s*,", re.IGNORECASE)


def read_export(path):
    data = path.read_bytes()
    if data.startswith((b"\xff\xfe", b"\xfe\xff")):
        return data.decode("utf-16")
    return data.decode("utf-8-sig", errors="replace")


def parse_export(path):
    rows = []
    setting = None
    for line_number, line in enumerate(read_export(path).splitlines(), start=1):
        line = line.strip()
        if not line or line.lower().startswith("freq"):
            continue
        if match := STEP_HEADER.match(line):
            setting = SETTING_BY_RUN[int(match[1])]
            continue
        fields = line.split("\t")
        gain = GAIN_DB.match(fields[1]) if len(fields) == 2 else None
        if setting is None or gain is None:
            raise ValueError(f"Line {line_number}: expected all three runs and one dB/phase trace.")
        rows.append((float(fields[0]), float(gain[1]), setting))

    if {row[2] for row in rows} != set(SETTING_BY_RUN.values()):
        raise ValueError("The export must contain data from all three cutoff settings.")
    return rows


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("export", type=Path, help="LTspice waveform text export")
    parser.add_argument("csv", type=Path, help="destination CSV")
    args = parser.parse_args()
    if args.export.resolve() == args.csv.resolve():
        parser.error("The export and destination must be different files.")

    try:
        rows = parse_export(args.export)
        with args.csv.open("w", newline="") as output:
            writer = csv.writer(output)
            writer.writerow(("frequency_hz", "gain_db", "setting_hz"))
            writer.writerows(rows)
    except (OSError, ValueError) as error:
        parser.error(str(error))


if __name__ == "__main__":
    main()
