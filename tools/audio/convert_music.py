"""Convert WAV tracks in assets/audio/music to OGG Vorbis 44.1 kHz and archive the WAVs.

Run: python -B tools/audio/convert_music.py [--dir DIR] [--archive DIR]
Each <name>.wav is resampled to 44.1 kHz, peak-limited to 0.98, written as <name>.ogg and the
original WAV moves to the archive folder (default source_art/audio, ignored by git).
Requires: soundfile, numpy, scipy.
"""
from argparse import ArgumentParser
from math import gcd
from pathlib import Path
import shutil

import numpy as np
import soundfile as sf
from scipy.signal import resample_poly

ROOT = Path(__file__).resolve().parents[2]
MUSIC = ROOT / "assets/audio/music"
ARCHIVE = ROOT / "source_art/audio"


def convert(path, archive):
    data, rate = sf.read(path, dtype="float32")
    if rate != 44100:
        g = gcd(44100, rate)
        data = resample_poly(data, 44100 // g, rate // g, axis=0).astype("float32")
    peak = float(np.abs(data).max())
    if peak > 0.98:
        data *= 0.98 / peak
    out = path.with_suffix(".ogg")
    channels = 1 if data.ndim == 1 else data.shape[1]
    # Chunked writes: one big write crashes the bundled libvorbis on some builds.
    with sf.SoundFile(out, "w", samplerate=44100, channels=channels, format="OGG", subtype="VORBIS") as handle:
        for start in range(0, len(data), 44100):
            handle.write(data[start:start + 44100])
    if abs(sf.info(out).duration - len(data) / 44100) > 0.5:
        raise ValueError(f"{out.name}: duration mismatch")
    archive.mkdir(parents=True, exist_ok=True)
    shutil.move(str(path), str(archive / path.name))
    print(f"{out.name}: {out.stat().st_size / 1e6:.1f} MB, {len(data) / 44100:.0f} s")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--dir", type=Path, default=MUSIC)
    parser.add_argument("--archive", type=Path, default=ARCHIVE)
    args = parser.parse_args()
    for wav in sorted(args.dir.glob("*.wav")):
        convert(wav, args.archive)
