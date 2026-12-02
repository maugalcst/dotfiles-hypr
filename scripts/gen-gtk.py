#!/usr/bin/env python3
import json, os, colorsys

with open(os.path.expanduser("~/.cache/wal/colors.json")) as f:
    wal = json.load(f)
c = wal["colors"]
fg = wal["special"]["foreground"]

def rgb(h):
    h = h.lstrip("#")
    return [int(h[i:i+2], 16) / 255 for i in (0, 2, 4)]

def hexc(r, g, b):
    return "#{:02x}{:02x}{:02x}".format(*(int(x * 255) for x in (r, g, b)))

def tone(h, sat=0.3, val=None, val_mult=1.0):
    """Ajusta saturación y brillo de un color pywal."""
    hh, s, v = colorsys.rgb_to_hsv(*rgb(h))
    v = val if val is not None else v * val_mult
    return hexc(*colorsys.hsv_to_rgb(hh, s * sat, min(v, 1.0)))

base = c["color4"]  # color de referencia para el tinte

colors = {
    # fondos: casi negros con tinte sutil del wallpaper
    "window_bg_color":    tone(base, sat=0.25, val=0.055),
    "view_bg_color":      tone(base, sat=0.25, val=0.045),
    "sidebar_bg_color":   tone(base, sat=0.25, val=0.07),
    "headerbar_bg_color": tone(base, sat=0.25, val=0.07),
    "card_bg_color":      tone(base, sat=0.25, val=0.09),
    "popover_bg_color":   tone(base, sat=0.25, val=0.08),
    "dialog_bg_color":    tone(base, sat=0.25, val=0.07),
    # texto
    "window_fg_color":    fg,
    "view_fg_color":      fg,
    "sidebar_fg_color":   fg,
    "headerbar_fg_color": fg,
    "popover_fg_color":   fg,
    # acento: selección, foco, botones activos
    "accent_bg_color":    tone(c["color6"], sat=0.55, val=0.45),
    "accent_color":       tone(c["color6"], sat=0.55, val=0.80),
    "accent_fg_color":    fg,
}

css = "/* generado por gen-gtk.py desde pywal — no editar a mano */\n"
css += "\n".join(f"@define-color {k} {v};" for k, v in colors.items())
css += "\n"


# líneas de separación oscuras (sidebar, toolbar, columnas)
SEP = tone(base, sat=0.25, val=0.07)
css += "@define-color borders " + SEP + ";\n"
css += """
separator, paned > separator {
    background-color: SEP;
    background-image: none;
    min-width: 1px;
    min-height: 1px;
}
.nemo-window .sidebar, .nemo-window placessidebar {
    border-right: 1px solid SEP;
}
.nemo-window toolbar, .nemo-window .primary-toolbar {
    border-bottom: 1px solid SEP;
    box-shadow: none;
}
.nemo-window treeview.view header button {
    border-color: SEP;
    box-shadow: none;
}
.nemo-window .sidebar treeview.view {
    padding-top: 5px;
    padding-bottom: 5px;
}
.nemo-window .sidebar treeview.view {
    -gtk-icon-palette: success ICON;
}
""".replace("SEP", SEP).replace("ICON", tone(c["color6"], sat=0.55, val=0.80))

out = os.path.expanduser("~/.config/gtk-3.0/gtk.css")
with open(out, "w") as f:
    f.write(css)
print("[✓] gtk.css generado")
