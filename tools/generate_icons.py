#!/usr/bin/env python3
"""
Generate HarmonyOS NEXT layered app icons for LumiStreak (鸿光习惯)
using pure Python (no external dependencies).

Produces:
  - background.png (512x512): Deep obsidian-indigo radial ambient gradient
  - foreground.png (512x512): Luminous orbital halo rings + dawn star spark (transparent bg)
  - app_icon.png / startIcon.png (512x512): Composite icon
"""

import math
import os
import struct
import zlib


def write_png(filepath: str, width: int, height: int, rgba_bytes: bytes) -> None:
    os.makedirs(os.path.dirname(filepath), exist_ok=True)

    def chunk(chunk_type: bytes, data: bytes) -> bytes:
        c = chunk_type + data
        return struct.pack(">I", len(data)) + c + struct.pack(">I", zlib.crc32(c) & 0xFFFFFFFF)

    raw_rows = bytearray()
    stride = width * 4
    for y in range(height):
        raw_rows.append(0)  # Filter type 0 (None)
        raw_rows.extend(rgba_bytes[y * stride : (y + 1) * stride])

    compressed = zlib.compress(bytes(raw_rows), level=6)
    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", compressed) + chunk(b"IEND", b"")
    with open(filepath, "wb") as f:
        f.write(png)


def clamp(v: float, lo: float = 0.0, hi: float = 1.0) -> float:
    return lo if v < lo else (hi if v > hi else v)


def lerp(a: float, b: float, t: float) -> float:
    return a + (b - a) * t


