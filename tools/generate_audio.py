#!/usr/bin/env python3
"""
Angelix 2.0 - Audio Generator
Synthesizes 44.1kHz stereo .wav sound effects via Python wave + math
No external dependencies required.
"""

import os
import sys
import wave
import math
import struct
import array
from pathlib import Path
from typing import List, Tuple

ASSETS_DIR = Path(__file__).parent.parent / "assets"
AUDIO_DIR = ASSETS_DIR / "audio"

SAMPLE_RATE = 44100
BIT_DEPTH = 16
CHANNELS = 2
MAX_AMPLITUDE = 32767


def write_wav(filename: Path, samples: List[Tuple[float, float]], duration: float = None):
    """Write stereo WAV file."""
    AUDIO_DIR.mkdir(parents=True, exist_ok=True)
    
    with wave.open(str(filename), 'wb') as wav:
        wav.setnchannels(CHANNELS)
        wav.setsampwidth(BIT_DEPTH // 8)
        wav.setframerate(SAMPLE_RATE)
        
        if duration:
            num_samples = int(SAMPLE_RATE * duration)
            samples = samples[:num_samples]
        
        for left, right in samples:
            # Clamp to 16-bit range
            left = max(-MAX_AMPLITUDE, min(MAX_AMPLITUDE, int(left)))
            right = max(-MAX_AMPLITUDE, min(MAX_AMPLITUDE, int(right)))
            wav.writeframes(struct.pack('<hh', left, right))


def generate_sine_wave(freq: float, duration: float, amplitude: float = 1.0, phase: float = 0.0) -> List[float]:
    """Generate sine wave samples."""
    num_samples = int(SAMPLE_RATE * duration)
    return [amplitude * MAX_AMPLITUDE * math.sin(2 * math.pi * freq * i / SAMPLE_RATE + phase) 
            for i in range(num_samples)]


def generate_envelope(samples: List[float], attack: float = 0.01, decay: float = 0.1, 
                      sustain: float = 0.7, release: float = 0.2) -> List[float]:
    """Apply ADSR envelope to samples."""
    num_samples = len(samples)
    attack_samples = int(SAMPLE_RATE * attack)
    decay_samples = int(SAMPLE_RATE * decay)
    release_samples = int(SAMPLE_RATE * release)
    sustain_samples = num_samples - attack_samples - decay_samples - release_samples
    
    if sustain_samples < 0:
        # Adjust for short sounds
        total = attack_samples + decay_samples + release_samples
        scale = num_samples / total
        attack_samples = int(attack_samples * scale)
        decay_samples = int(decay_samples * scale)
        release_samples = int(release_samples * scale)
        sustain_samples = num_samples - attack_samples - decay_samples - release_samples
    
    result = []
    for i, s in enumerate(samples):
        if i < attack_samples:
            # Attack
            env = i / attack_samples
        elif i < attack_samples + decay_samples:
            # Decay
            t = (i - attack_samples) / decay_samples
            env = 1.0 - t * (1.0 - sustain)
        elif i < attack_samples + decay_samples + sustain_samples:
            # Sustain
            env = sustain
        else:
            # Release
            t = (i - attack_samples - decay_samples - sustain_samples) / release_samples
            env = sustain * (1.0 - t)
        result.append(s * max(0, env))
    return result


def generate_noise(duration: float, amplitude: float = 1.0, color: str = 'white') -> List[float]:
    """Generate noise (white, pink, brown)."""
    import random
    num_samples = int(SAMPLE_RATE * duration)
    
    if color == 'white':
        return [amplitude * MAX_AMPLITUDE * (random.random() * 2 - 1) for _ in range(num_samples)]
    elif color == 'pink':
        # Simple pink noise approximation
        b0 = b1 = b2 = b3 = b4 = b5 = b6 = 0
        result = []
        for _ in range(num_samples):
            white = random.random() * 2 - 1
            b0 = 0.99886 * b0 + white * 0.0555179
            b1 = 0.99332 * b1 + white * 0.0750759
            b2 = 0.96900 * b2 + white * 0.1538520
            b3 = 0.86650 * b3 + white * 0.3104856
            b4 = 0.55000 * b4 + white * 0.5329522
            b5 = -0.7616 * b5 - white * 0.0168980
            result.append(amplitude * MAX_AMPLITUDE * (b0 + b1 + b2 + b3 + b4 + b5 + b6 + white * 0.5362))
            b6 = white * 0.115926
        return result
    else:  # brown
        last = 0
        result = []
        for _ in range(num_samples):
            white = random.random() * 2 - 1
            last = (last + white * 0.02) * 0.99
            result.append(amplitude * MAX_AMPLITUDE * last * 3.5)
        return result


def apply_reverb(samples: List[float], room_size: float = 0.3, damping: float = 0.5) -> List[float]:
    """Simple reverb effect using comb filters."""
    delay_samples = int(SAMPLE_RATE * room_size * 0.1)
    if delay_samples < 1:
        return samples
    
    result = samples[:]
    for i in range(delay_samples, len(samples)):
        result[i] += samples[i - delay_samples] * (1.0 - damping) * 0.3
    return result


def stereo_widen(left: List[float], right: List[float], width: float = 1.2) -> Tuple[List[float], List[float]]:
    """Apply stereo widening."""
    mid = [(l + r) * 0.5 for l, r in zip(left, right)]
    side = [(l - r) * 0.5 for l, r in zip(left, right)]
    new_left = [m + s * width for m, s in zip(mid, side)]
    new_right = [m - s * width for m, s in zip(mid, side)]
    return new_left, new_right


# ============================================================
# SOUND EFFECT GENERATORS
# ============================================================

def generate_ui_click():
    """Short click transient - crisp UI feedback."""
    duration = 0.08
    # High frequency click with fast decay
    freq = 2000
    samples = generate_sine_wave(freq, duration, amplitude=0.3)
    samples = generate_envelope(samples, attack=0.001, decay=0.02, sustain=0.1, release=0.05)
    # Add harmonic
    harm = generate_sine_wave(freq * 2, duration, amplitude=0.15)
    harm = generate_envelope(harm, attack=0.001, decay=0.015, sustain=0.05, release=0.03)
    samples = [s + h for s, h in zip(samples, harm)]
    
    left = samples
    right = samples
    left, right = stereo_widen(left, right, 1.0)
    return list(zip(left, right))


def generate_angel_greet():
    """Soft sine-wave chord - welcoming angel greeting."""
    duration = 1.2
    # Major chord: C4 (261.63), E4 (329.63), G4 (392.00)
    freqs = [261.63, 329.63, 392.00, 523.25]  # C4, E4, G4, C5
    
    all_samples = [0.0] * int(SAMPLE_RATE * duration)
    for freq in freqs:
        s = generate_sine_wave(freq, duration, amplitude=0.15)
        s = generate_envelope(s, attack=0.1, decay=0.3, sustain=0.5, release=0.4)
        all_samples = [a + b for a, b in zip(all_samples, s)]
    
    left = all_samples
    right = all_samples
    left, right = stereo_widen(left, right, 1.5)
    left, right = apply_reverb(left), apply_reverb(right)
    return list(zip(left, right))


def generate_hint_chime():
    """Ascending chime - for hint notifications."""
    duration = 1.0
    # Ascending arpeggio: C5, E5, G5, C6
    freqs = [523.25, 659.25, 783.99, 1046.50]
    note_duration = duration / len(freqs)
    
    all_samples = []
    for i, freq in enumerate(freqs):
        start = i * note_duration
        s = generate_sine_wave(freq, note_duration * 1.5, amplitude=0.25)
        s = generate_envelope(s, attack=0.02, decay=0.15, sustain=0.3, release=0.5)
        # Pad with silence for timing
        pad_before = [0.0] * int(SAMPLE_RATE * start)
        pad_after = [0.0] * (int(SAMPLE_RATE * duration) - len(pad_before) - len(s))
        all_samples = [a + b for a, b in zip(
            all_samples + [0.0] * max(0, len(pad_before) + len(s) + len(pad_after) - len(all_samples)),
            pad_before + s + pad_after
        )]
    
    left = all_samples
    right = all_samples
    left, right = stereo_widen(left, right, 1.8)
    left, right = apply_reverb(left, 0.5, 0.3), apply_reverb(right, 0.5, 0.3)
    return list(zip(left, right))


def generate_correct_harp():
    """Harp-like arpeggio - for correct answers."""
    duration = 1.5
    # Pentatonic harp sweep: C5, D5, E5, G5, A5, C6
    freqs = [523.25, 587.33, 659.25, 783.99, 880.00, 1046.50]
    note_duration = duration / len(freqs)
    
    all_samples = [0.0] * int(SAMPLE_RATE * duration)
    for i, freq in enumerate(freqs):
        s = generate_sine_wave(freq, duration, amplitude=0.2)
        s = generate_envelope(s, attack=0.01, decay=0.05, sustain=0.1, release=1.2)
        # Add slight delay for arpeggio effect
        delay = int(SAMPLE_RATE * note_duration * i)
        s = [0.0] * delay + s[:len(all_samples) - delay]
        all_samples = [a + b for a, b in zip(all_samples, s)]
    
    left = all_samples
    right = all_samples
    left, right = stereo_widen(left, right, 2.0)
    left, right = apply_reverb(left, 0.7, 0.2), apply_reverb(right, 0.7, 0.2)
    return list(zip(left, right))


def generate_gentle_nudge():
    """Subtle tap - for gentle guidance."""
    duration = 0.15
    # Low frequency tap
    freq = 300
    samples = generate_sine_wave(freq, duration, amplitude=0.2)
    samples = generate_envelope(samples, attack=0.002, decay=0.05, sustain=0.2, release=0.08)
    
    left = samples
    right = samples
    left, right = stereo_widen(left, right, 0.8)
    return list(zip(left, right))


def generate_cycle_lock_fanfare():
    """Celebratory fanfare - for completing cycles."""
    duration = 2.5
    # Fanfare: C4, E4, G4, C5, E5, G5, C6
    freqs = [261.63, 329.63, 392.00, 523.25, 659.25, 783.99, 1046.50]
    note_duration = 0.25
    
    all_samples = [0.0] * int(SAMPLE_RATE * duration)
    for i, freq in enumerate(freqs):
        s = generate_sine_wave(freq, duration, amplitude=0.25)
        s = generate_envelope(s, attack=0.01, decay=0.05, sustain=0.3, release=1.5)
        delay = int(SAMPLE_RATE * note_duration * i)
        s = [0.0] * delay + s[:len(all_samples) - delay]
        all_samples = [a + b for a, b in zip(all_samples, s)]
    
    # Add harmonic layer
    harm_samples = [0.0] * int(SAMPLE_RATE * duration)
    for i, freq in enumerate(freqs):
        s = generate_sine_wave(freq * 2, duration, amplitude=0.1)
        s = generate_envelope(s, attack=0.01, decay=0.05, sustain=0.2, release=1.5)
        delay = int(SAMPLE_RATE * note_duration * i)
        s = [0.0] * delay + s[:len(harm_samples) - delay]
        harm_samples = [a + b for a, b in zip(harm_samples, s)]
    
    all_samples = [a + b for a, b in zip(all_samples, harm_samples)]
    
    left = all_samples
    right = all_samples
    left, right = stereo_widen(left, right, 2.5)
    left, right = apply_reverb(left, 0.8, 0.15), apply_reverb(right, 0.8, 0.15)
    return list(zip(left, right))


def generate_level_up():
    """Level up sound - rising pitch with sparkle."""
    duration = 1.0
    # Rising glissando
    start_freq = 440.0
    end_freq = 1760.0
    num_samples = int(SAMPLE_RATE * duration)
    
    samples = []
    for i in range(num_samples):
        t = i / num_samples
        freq = start_freq * (end_freq / start_freq) ** t
        phase = 2 * math.pi * freq * i / SAMPLE_RATE
        samples.append(0.3 * MAX_AMPLITUDE * math.sin(phase))
    
    samples = generate_envelope(samples, attack=0.02, decay=0.1, sustain=0.4, release=0.4)
    
    # Add sparkle (high freq noise burst)
    sparkle = generate_noise(0.1, amplitude=0.15, color='white')
    sparkle = generate_envelope(sparkle, attack=0.001, decay=0.05, sustain=0.1, release=0.05)
    pad = [0.0] * int(SAMPLE_RATE * 0.1)
    sparkle = pad + sparkle + [0.0] * (num_samples - len(pad) - len(sparkle))
    samples = [s + sp for s, sp in zip(samples, sparkle)]
    
    left = samples
    right = samples
    left, right = stereo_widen(left, right, 1.8)
    left, right = apply_reverb(left, 0.5, 0.3), apply_reverb(right, 0.5, 0.3)
    return list(zip(left, right))


def generate_wrong_answer():
    """Wrong answer - descending two-tone."""
    duration = 0.6
    freqs = [440.0, 349.23]  # A4, F4
    note_duration = duration / 2
    
    all_samples = []
    for freq in freqs:
        s = generate_sine_wave(freq, note_duration, amplitude=0.3)
        s = generate_envelope(s, attack=0.01, decay=0.1, sustain=0.3, release=0.2)
        all_samples.extend(s)
    
    left = all_samples
    right = all_samples
    left, right = stereo_widen(left, right, 1.0)
    return list(zip(left, right))


def generate_page_transition():
    """Page transition - smooth whoosh."""
    duration = 0.4
    # Pink noise sweep
    noise = generate_noise(duration, amplitude=0.4, color='pink')
    noise = generate_envelope(noise, attack=0.02, decay=0.1, sustain=0.5, release=0.2)
    
    # Filter sweep (simulate with amplitude modulation)
    for i in range(len(noise)):
        t = i / len(noise)
        noise[i] *= (1.0 - t * 0.7)
    
    left = noise
    right = noise
    left, right = stereo_widen(left, right, 1.5)
    return list(zip(left, right))


def generate_all():
    """Generate all sound effects."""
    print("=" * 50)
    print("ANGELIX 2.0 - AUDIO GENERATION")
    print("=" * 50)
    
    AUDIO_DIR.mkdir(parents=True, exist_ok=True)
    
    sounds = {
        "ui_click.wav": generate_ui_click,
        "angel_greet.wav": generate_angel_greet,
        "hint_chime.wav": generate_hint_chime,
        "correct_harp.wav": generate_correct_harp,
        "gentle_nudge.wav": generate_gentle_nudge,
        "cycle_lock_fanfare.wav": generate_cycle_lock_fanfare,
        "level_up.wav": generate_level_up,
        "wrong_answer.wav": generate_wrong_answer,
        "page_transition.wav": generate_page_transition,
    }
    
    for name, func in sounds.items():
        print(f"  Generating {name}...")
        dest = AUDIO_DIR / name
        samples = func()
        write_wav(dest, samples)
        
        # Verify
        with wave.open(str(dest), 'rb') as wav:
            frames = wav.getnframes()
            dur = frames / wav.getframerate()
            print(f"    OK: {dur:.2f}s, {wav.getnchannels()}ch, {wav.getframerate()}Hz")
    
    print("\n" + "=" * 50)
    print("AUDIO GENERATION COMPLETE")
    print("=" * 50)


if __name__ == "__main__":
    generate_all()