#!/usr/bin/env python3
"""Regenera las carpetas de Colloid-Noir con el tinte de pywal."""
import json, os, re, shutil, colorsys, subprocess

STYLE = "light"

SRC = "/usr/share/icons/Colloid-Grey-Dark/places"
DST = os.path.expanduser("~/.local/share/icons/Colloid-Noir/places")

with open(os.path.expanduser("~/.cache/wal/colors.json")) as f:
    wal = json.load(f)

def hex_to_hsv(h):
    h = h.lstrip("#")
    return colorsys.rgb_to_hsv(*(int(h[i:i+2], 16) / 255 for i in (0, 2, 4)))

def hsv_to_hex(h, s, v):
    return "#{:02x}{:02x}{:02x}".format(*(round(x * 255) for x in colorsys.hsv_to_rgb(h, s, v)))

accents = [hex_to_hsv(wal["colors"][f"color{i}"]) for i in range(1, 7)]
hue, sat, _ = max(accents, key=lambda c: c[1])
tint = 0.06 if sat > 0.15 else 0.0
COLOR = hsv_to_hex(hue, tint, 0.22)

def transform(svg):
    svg = re.sub(r"#888888", COLOR, svg, flags=re.I)
    if "linearGradient946" not in svg:
        return svg
    svg = re.sub(r"<image[^>]*/>", "", svg)
    svg = re.sub(r'<path d="m3\.9986 49\.737[^"]*" opacity="\.15"/>', "", svg)
    svg = re.sub(r'<path d="m8\.3528 16c[^"]*" opacity="\.05"/>', "", svg)
    svg = re.sub(r'(fill="#000000" opacity=")\.2"', r'\g<1>.14"', svg)

    if STYLE == "flat":
        svg = re.sub(r'<rect[^>]*url\(#linearGradient946\)[^>]*/>', "", svg)
        svg = re.sub(r'<path[^>]*fill="#ffffff" opacity="\.08"/>', "", svg)
    else:
        svg = svg.replace('y1="181.8" y2="200.07"', 'y1="200.07" y2="181.8"')
        svg = re.sub(r'(url\(#linearGradient946\)" opacity=")\.2"', r'\g<1>.14"', svg)
        svg = svg.replace('fill="#ffffff" opacity=".08"', 'fill="#ffffff" opacity=".20"')

    svg = re.sub(r'(<path d="[^"]*") opacity="\.15"/>',
                 r'\1 fill="#ffffff" opacity=".16"/>', svg)
    return svg

shutil.rmtree(DST, ignore_errors=True)
shutil.copytree(SRC, DST, symlinks=True)

for root, _, files in os.walk(DST):
    for name in files:
        path = os.path.join(root, name)
        if os.path.islink(path) or not name.endswith(".svg"):
            continue
        with open(path) as f:
            svg = f.read()
        new = transform(svg)
        if new != svg:
            with open(path, "w") as f:
                f.write(new)

# iconos del sidebar: symbolic de Adwaita (trazo fino, más sobrio)
ADW = "/usr/share/icons/Adwaita/symbolic"
THEME = os.path.dirname(DST)
targets = {
    "places":  os.path.join(THEME, "places", "symbolic"),
    "devices": os.path.join(THEME, "devices", "symbolic"),
}
for sub, dest in targets.items():
    src = os.path.join(ADW, sub)
    if not os.path.isdir(src):
        continue
    os.makedirs(dest, exist_ok=True)
    for name in os.listdir(src):
        if name.endswith("-symbolic.svg"):
            out = os.path.join(dest, name)
            if os.path.islink(out):
                os.remove(out)
            shutil.copy(os.path.join(src, name), out)
            xsi = os.path.join(dest, "xsi-" + name)
            if os.path.islink(xsi):
                os.remove(xsi)
            shutil.copy(os.path.join(src, name), xsi)

recent = "document-open-recent-symbolic.svg"
for root, _, files in os.walk(ADW):
    if recent in files:
        for alias in (recent, "xsi-" + recent, "folder-recent-symbolic.svg", "xsi-folder-recent-symbolic.svg"):
            out = os.path.join(targets["places"], alias)
            if os.path.islink(out):
                os.remove(out)
            shutil.copy(os.path.join(root, recent), out)
        break

# marcar los symbolic con clase "success" para poder colorearlos desde CSS
for dest in targets.values():
    for name in os.listdir(dest):
        path = os.path.join(dest, name)
        if not name.endswith(".svg") or os.path.islink(path):
            continue
        svg = open(path).read()
        svg = re.sub(r'<(path|rect|circle|ellipse|polygon)(?![^>]*class=)',
                     r'<\1 class="success"', svg)
        open(path, "w").write(svg)

subprocess.run(["gtk-update-icon-cache", "-f", os.path.dirname(DST)], capture_output=True)
print(f"[✓] carpetas {STYLE}: {COLOR}")
