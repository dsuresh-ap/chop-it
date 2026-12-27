#!/usr/bin/env python3
"""Generates every sound in Chop It from maths alone, so all audio is original.

Usage: python3 tools/make_audio.py OUTPUT_DIR      (needs numpy and ffmpeg)
"""
import subprocess, sys, tempfile, wave
from pathlib import Path
import numpy as np

SR = 44100
rng = np.random.default_rng(7)          # fixed seed: same files every run


def t(seconds):
    return np.arange(int(SR * seconds)) / SR


def lowpass(x, cutoff):
    """Gentle zero-phase low-pass in the frequency domain."""
    f = np.fft.rfftfreq(len(x), 1 / SR)
    return np.fft.irfft(np.fft.rfft(x) / (1 + (f / cutoff) ** 4), len(x))


def highpass(x, cutoff):
    return x - lowpass(x, cutoff)


def noise(seconds, low, high):
    x = highpass(lowpass(rng.standard_normal(int(SR * seconds)), high), low)
    return x / np.max(np.abs(x))


def fade(x, attack=0.005, release=0.03):
    a, r = int(SR * attack), int(SR * release)
    x = x.copy()
    x[:a] *= np.sin(np.linspace(0, np.pi / 2, a)) ** 2
    x[-r:] *= np.cos(np.linspace(0, np.pi / 2, r)) ** 2
    return x


def tone(freq, seconds, decay, partials=((1, 1.0),)):
    x = t(seconds)
    return sum(a * np.sin(2 * np.pi * freq * m * x) * np.exp(-x * decay * m ** 0.7)
               for m, a in partials)


def glide(f0, f1, seconds, decay):
    x = t(seconds)
    f = f1 + (f0 - f1) * np.exp(-x * 18)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-x * decay)


def place(track, sound, at, gain=1.0):
    i = int(at * SR)
    n = min(len(sound), len(track) - i)
    if n > 0:
        track[i:i + n] += gain * sound[:n]


def midi(n):
    return 440 * 2 ** ((n - 69) / 12)


# ---------------------------------------------------------------- effects

WOOD = ((1, 1), (2.76, .25), (5.4, .06))


def fx_chop():
    x = tone(210, .22, 32, WOOD)
    place(x, noise(.05, 300, 1800) * np.exp(-t(.05) * 90), 0, .25)
    return fade(x, .002)


def fx_pick():
    return fade(tone(392, .22, 22, WOOD), .004)


def fx_place():
    return fade(tone(262, .28, 20, WOOD), .004)


def fx_plop():
    return fade(glide(240, 430, .24, 17), .006)


def fx_splash():
    x = noise(1.2, 400, 2200) * (0.7 + 0.3 * np.sin(2 * np.pi * 3.1 * t(1.2)))
    return fade(x, .2, .4)


def fx_stir():
    x = noise(.7, 200, 1100) * np.sin(np.pi * t(.7) / .7) ** 2
    place(x, fx_plop(), .25, .25)
    return fade(x, .1, .2)


def fx_crack():
    x = np.zeros(int(SR * .5))
    for at, g in ((0, 1), (.045, .6), (.08, .4)):
        n = noise(.04, 600, 2600) * np.exp(-t(.04) * 110)
        place(x, n, at, g)
    place(x, fx_plop(), .2, .8)
    return fade(x, .002)


def fx_roll():
    x = noise(.6, 80, 420) * np.sin(np.pi * t(.6) / .6)
    return fade(x, .1, .2)


def fx_sizzle():
    x = noise(1.6, 900, 3200) * (0.75 + 0.25 * lowpass(rng.standard_normal(int(SR * 1.6)), 12) * 20)
    return fade(np.clip(x, -1, 1), .3, .6)


def fx_blend():
    x = t(1.6)
    hum = sum(a * np.sin(2 * np.pi * 98 * m * x) for m, a in ((1, 1), (2, .45), (3, .15)))
    return fade(hum + .25 * noise(1.6, 200, 900), .35, .5)


def fx_munch():
    x = np.zeros(int(SR * .55))
    for at in (0, .22):
        n = noise(.13, 250, 1300) * np.exp(-t(.13) * 28)
        place(x, fade(n, .008), at, 1)
    return fade(x)


