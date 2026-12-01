"""Tekee demobiisin (goa-henkinen, 140 bpm) musiikkikanjonin generaattorille.

Ajo: python tools/make_demo_track.py
Tilalle voi laittaa oman biisin: data/music/<nimi>.wav tai .ogg ja kentän
määrittelyyn file = "data/music/<nimi>.ogg".
Biisin rakenne näkyy kentässä: intro (hiljainen, avara), groove (kick ja basso),
breakdown (pad, ei kickiä = aukio), drop (täysi).
"""
import math
import random
import struct
import wave
from pathlib import Path

RATE = 16000
BPM = 140
BEAT = 60 / BPM
rnd = random.Random(3)
sections = [("intro", 8), ("groove", 16), ("breakdown", 8), ("drop", 16), ("outro", 4)]  # iskuja
total_beats = sum(n for _, n in sections)
n = int(total_beats * BEAT * RATE)
out = [0.0] * n


def add(start, samples):
    for i, v in enumerate(samples):
        j = start + i
        if 0 <= j < n:
            out[j] += v


def kick():
    s, ph = [], 0.0
    for i in range(int(0.3 * RATE)):
        t = i / RATE
        f = 45 + 100 * math.exp(-t * 30)
        ph += f / RATE
        s.append(math.sin(2 * math.pi * ph) * math.exp(-t * 9) * 0.9)
    return s


def bass(freq):
    return [(((i * freq / RATE) % 1) * 2 - 1) * math.exp(-i / RATE * 10) * 0.35 for i in range(int(BEAT / 2 * RATE))]


def pad(freq, length):
    m = int(length * RATE)
    return [(math.sin(2 * math.pi * freq * i / RATE) + 0.5 * math.sin(2 * math.pi * freq * 1.5 * i / RATE))
            * min(1, i / (RATE * 0.5)) * min(1, (m - i) / (RATE * 0.5)) * 0.12 for i in range(m)]


def acid(freq):
    s, ph = [], 0.0
    for i in range(int(BEAT / 4 * RATE)):
        t = i / RATE
        ph += freq / RATE
        cutoff = math.exp(-t * 25)
        v = ((ph % 1) * 2 - 1) * (0.3 + 0.7 * cutoff)
        s.append(v * 0.18)
    return s


root = 55.0
scale = [0, 1, 4, 5, 7, 8, 10]  # harmoninen / goa-sävy
beat = 0
for name, beats in sections:
    for b in range(beats):
        start = int((beat + b) * BEAT * RATE)
        if name in ("groove", "drop", "outro"):
            add(start, kick())
        if name in ("groove", "drop"):
            add(start + int(BEAT / 2 * RATE), bass(root * 2 ** (scale[(b // 4) % 3] / 12)))
        if name in ("drop",):
            for k in range(4):
                deg = scale[rnd.randrange(len(scale))]
                add(start + int(k * BEAT / 4 * RATE), acid(root * 4 * 2 ** (deg / 12)))
        if name in ("intro", "breakdown") and b % 4 == 0:
            add(start, pad(root * 4, BEAT * 4))
            add(start, pad(root * 4 * 2 ** (7 / 12), BEAT * 4))
    beat += beats

peak = max(abs(v) for v in out) or 1
path = Path(__file__).resolve().parent.parent / "data/music/demo_goa.wav"
with wave.open(str(path), "w") as f:
    f.setnchannels(1)
    f.setsampwidth(2)
    f.setframerate(RATE)
    f.writeframes(b"".join(struct.pack("<h", int(v / peak * 30000)) for v in out))
print(path, round(n / RATE, 1), "s")
