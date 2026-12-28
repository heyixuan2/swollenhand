"""Makes the sounds that come with the app, from arithmetic alone, so nobody else holds rights to them.

    python3 design/make_sounds.py

Writes Resources/Sounds/*.wav. All are short: dictation starts right after a slap and would hear them.
"""
import wave
from pathlib import Path

import numpy as np
from scipy.signal import butter, sosfilt

RATE = 44100
OUT = Path(__file__).resolve().parent.parent / "Resources" / "Sounds"
rng = np.random.default_rng(7)


def seconds(length):
    return np.arange(int(length * RATE)) / RATE


def phase(frequency):
    return 2 * np.pi * np.cumsum(frequency) / RATE


def fade(sound, start=0.004, end=0.03):
    a, b = int(start * RATE), int(end * RATE)
    sound = sound.copy()
    sound[:a] *= np.linspace(0, 1, a)
    sound[-b:] *= np.linspace(1, 0, b) ** 2
    return sound


def curve(t, *points):
    """A smooth line through (time, value) points."""
    times, values = zip(*points)
    line = np.interp(t, times, values)
    width = max(int(0.012 * RATE), 1)
    padded = np.pad(line, width, mode="edge")
    return np.convolve(padded, np.hanning(2 * width + 1) / np.hanning(2 * width + 1).sum(), "valid")


def voice(t, pitch, formants, rough=0.0, breath=0.03):
    """A throat (every harmonic of `pitch`) heard through a mouth (`formants`: centre and width, in Hz)."""

    def mouth(f):
        return sum(g / (1 + ((f - centre) / width) ** 2) for centre, width, g in formants)

    turn, sound = phase(pitch), np.zeros_like(t)
    for k in range(1, 40):
        f = k * pitch
        sound += np.where(f < 14000, mouth(f), 0) * k**-0.55 * np.sin(k * turn + rng.uniform(0, 6))
    # A scream splits: every second beat of the throat is weaker.
    sound *= 1 + rough * np.sin(turn / 2)
    hiss = sosfilt(butter(2, [1500, 7000], "band", fs=RATE, output="sos"), rng.normal(size=len(t)))
    return sound + breath * hiss * np.abs(sound).max()


def yowl(length, low, high, end, rough):
    """One "ow": the mouth snaps open on the way up and closes to a small round hole on the way down."""
    t = seconds(length)
    pitch = curve(t, (0, low), (0.22 * length, high), (0.5 * length, high * 0.96), (length, end))
    pitch *= 1 + 0.035 * np.sin(2 * np.pi * 11 * t) * np.minimum(t / 0.1, 1)
    first = curve(t, (0, 480), (0.25 * length, 1150), (0.55 * length, 1000), (length, 420))
    second = curve(t, (0, 2300), (0.25 * length, 1800), (0.55 * length, 1450), (length, 850))
    formants = [(first, 130, 1.0), (second, 190, 0.8), (3300, 300, 0.45), (4700, 500, 0.25)]
    loud = curve(t, (0, 0.1), (0.12 * length, 1), (0.6 * length, 0.9), (length, 0.05))
    return fade(voice(t, pitch, formants, rough) * loud, end=0.02)


def cat():
    """A cartoon cat with its tail in a door: one long yowl and three short ones."""
    cries = [yowl(0.42, 520, 1020, 560, 0.45), yowl(0.19, 560, 900, 520, 0.3)]
    cries += [yowl(0.18, 520, 820, 470, 0.25), yowl(0.22, 470, 740, 380, 0.2)]
    return np.concatenate([c / np.abs(c).max() * g for c, g in zip(cries, (1, 0.9, 0.8, 0.65))])


def duck():
    """A rubber duck, pressed and let go."""

    def squeak(length, a, b, c):
        t = seconds(length)
        pitch = curve(t, (0, a), (0.35 * length, b), (length, c))
        body = voice(t, pitch, [(1700, 350, 1.0), (3400, 500, 0.7), (5600, 800, 0.4)], breath=0.08)
        return fade(body * curve(t, (0, 0.2), (0.15 * length, 1), (0.8 * length, 0.8), (length, 0)), end=0.02)

    press, release = squeak(0.16, 620, 980, 860), squeak(0.12, 900, 700, 480)
    return np.concatenate([press / np.abs(press).max(), np.zeros(int(0.05 * RATE)), release / np.abs(release).max() * 0.6])


def science_fiction():
    """A reactor coming on: a deep thump, a rising beam, and a shimmering chord it lands on."""
    t = seconds(0.85)
    thump = np.sin(phase(curve(t, (0, 170), (0.12, 52), (0.85, 45)))) * np.exp(-t * 9)
    beam_pitch = curve(t, (0, 180), (0.28, 1500), (0.85, 1500))
    beam = np.sin(phase(beam_pitch) + 4 * np.exp(-t * 5) * np.sin(phase(beam_pitch * 1.41)))
    beam *= curve(t, (0, 0), (0.05, 0.5), (0.26, 0.8), (0.34, 0.1), (0.85, 0))
    chord = sum(np.sin(2 * np.pi * f * t + 2.5 * np.sin(2 * np.pi * 6 * t + i)) for i, f in enumerate((740, 1109, 1480, 2217)))
    chord *= np.where(t > 0.27, np.exp(-(t - 0.27) * 6), 0) * np.clip((t - 0.27) / 0.01, 0, 1)
    return fade(1.1 * thump + 0.55 * beam + 0.22 * chord, end=0.12)


def gong():
    """A gong that is far too grand for a desk."""
    t = seconds(1.0)
    partials = [(98, 1, 1.6), (147, 0.7, 2), (211, 0.75, 2.2), (283, 0.6, 2.6), (371, 0.5, 3), (467, 0.4, 3.6)]
    partials += [(593, 0.32, 4.2), (741, 0.26, 5), (977, 0.2, 6), (1289, 0.14, 7.5), (1733, 0.1, 9)]
    ring = sum(g * np.exp(-t * d) * np.sin(2 * np.pi * f * (t + 0.0006 * np.sin(2 * np.pi * 4 * t))) for f, g, d in partials)
    crash = sosfilt(butter(2, [900, 6000], "band", fs=RATE, output="sos"), rng.normal(size=len(t)))
    crash *= curve(t, (0, 0.2), (0.09, 1), (1, 0)) * np.exp(-t * 5)
    return fade(ring + 0.9 * crash, end=0.35)


def save(name, sound):
    sound = sound - sound.mean()
    sound = np.tanh(1.3 * sound / np.abs(sound).max())
    # Equal loudness, as far as full scale allows.
    loud = np.sqrt(np.mean(sound**2))
    sound = sound * min(0.2 / loud, 0.89 / np.abs(sound).max())
    with wave.open(str(OUT / f"{name}.wav"), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes((sound * 32767).astype("<i2").tobytes())
    print(f"{name}: {len(sound) / RATE:.2f} s, loudness {np.sqrt(np.mean(sound**2)):.2f}, peak {np.abs(sound).max():.2f}")


OUT.mkdir(parents=True, exist_ok=True)
for name, make in (("scifi", science_fiction), ("duck", duck), ("gong", gong), ("cat", cat)):
    save(name, make())
