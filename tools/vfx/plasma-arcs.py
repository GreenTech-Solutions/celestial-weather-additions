#!/usr/bin/env python3
# Build the Cerys plasma-arcs texture. Requires numpy and Pillow.
# Run from the repository root with: python3 tools/vfx/plasma-arcs.py

from pathlib import Path

import numpy as np
from PIL import Image


output_path = Path(__file__).resolve().parents[2] / "graphics" / "vfx" / "plasma-arcs.png"
rng = np.random.default_rng(3)
F, S, COLS = 8, 256, 4
sheet = np.zeros((S * 2, S * COLS), np.float32)
y, x = np.mgrid[0:S, 0:S].astype(np.float32)
base = [(rng.uniform(-1, 1), rng.uniform(0, 6.28), rng.uniform(0.6, 1.0)) for _ in range(3)]
for f in range(F):
    acc = np.zeros((S, S), np.float32)
    for k, (bend, ph, amp) in enumerate(base):
        # A thin filament along x with a wavy y profile that changes per frame.
        t = (x - S / 2) / (S / 2)
        yc = S / 2 + (k - 1) * 22 + bend * 40 * t**2 + 9 * np.sin(6 * t + ph + f * 0.8) + 4 * np.sin(17 * t + f * 2.1 + k)
        w = 1.6 + 0.8 * np.sin(f + k)
        env = np.clip(1 - t**2, 0, 1) ** 1.5
        flick = 0.55 + 0.45 * np.abs(np.sin(f * 1.3 + k * 2))
        core = np.exp(-0.5 * ((y - yc) / w) ** 2)
        halo = 0.35 * np.exp(-0.5 * ((y - yc) / (w * 5)) ** 2)
        acc += amp * flick * env * (core + halo)
    acc = np.clip(acc / 1.2, 0, 1)
    r, c = divmod(f, COLS)
    sheet[r * S : (r + 1) * S, c * S : (c + 1) * S] = acc
rgba = np.zeros(sheet.shape + (4,), np.uint8)
rgba[..., :3] = 255
rgba[..., 3] = (sheet * 255).astype(np.uint8)
Image.fromarray(rgba).save(output_path)
