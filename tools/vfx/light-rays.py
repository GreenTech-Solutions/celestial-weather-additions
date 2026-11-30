#!/usr/bin/env python3
# Build the Maraxsis light-rays texture. Requires numpy and Pillow.
# Run from the repository root with: python3 tools/vfx/light-rays.py

from pathlib import Path
import random

import numpy as np
from PIL import Image


output_path = Path(__file__).resolve().parents[2] / "graphics" / "vfx" / "light-rays.png"
random.seed(7)
np.random.seed(7)

N = 512
y, x = np.mgrid[0:N, 0:N].astype(np.float32) - N / 2
ang = np.deg2rad(-30)
u = x * np.cos(ang) + y * np.sin(ang)  # across beams
v = -x * np.sin(ang) + y * np.cos(ang)  # along beams
acc = np.zeros((N, N), np.float32)
for _ in range(9):
    c = np.random.uniform(-170, 170)
    w = np.random.uniform(5, 20)
    k = np.random.uniform(0.3, 1.0)
    L = np.random.uniform(420, 620)
    off = np.random.uniform(-30, 30)
    t = np.clip((v - off) / L + 0.5, 0, 1)
    along = np.sin(np.pi * t) ** 2 * (0.55 + 0.45 * (1 - t))  # brighter at the top end
    acc += k * np.exp(-0.5 * ((u - c) / w) ** 2) * along
r = np.sqrt(x**2 + y**2) / (N / 2)
acc *= np.clip(1.3 - r, 0, 1) ** 0.8  # keep inside the sprite
acc = acc / acc.max()
rgba = np.zeros((N, N, 4), np.uint8)
rgba[..., :3] = 255
rgba[..., 3] = (np.clip(acc, 0, 1) * 255).astype(np.uint8)
Image.fromarray(rgba).save(output_path)
