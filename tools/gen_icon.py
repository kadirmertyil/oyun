"""Generate NEXORA launcher icons (hex-star + gradient ring) at all densities."""
import math
import os
from PIL import Image, ImageDraw, ImageFilter

OUT_BASE = "/projects/sandbox/oyun/android/app/src/main/res"

DENSITIES = {
    "mdpi": 48,
    "hdpi": 72,
    "xhdpi": 96,
    "xxhdpi": 144,
    "xxxhdpi": 192,
}

BG_TOP = (10, 4, 32)
BG_BOT = (45, 15, 74)
ACCENT = (0, 229, 255)
ACCENT_ALT = (255, 45, 170)
WHITE = (255, 255, 255)


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def hex_star_points(cx, cy, r):
    up = []
    for i in range(3):
        a = -math.pi / 2 + i * 2 * math.pi / 3
        up.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    dn = []
    for i in range(3):
        a = math.pi / 2 + i * 2 * math.pi / 3
        dn.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return up, dn


def render_icon(size: int) -> Image.Image:
    s = size * 4  # supersample for AA
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))

    # Rounded square background with vertical gradient
    bg = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    bg_draw = ImageDraw.Draw(bg)
    for y in range(s):
        t = y / (s - 1)
        c = lerp(BG_TOP, BG_BOT, t)
        bg_draw.line([(0, y), (s, y)], fill=c + (255,))
    mask = Image.new("L", (s, s), 0)
    md = ImageDraw.Draw(mask)
    radius = int(s * 0.22)
    md.rounded_rectangle((0, 0, s, s), radius=radius, fill=255)
    img.paste(bg, (0, 0), mask)

    cx, cy = s / 2, s / 2

    # Outer cyan glow via blurred circle
    glow = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    g_r = int(s * 0.40)
    gd.ellipse((cx - g_r, cy - g_r, cx + g_r, cy + g_r), fill=ACCENT + (110,))
    glow = glow.filter(ImageFilter.GaussianBlur(radius=s * 0.06))
    img.alpha_composite(glow)

    # Outer ring (two arcs in different colors for the swept-gradient look)
    ring_r = int(s * 0.36)
    ring_w = max(3, int(s * 0.022))
    rd = ImageDraw.Draw(img)
    rd.arc((cx - ring_r, cy - ring_r, cx + ring_r, cy + ring_r),
           start=200, end=20, fill=ACCENT + (255,), width=ring_w)
    rd.arc((cx - ring_r, cy - ring_r, cx + ring_r, cy + ring_r),
           start=20, end=200, fill=ACCENT_ALT + (255,), width=ring_w)

    # Hex star with horizontal gradient
    star_r = int(s * 0.28)
    up, dn = hex_star_points(cx, cy, star_r)
    grad = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    gdraw = ImageDraw.Draw(grad)
    for x in range(s):
        t = x / (s - 1)
        c = lerp(ACCENT, ACCENT_ALT, t)
        gdraw.line([(x, 0), (x, s)], fill=c + (255,))
    star_mask = Image.new("L", (s, s), 0)
    smd = ImageDraw.Draw(star_mask)
    smd.polygon(up, fill=255)
    smd.polygon(dn, fill=255)
    img.paste(grad, (0, 0), star_mask)

    # Star outline
    od = ImageDraw.Draw(img)
    od.polygon(up, outline=WHITE + (200,))
    od.polygon(dn, outline=WHITE + (200,))

    # White core dot
    core_r = int(s * 0.05)
    od.ellipse(
        (cx - core_r, cy - core_r, cx + core_r, cy + core_r),
        fill=WHITE + (255,),
    )

    return img.resize((size, size), Image.LANCZOS)


def main():
    for density, size in DENSITIES.items():
        d = os.path.join(OUT_BASE, f"mipmap-{density}")
        os.makedirs(d, exist_ok=True)
        icon = render_icon(size)
        out = os.path.join(d, "ic_launcher.png")
        icon.save(out, "PNG")
        print(f"Wrote {out} ({size}x{size})")


if __name__ == "__main__":
    main()
