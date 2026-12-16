import sys, pathlib
from PIL import Image, ImageDraw, ImageFont
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
font = ImageFont.truetype(FONT, 15)
bold = ImageFont.truetype(FONT.replace("Mono.ttf", "Mono-Bold.ttf"), 15)
cw = font.getlength("M"); lh = 21
for p in sorted(pathlib.Path("evidencias").glob("*.txt")):
    lines = p.read_text(errors="replace").rstrip().split("\n")
    w = int(max(len(l) for l in lines) * cw) + 40
    h = lh * len(lines) + 40
    img = Image.new("RGB", (max(w, 700), h), (22, 24, 29))
    d = ImageDraw.Draw(img)
    for i, l in enumerate(lines):
        if l.startswith("$ "):
            d.text((20, 20 + i * lh), l, font=bold, fill=(120, 220, 140))
        else:
            d.text((20, 20 + i * lh), l, font=font, fill=(225, 225, 225))
    img.save(p.with_suffix(".png"))
    print("ok", p.name)
