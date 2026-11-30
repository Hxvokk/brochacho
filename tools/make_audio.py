"""Generates the retro sound effects and the music loop (stdlib only).
Run: python tools/make_audio.py  -> writes assets/audio/*.wav"""
import math, random, struct, wave, os

SR = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "audio")
random.seed(7)


def save(name, samples):
    os.makedirs(OUT, exist_ok=True)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, s)) * 32000)) for s in samples))


def osc(shape, ph):
    ph %= 1.0
    if shape == "square": return 1.0 if ph < 0.5 else -1.0
    if shape == "pulse": return 1.0 if ph < 0.25 else -1.0
    if shape == "tri": return 4 * abs(ph - 0.5) - 1
    if shape == "saw": return 2 * ph - 1
    if shape == "noise": return random.uniform(-1, 1)
    return math.sin(ph * 2 * math.pi)


def tone(f0, f1, dur, shape="square", vol=0.5, decay=3.0):
    n = int(SR * dur); out = []; ph = 0.0
    for i in range(n):
        t = i / n
        f = f0 + (f1 - f0) * t
        ph += f / SR
        out.append(osc(shape, ph) * vol * math.exp(-decay * t))
    return out


def cat(*parts):
    r = []
    for p in parts: r += p
    return r


def mix(a, b):
    n = max(len(a), len(b))
    return [(a[i] if i < len(a) else 0) + (b[i] if i < len(b) else 0) for i in range(n)]


# ---- effects
save("hit", cat(tone(300, 80, 0.09, "noise", 0.5, 6)))
save("swing", tone(500, 150, 0.12, "noise", 0.25, 4))
save("shoot", tone(900, 200, 0.12, "square", 0.3, 5))
save("explosion", mix(tone(120, 30, 0.45, "noise", 0.7, 4), tone(90, 30, 0.45, "square", 0.3, 4)))
save("coin", cat(tone(988, 988, 0.06, "square", 0.3, 1), tone(1319, 1319, 0.14, "square", 0.3, 4)))
save("hurt", tone(220, 60, 0.25, "saw", 0.5, 4))
save("zombie_die", cat(tone(260, 90, 0.2, "saw", 0.35, 3), tone(80, 40, 0.1, "noise", 0.3, 5)))
save("buy", cat(tone(523, 523, 0.07, "square", 0.3, 2), tone(659, 659, 0.07, "square", 0.3, 2), tone(784, 784, 0.14, "square", 0.3, 4)))
save("error", cat(tone(160, 160, 0.12, "square", 0.3, 2), tone(120, 120, 0.18, "square", 0.3, 3)))
save("click", tone(700, 600, 0.05, "square", 0.25, 6))
save("wave_start", cat(tone(392, 392, 0.1, "square", 0.3, 2), tone(523, 523, 0.1, "square", 0.3, 2), tone(784, 784, 0.25, "square", 0.3, 3)))
save("victory", cat(*[tone(f, f, 0.16, "square", 0.3, 2.5) for f in (523, 659, 784, 1047, 784, 1047)]))
save("defeat", cat(*[tone(f, f * 0.97, 0.28, "tri", 0.45, 2) for f in (392, 349, 311, 262)]))
save("boss", mix(tone(70, 50, 0.9, "saw", 0.5, 1.5), tone(75, 55, 0.9, "square", 0.25, 1.5)))

# ---- music loop: 8 bars, Am - F - C - G, 140 bpm
BPM = 140
STEP = 60.0 / BPM / 2  # eighth note
def hz(m): return 440.0 * 2 ** ((m - 69) / 12)
chords = [(57, 60, 64), (53, 57, 60), (48, 52, 55), (55, 59, 62)]  # Am F C G
roots = [45, 41, 36, 43]
mel_scale = [69, 72, 76, 79, 76, 72, 74, 71]
total = []
for bar in range(8):
    ch = chords[bar % 4]; root = roots[bar % 4]
    for s in range(8):  # eight eighth notes per bar
        n = int(SR * STEP)
        buf = [0.0] * n
        # bass (triangle) on every step, octave jump on off-beats
        b = hz(root + (12 if s % 2 else 0)); ph = 0
        for i in range(n):
            ph += b / SR
            buf[i] += osc("tri", ph) * 0.35 * (1 - 0.5 * i / n)
        # arpeggio (pulse)
        a = hz(ch[s % 3] + 12); ph = 0
        for i in range(n):
            ph += a / SR
            buf[i] += osc("pulse", ph) * 0.12 * math.exp(-4 * i / n)
        # melody in the second half of the loop
        if bar >= 4 and s % 2 == 0:
            m = hz(mel_scale[(bar * 8 + s) // 2 % 8] + (0 if bar % 4 < 2 else -2)); ph = 0
            for i in range(n):
                ph += m / SR
                buf[i] += osc("square", ph) * 0.12 * (1 - i / n)
        # drums: kick on beats 1/3, hat every step, snare on 2/4
        if s % 4 == 0:
            for i in range(min(n, int(SR * 0.08))):
                buf[i] += math.sin(2 * math.pi * (110 - 700 * (i / SR)) * (i / SR)) * 0.4 * (1 - i / (SR * 0.08))
        if s % 4 == 2:
            for i in range(min(n, int(SR * 0.09))):
                buf[i] += random.uniform(-1, 1) * 0.22 * (1 - i / (SR * 0.09))
        for i in range(min(n, int(SR * 0.02))):
            buf[i] += random.uniform(-1, 1) * 0.06 * (1 - i / (SR * 0.02))
        total += buf
save("music", total)
print("ok", len(total) / SR, "s music")
