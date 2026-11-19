#!/usr/bin/env python3
"""Generate BARBERLY's original short notification chime for Android."""
import math
import os
import struct
import sys
import wave

output = sys.argv[1]
os.makedirs(os.path.dirname(output), exist_ok=True)
sample_rate = 44100
notes = [(880.0, 0.24), (1174.66, 0.24), (1567.98, 0.42)]
gap = 0.075
samples = []

for index, (frequency, duration) in enumerate(notes):
    count = int(sample_rate * duration)
    for i in range(count):
        t = i / sample_rate
        envelope = math.exp(-5.2 * t) * min(1.0, i / max(1, int(sample_rate * 0.012)))
        fundamental = math.sin(2 * math.pi * frequency * t)
        overtone = 0.32 * math.sin(2 * math.pi * frequency * 2.01 * t)
        value = (fundamental + overtone) * envelope * 0.62
        samples.append(max(-1.0, min(1.0, value)))
    if index < len(notes) - 1:
        samples.extend([0.0] * int(sample_rate * gap))

with wave.open(output, "wb") as wav:
    wav.setnchannels(1)
    wav.setsampwidth(2)
    wav.setframerate(sample_rate)
    wav.writeframes(b"".join(struct.pack("<h", int(x * 32767)) for x in samples))

keep = os.path.join(os.path.dirname(output), "keep.xml")
with open(keep, "w", encoding="utf-8") as file:
    file.write(
        '<resources xmlns:tools="http://schemas.android.com/tools" '
        'tools:keep="@raw/barber_call" />\n'
    )
print(f"Generated {output} ({len(samples) / sample_rate:.2f}s)")