def render_icons(size: int = 256):
    bg = bytearray(size * size * 4)
    fg = bytearray(size * size * 4)
    comp = bytearray(size * size * 4)

    cx = size * 0.5
    cy = size * 0.5
    max_r = size * 0.5

    for y in range(size):
        dy = (y + 0.5 - cy) / max_r
        for x in range(size):
            dx = (x + 0.5 - cx) / max_r
            dist = math.hypot(dx, dy)
            angle = math.atan2(dy, dx)  # -pi .. pi

            # --- Background: Deep HarmonyOS Obsidian -> Starry Indigo -> Soft Jade Aura ---
            bg_t = clamp(dist * 0.95)
            br = lerp(24, 12, bg_t)
            bg_g = lerp(38, 17, bg_t)
            bb = lerp(66, 30, bg_t)

            # Subtle top-left warm dawn glow & bottom-right jade glow
            d_top = math.hypot(dx + 0.35, dy + 0.38)
            glow_top = math.exp(-d_top * d_top * 2.8)
            d_bot = math.hypot(dx - 0.38, dy - 0.35)
            glow_bot = math.exp(-d_bot * d_bot * 2.5)

            br = clamp((br + glow_top * 34 + glow_bot * 10) / 255.0) * 255.0
            bg_g = clamp((bg_g + glow_top * 58 + glow_bot * 62) / 255.0) * 255.0
            bb = clamp((bb + glow_top * 110 + glow_bot * 78) / 255.0) * 255.0

            idx = (y * size + x) * 4
            bg[idx] = int(br)
            bg[idx + 1] = int(bg_g)
            bg[idx + 2] = int(bb)
            bg[idx + 3] = 255

            # --- Foreground: Luminous Concentric Orbital Ring (270-deg arc + glowing node + inner halo) ---
            # Normalize angle from top (-pi/2) clockwise: 0..2pi
            theta = (angle + math.pi * 0.5) % (2.0 * math.pi)

            # Primary outer orbital ring (r = 0.54, thickness = 0.085)
            r_outer = 0.54
            w_outer = 0.078
            ring_d = abs(dist - r_outer)

            # Soft ambient halo around ring
            halo = math.exp(-(ring_d * ring_d) / (0.012)) * 0.42

            # Subtle full track
            track_alpha = clamp((w_outer - ring_d) / 0.022) * 0.22

            # Active luminous arc: 0 to 1.62*pi (292 degrees)
            arc_end = 1.62 * math.pi
            arc_prog = clamp(theta / arc_end)
            in_arc = 1.0 if theta <= arc_end else 0.0

            # Rounded end-caps for the arc at theta=0 and theta=arc_end
            cap1_d = math.hypot(dx - 0.0, dy + r_outer)
            cap2_x = r_outer * math.sin(arc_end)
            cap2_y = -r_outer * math.cos(arc_end)
            cap2_d = math.hypot(dx - cap2_x, dy - cap2_y)

            arc_solid = clamp((w_outer - ring_d) / 0.022) * in_arc
            cap1_solid = clamp((w_outer - cap1_d) / 0.022)
            cap2_solid = clamp((w_outer - cap2_d) / 0.022)
            arc_alpha = max(arc_solid, cap1_solid, cap2_solid)

            # Color along the arc: Harmony Azure (#38BDF8) -> Jade Mint (#2DD4BF) -> Dawn Amber (#FBBF24)
            if arc_prog < 0.55:
                t = arc_prog / 0.55
                ar = lerp(56, 45, t)
                ag = lerp(189, 212, t)
                ab = lerp(248, 191, t)
            else:
                t = (arc_prog - 0.55) / 0.45
                ar = lerp(45, 251, t)
                ag = lerp(212, 191, t)
                ab = lerp(191, 36, t)

            # Inner subtle ring (r = 0.30, thin)
            inner_d = abs(dist - 0.31)
            inner_alpha = clamp((0.020 - inner_d) / 0.012) * 0.40

            # Center 4-point star / dawn spark
            star_d = (abs(dx) ** 0.72 + abs(dy) ** 0.72) ** (1.0 / 0.72)
            star_alpha = clamp((0.17 - star_d) / 0.028)
            star_glow = math.exp(-(dist * dist) / 0.045) * 0.55

            # Glowing orb at arc tip (cap2)
            tip_glow = math.exp(-(cap2_d * cap2_d) / 0.018) * 0.75

            # Compose foreground pixel (premultiplied-like blending)
            fr = 0.0
            fg_g = 0.0
            fb = 0.0
            fa = 0.0

            def blend_over(sr, sg, sb, sa):
                nonlocal fr, fg_g, fb, fa
                if sa <= 0.0001:
                    return
                out_a = sa + fa * (1.0 - sa)
                if out_a > 0.0001:
                    fr = (sr * sa + fr * fa * (1.0 - sa)) / out_a
                    fg_g = (sg * sa + fg_g * fa * (1.0 - sa)) / out_a
                    fb = (sb * sa + fb * fa * (1.0 - sa)) / out_a
                fa = out_a

            blend_over(70, 195, 235, halo * (0.4 + 0.6 * in_arc))
            blend_over(255, 255, 255, track_alpha)
            blend_over(180, 230, 255, inner_alpha)
            blend_over(ar, ag, ab, arc_alpha)
            blend_over(255, 235, 160, tip_glow)
            blend_over(120, 230, 220, star_glow)
            blend_over(255, 252, 240, star_alpha)

            fg[idx] = int(clamp(fr / 255.0) * 255.0)
            fg[idx + 1] = int(clamp(fg_g / 255.0) * 255.0)
            fg[idx + 2] = int(clamp(fb / 255.0) * 255.0)
            fg[idx + 3] = int(clamp(fa) * 255.0)

            # Composite foreground over background
            comp[idx] = int(clamp((fr * fa + br * (1.0 - fa)) / 255.0) * 255.0)
            comp[idx + 1] = int(clamp((fg_g * fa + bg_g * (1.0 - fa)) / 255.0) * 255.0)
            comp[idx + 2] = int(clamp((fb * fa + bb * (1.0 - fa)) / 255.0) * 255.0)
            comp[idx + 3] = 255

    return bytes(bg), bytes(fg), bytes(comp)


def main():
    size = 256
    bg, fg, comp = render_icons(size)
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    targets = [
        os.path.join(root, "AppScope", "resources", "base", "media"),
        os.path.join(root, "entry", "src", "main", "resources", "base", "media"),
    ]
    for d in targets:
        write_png(os.path.join(d, "background.png"), size, size, bg)
        write_png(os.path.join(d, "foreground.png"), size, size, fg)
        write_png(os.path.join(d, "app_icon.png"), size, size, comp)
        write_png(os.path.join(d, "startIcon.png"), size, size, comp)
    print(f"Generated LumiStreak HarmonyOS layered icons ({size}x{size}) successfully.")


if __name__ == "__main__":
    main()
