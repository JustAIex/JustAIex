# Benoetigt fontTools und die Schrift Outfit (npm-Paket @fontsource/outfit) im Ordner font/ neben diesem Skript.
"""Erzeugt die ballGrip-Logo-Entwuerfe als SVG (Schrift als Pfade, keine Schriftdatei noetig)."""
import os, sys
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.boundsPen import BoundsPen

FONTS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "font/node_modules/@fontsource/outfit/files")
OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)

INK, BALL, CLAW, SEAM = "#14202E", "#D4E52B", "#E2552F", "#FFFFFF"
OFFEN = 24   # Oeffnungswinkel der Krallen im Logo "Kralle" (Grad)
INK_D, CLAW_D = "#F2F5F8", "#FF6B45"   # Varianten fuer dunklen Hintergrund

reg = TTFont(os.path.join(FONTS, "outfit-latin-400-normal.woff"))
bold = TTFont(os.path.join(FONTS, "outfit-latin-700-normal.woff"))


def glyph_path(font, ch, size, x, y):
    gs = font.getGlyphSet(); upm = font["head"].unitsPerEm; s = size / upm
    name = font.getBestCmap()[ord(ch)]
    pen = SVGPathPen(gs)
    gs[name].draw(TransformPen(pen, (s, 0, 0, -s, x, y)))
    return pen.getCommands(), font["hmtx"][name][0] * s


def bounds(font, ch, size):
    gs = font.getGlyphSet(); s = size / font["head"].unitsPerEm
    bp = BoundsPen(gs); gs[font.getBestCmap()[ord(ch)]].draw(bp)
    return [v * s for v in bp.bounds]


def ball(cx, cy, r, seam_w=None):
    """Tennisball mit den zwei typischen Naehten."""
    w = seam_w or r * 0.11
    k = r * 0.62
    return (f'<g><circle cx="{cx:.2f}" cy="{cy:.2f}" r="{r:.2f}" fill="{BALL}"/>'
            f'<clipPath id="c{cx:.0f}{cy:.0f}"><circle cx="{cx:.2f}" cy="{cy:.2f}" r="{r:.2f}"/></clipPath>'
            f'<g clip-path="url(#c{cx:.0f}{cy:.0f})" fill="none" stroke="{SEAM}" stroke-width="{w:.2f}" stroke-linecap="round">'
            f'<path d="M{cx-r*0.95:.2f} {cy-r*0.62:.2f} Q{cx-r*0.28:.2f} {cy:.2f} {cx-r*0.95:.2f} {cy+r*0.62:.2f}"/>'
            f'<path d="M{cx+r*0.95:.2f} {cy-r*0.62:.2f} Q{cx+r*0.28:.2f} {cy:.2f} {cx+r*0.95:.2f} {cy+r*0.62:.2f}"/></g></g>')


def wordmark(x, y, size, ink=INK, claw=CLAW):
    """'ball' normal, 'Grip' fett, i-Punkt als Tennisball. y = Grundlinie. Gibt (svg, breite) zurueck."""
    parts, cx = [], x
    for ch in "Ball":
        d, adv = glyph_path(reg, ch, size, cx, y); parts.append(f'<path d="{d}" fill="{ink}"/>'); cx += adv
    cx += size * 0.02
    for ch in "Grıp":
        d, adv = glyph_path(bold, ch, size, cx, y); parts.append(f'<path d="{d}" fill="{claw}"/>')
        if ch == "ı":
            x0, y0, x1, y1 = bounds(bold, "i", size)
            r = size * 0.1
            parts.append(ball(cx + (x0 + x1) / 2, y - y1 + r * 0.9, r))
        cx += adv
    return "".join(parts), cx - x


import math

