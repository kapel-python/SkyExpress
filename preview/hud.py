"""Render the viewport exported by hudTest over the offline scene."""
import json
from pathlib import Path
from PIL import Image, ImageColor, ImageDraw, ImageFont

FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"


def draw_hud(image, size, mode):
    suffix = {"depot": "l", "race": "", "finish": "f"}[mode]
    path = Path(f"hud{size[0]}{suffix}.json")
    if not path.exists():
        raise SystemExit(f"Run .tools/lune run hudTest.luau export first. Missing {path}")
    tree = json.loads(path.read_text())
    screen = image.convert("RGBA")

    def paint(node, left, top, width, height, scale):
        dx, dy, rx, ry = node["pos"]
        dw, dh, rw, rh = node["sz"]
        ax, ay = node["ap"]
        zoom = node.get("scale", 1)
        w, h = (dw*scale+rw*width)*zoom, (dh*scale+rh*height)*zoom
        x, y = left+dx*scale+rx*width-w*ax, top+dy*scale+ry*height-h*ay
        scale *= zoom
        if w < 1 or h < 1:
            return
        stroke = round(node.get("out", 0)*scale)
        pad = stroke+2
        bg = node.get("bg")
        if bg and node["bgT"] < 1:
            rect = Image.new("RGBA", (round(w)+2*pad, round(h)+2*pad))
            draw = ImageDraw.Draw(rect)
            radius = round(min(node.get("rad", 0)*scale, w/2, h/2))
            if stroke:
                draw.rounded_rectangle((2, 2, rect.width-3, rect.height-3),
                                       radius+stroke, node["border"])
            box = (pad, pad, pad+round(w)-1, pad+round(h)-1)
            if "grad" in node:
                gradient = Image.new("RGB", (1, 2))
                gradient.putdata([ImageColor.getrgb(c) for c in node["grad"]])
                mask = Image.new("L", rect.size)
                ImageDraw.Draw(mask).rounded_rectangle(box, radius, 255)
                rect.paste(gradient.resize(rect.size), (0, 0), mask)
            else:
                draw.rounded_rectangle(box, radius, (*ImageColor.getrgb(bg), round(255*(1-node["bgT"]))))
            if node["rot"]:
                rect = rect.rotate(-node["rot"], Image.Resampling.BICUBIC, expand=True)
            screen.alpha_composite(rect, (round(x+(w-rect.width)/2), round(y+(h-rect.height)/2)))
        if node.get("text"):
            content = node["text"]
            font = ImageFont.truetype(FONT, max(1, round(node["font"]*scale)))
            while font.size > 1 and (font.getlength(content) > w or font.size > h):
                font = font.font_variant(size=font.size-1)
            ImageDraw.Draw(screen).text((x+w/2, y+h/2), content, font=font, anchor="mm",
                                        fill=node["clr"], stroke_width=stroke, stroke_fill=node.get("border"))
        for child in node["children"]:
            paint(child, x, y, w, h, scale)

    for node in tree["children"]:
        paint(node, 0, 0, *image.size, image.width/size[0])
    return screen.convert("RGB")