def fx_ready():
    """Two soft wooden notes: 'this part is done'."""
    x = np.zeros(int(SR * 1.3))
    place(x, tone(midi(67), 1.0, 5, WOOD), 0, .8)
    place(x, tone(midi(72), 1.0, 5, WOOD), .2, .8)
    return fade(x, .006, .2)


def fx_yum():
    """A contented little hum."""
    x = t(.9)
    f = 210 + 45 * np.sin(np.pi * x / .9)
    ph = 2 * np.pi * np.cumsum(f) / SR
    return fade(np.sin(ph) + .3 * np.sin(2 * ph) + .08 * np.sin(3 * ph), .12, .35)


# ---------------------------------------------------------------- music

def music():
    """A slow kalimba lullaby in C pentatonic over warm pads. 24 bars of 3/4
    at 69 bpm, wrapped so that the end runs into the beginning."""
    beat = 60 / 69
    bars = 24
    length = int(SR * beat * 3 * bars)
    track = np.zeros(length + SR * 8)

    chords = [(48, 55, 64), (45, 52, 60), (41, 53, 60), (43, 50, 59)]   # C Am F G
    order = [0, 0, 1, 1, 2, 2, 3, 0] * 3
    for bar, c in enumerate(order):
        dur = beat * 3 * 1.5
        env = np.sin(np.pi * t(dur) / dur) ** 1.5
        for n in chords[c]:
            for detune in (-.6, .6):
                pad = np.sin(2 * np.pi * (midi(n) + detune * midi(n) / 440) * t(dur))
                place(track, pad * env, bar * 3 * beat, .055)

    kalimba = ((1, 1), (2, .18), (5.4, .035))
    # (beat, midi note); None-free and sparse on purpose. Eight-bar phrases.
    a = [(0, 76), (2, 74), (3, 72), (6, 69), (8, 72), (9, 74),
         (12, 72), (14, 69), (15, 67), (18, 67), (20, 69), (21, 72)]
    b = [(0, 79), (2, 76), (3, 74), (6, 72), (7, 74), (9, 76),
         (12, 69), (14, 72), (15, 74), (18, 74), (20, 72), (21, 72)]
    c = [(0, 67), (3, 72), (6, 69), (9, 72), (12, 72), (15, 69), (18, 67), (21, 72)]
    for phrase, notes in enumerate((a, b, c)):
        for bt, n in notes:
            late = rng.uniform(0, .018)
            place(track, fade(tone(midi(n), 3.2, 2.4, kalimba), .006, .3),
                  (phrase * 24 + bt) * beat + late, .30 * rng.uniform(.85, 1))
    for bar, c_ in enumerate(order):                       # a soft low pluck each bar
        place(track, fade(tone(midi(chords[c_][0]), 2.5, 2.2), .01, .3), bar * 3 * beat, .16)

    track = lowpass(track, 3200)
    wet = track.copy()                                     # small, dark room
    for d, g in ((.083, .22), (.131, .17), (.197, .12), (.283, .08)):
        k = int(d * SR)
        wet[k:] += g * lowpass(track, 1600)[:-k]
    wet[:len(wet) - length] += wet[length:]                # wrap the tail
    return wet[:length]


# ---------------------------------------------------------------- output

def rms_db(x):
    return 20 * np.log10(np.sqrt(np.mean(x ** 2)) + 1e-9)


def write(out, name, x, peak):
    x = x / np.max(np.abs(x)) * peak
    with tempfile.NamedTemporaryFile(suffix=".wav") as tmp:
        with wave.open(tmp.name, "wb") as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
            w.writeframes((x * 32767).astype("<i2").tobytes())
        # Lossless, so the music loops without an encoder gap.
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", tmp.name,
                        "-c:a", "alac", str(out / f"{name}.m4a")], check=True)
    print(f"{name:14s} {len(x)/SR:6.2f}s  peak {20*np.log10(peak):6.1f} dB  rms {rms_db(x):6.1f} dB")


def main():
    out = Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
    quiet = {"splash", "stir", "roll", "sizzle", "blend", "yum"}   # long sounds sit lower
    for key, fn in sorted(globals().items()):
        if key.startswith("fx_"):
            name = key[3:]
            write(out, f"sfx_{name}", fn(), .16 if name in quiet else .35)
    m = music()
    print("loop seam step:", round(abs(m[0] - m[-1]) / np.max(np.abs(m)), 4))
    write(out, "music_kitchen", m, .30)


if __name__ == "__main__":
    main()
