"""Download the TI TL072 PSpice model beside the simulation decks."""

from io import BytesIO
from pathlib import Path
from urllib.request import urlopen
from zipfile import ZipFile

MODEL_URL = "https://www.ti.com/lit/zip/SLOJ067"
MODEL_MEMBER = "TL072.301"


def main():
    model_path = Path(__file__).with_name("tl072.lib")
    with urlopen(MODEL_URL, timeout=30) as response:
        archive = BytesIO(response.read())
    with ZipFile(archive) as model_zip:
        # Remove the original DOS end-of-file marker for SPICE readers.
        model = model_zip.read(MODEL_MEMBER).rstrip(b"\x1a")
    model_path.write_bytes(model)
    print(f"Saved {model_path}")


if __name__ == "__main__":
    main()
