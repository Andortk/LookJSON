#!/usr/bin/env python3
"""Generate the LookJSON DMG installer background image."""

from pathlib import Path

try:
    from PIL import Image, ImageDraw, ImageFont
except ImportError:
    import subprocess
    subprocess.check_call(["pip3", "install", "pillow", "-q"])
    from PIL import Image, ImageDraw, ImageFont

WIDTH, HEIGHT = 660, 400
OUT = Path(__file__).resolve().parent.parent / "packaging" / "dmg-background.png"

BG_TOP = (18, 32, 68)
BG_BOTTOM = (36, 88, 210)
GLASS = (255, 255, 255, 28)
TEXT_PRIMARY = (240, 245, 255, 255)
TEXT_SECONDARY = (180, 200, 240, 220)


def lerp(a: int, b: int, t: float) -> int:
    return int(a + (b - a) * t)


def gradient_bg() -> Image.Image:
    img = Image.new("RGBA", (WIDTH, HEIGHT))
    px = img.load()
    for y in range(HEIGHT):
        t = y / (HEIGHT - 1)
        r = lerp(BG_TOP[0], BG_BOTTOM[0], t)
        g = lerp(BG_TOP[1], BG_BOTTOM[1], t)
        b = lerp(BG_TOP[2], BG_BOTTOM[2], t)
        for x in range(WIDTH):
            px[x, y] = (r, g, b, 255)
    return img


def draw_glass_panel(draw: ImageDraw.ImageDraw, box, radius=24):
    draw.rounded_rectangle(box, radius=radius, fill=GLASS, outline=(255, 255, 255, 45), width=1)
    x0, y0, x1, _ = box
    highlight = (x0 + 12, y0 + 8, x1 - 12, y0 + 28)
    draw.rounded_rectangle(highlight, radius=12, fill=(255, 255, 255, 18))


def main():
    OUT.parent.mkdir(parents=True, exist_ok=True)
    img = gradient_bg()
    draw = ImageDraw.Draw(img)

    draw_glass_panel(draw, (90, 130, 250, 290))
    draw_glass_panel(draw, (410, 130, 570, 290))

    try:
        title_font = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial Bold.ttf", 26)
        sub_font = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial.ttf", 15)
        hint_font = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial.ttf", 13)
    except OSError:
        title_font = ImageFont.load_default()
        sub_font = title_font
        hint_font = title_font

    draw.text((WIDTH // 2, 42), "Install LookJSON", font=title_font, fill=TEXT_PRIMARY, anchor="mm")
    draw.text((WIDTH // 2, 72), "Drag the app into your Applications folder", font=sub_font, fill=TEXT_SECONDARY, anchor="mm")
    draw.text((170, 310), "LookJSON", font=hint_font, fill=TEXT_SECONDARY, anchor="mm")
    draw.text((490, 310), "Applications", font=hint_font, fill=TEXT_SECONDARY, anchor="mm")

    img.convert("RGB").save(OUT, "PNG", optimize=True)
    print(f"Wrote {OUT}")


if __name__ == "__main__":
    main()