def claw_arc(a0, sweep=62, cx=100, cy=100, r0=60, dr=17, w0=9.5):
    """Kralle, die sich am Ball entlang legt: dick am Ansatz, Spitze biegt sich ueber den Ball."""
    out, inn = [], []
    n = 40
    for i in range(n + 1):
        t = i / n
        a = math.radians(a0 + sweep * t)
        rc = r0 - dr * t ** 2.2
        w = w0 * (1 - t) ** 0.85 + 0.4
        out.append((cx + (rc + w) * math.cos(a), cy + (rc + w) * math.sin(a)))
        inn.append((cx + (rc - w) * math.cos(a), cy + (rc - w) * math.sin(a)))
    a = math.radians(a0); rb = r0
    base = (cx + (rb) * math.cos(a) - w0 * math.sin(a) * -0.0, cy + rb * math.sin(a))
    pts = out + inn[::-1]
    d = "M" + " L".join(f"{x:.2f} {y:.2f}" for x, y in pts)
    # runder Ansatz
    bx, by = cx + r0 * math.cos(a), cy + r0 * math.sin(a)
    return f'<path d="{d} Z" fill="{CLAW}"/><circle cx="{bx:.2f}" cy="{by:.2f}" r="{w0 + 0.4:.2f}" fill="{CLAW}"/>'


def symbol_bluete(tx=0, ty=0, scale=1.0):
    g = [ball(100, 100, 47)]
    for k in range(4):
        g.append(claw_arc(-135 + 90 * k))
    return f'<g transform="translate({tx} {ty}) scale({scale})">{"".join(g)}</g>'


def symbol_kralle(tx=0, ty=0, scale=1.0, ink=INK):
    g = [ball(100, 126, 44),
         f'<rect x="56" y="12" width="88" height="22" rx="8" fill="{ink}"/>',
         f'<rect x="92" y="30" width="16" height="16" fill="{ink}"/>',
         f'<path transform="rotate({OFFEN} 92 44)" d="M86 40 C40 58 30 150 94 178 C52 152 48 84 98 50 Z" fill="{CLAW}"/>',
         f'<path transform="rotate({-OFFEN} 108 44)" d="M114 40 C160 58 170 150 106 178 C148 152 152 84 102 50 Z" fill="{CLAW}"/>',
         f'<circle cx="100" cy="44" r="9" fill="{ink}"/>']
    return f'<g transform="translate({tx} {ty}) scale({scale})">{"".join(g)}</g>'


def svg(w, h, body, bg=None):
    rect = f'<rect width="{w}" height="{h}" fill="{bg}"/>' if bg else ""
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w:.0f} {h:.0f}" width="{w:.0f}" height="{h:.0f}">{rect}{body}</svg>\n'


def save(name, content):
    open(os.path.join(OUT, name), "w").write(content)


# 1 Blüte: Symbol + Schriftzug nebeneinander
wm, ww = wordmark(0, 0, 110)
W = 200 + 30 + ww + 20
W = 190 + 28 + ww + 16
save("ballgrip_bluete.svg", svg(W, 190, symbol_bluete(-37, -37, 1.32) + f'<g transform="translate(218 133)">{wm}</g>'))
save("ballgrip_symbol_bluete.svg", svg(150, 150, symbol_bluete(-25, -25, 1.0)))
# 2 Kralle: Symbol oben, Schriftzug darunter
wm2, ww2 = wordmark(0, 0, 96)
W2 = max(260, ww2 + 40)
save("ballgrip_kralle.svg", svg(W2, 310, symbol_kralle((W2 - 200) / 2, 0) + f'<g transform="translate({(W2 - ww2) / 2:.1f} 285)">{wm2}</g>'))
save("ballgrip_symbol_kralle.svg", svg(200, 190, symbol_kralle()))
# 3 Wortmarke allein
wm3, ww3 = wordmark(0, 0, 140)
save("ballgrip_wortmarke.svg", svg(ww3 + 30, 150, f'<g transform="translate(15 118)">{wm3}</g>'))
# dunkle Varianten fuer die Vorschau
wmd, _ = wordmark(0, 0, 110, INK_D, CLAW_D)
save("ballgrip_bluete_dunkel.svg", svg(W, 190, symbol_bluete(-37, -37, 1.32) + f'<g transform="translate(218 133)">{wmd}</g>'))
print("ok", W, W2, ww3)
