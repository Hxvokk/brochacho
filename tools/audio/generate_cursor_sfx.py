"""Generate the three provisional selection sounds (stdlib only)."""
from argparse import ArgumentParser
import math
from pathlib import Path
import struct
import wave


RATE = 22050
PEAK = 10 ** (-12 / 20)
OUT = Path(__file__).resolve().parents[2] / "assets/audio/sfx"


def note(t, start, duration, hz, rise=0, shimmer=0):
    x = t - start
    if not 0 <= x < duration:
        return 0
    phase = math.tau * (hz * x + 0.5 * rise * x * x / duration)
    envelope = min(1, x / 0.003, (duration - x) / 0.012) * math.exp(-4 * x / duration)
    return envelope * (math.sin(phase) + shimmer * math.sin(phase * 2.71))


def save(out, name, length, sound):
    samples = [sound(i / RATE) for i in range(round(length * RATE))]
    scale = 32767 * PEAK / max(map(abs, samples))
    with wave.open(str(out / f"{name}.wav"), "wb") as wav:
        wav.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        wav.writeframes(struct.pack(f"<{len(samples)}h", *(round(x * scale) for x in samples)))


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=OUT)
    out = parser.parse_args().out
    out.mkdir(parents=True, exist_ok=True)
    save(out, "cursor", 0.090, lambda t: note(t, 0, 0.090, 1350, rise=200, shimmer=0.68))
    save(out, "confirm", 0.300, lambda t: note(t, 0, 0.140, 660, shimmer=0.18)
         + note(t, 0.083, 0.217, 990, shimmer=0.30))
    save(out, "back", 0.150, lambda t: note(t, 0, 0.076, 480)
         + 0.75 * note(t, 0.055, 0.095, 320))
