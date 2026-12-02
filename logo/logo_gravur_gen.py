"""Erzeugt cad/logo_gravur.scad: das ballGrip-Logo 'Kralle' als 2D-Polygone in mm (Mitte = 0,0, y nach oben)."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
OUT = sys.argv[1]
H_MM = float(sys.argv[2]) if len(sys.argv) > 2 else 44.0
_argv = sys.argv; sys.argv = [_argv[0], os.path.join(os.path.dirname(os.path.abspath(__file__)), "logo")]
import logo_gen as L        # schreibt dabei die Logo-SVGs neu in scratchpad/logo
sys.argv = _argv
from fontTools.pens.basePen import BasePen
from fontTools.pens.transformPen import TransformPen

class Flat(BasePen):
    def __init__(self, gs):
        super().__init__(gs); self.contours = []; self.cur = []
    def _moveTo(self, p): self.cur = [p]
    def _lineTo(self, p): self.cur.append(p)
    def _curveToOne(self, a, b, c):
        p0 = self.cur[-1]
        for i in range(1, 9):
            t = i / 8; u = 1 - t
            self.cur.append((u**3*p0[0]+3*u*u*t*a[0]+3*u*t*t*b[0]+t**3*c[0], u**3*p0[1]+3*u*u*t*a[1]+3*u*t*t*b[1]+t**3*c[1]))
    def _qCurveToOne(self, a, b):
        p0 = self.cur[-1]
        for i in range(1, 7):
            t = i / 6; u = 1 - t
            self.cur.append((u*u*p0[0]+2*u*t*a[0]+t*t*b[0], u*u*p0[1]+2*u*t*a[1]+t*t*b[1]))
    def _closePath(self):
        if len(self.cur) > 2: self.contours.append(self.cur)
        self.cur = []
    _endPath = _closePath


def glyph(font, ch, size, x, y):
    gs = font.getGlyphSet(); s = size / font["head"].unitsPerEm
    name = font.getBestCmap()[ord(ch)]
    pen = Flat(gs); gs[name].draw(TransformPen(pen, (s, 0, 0, -s, x, y)))
    return pen.contours, font["hmtx"][name][0] * s


def cubic(p0, a, b, c, n=24):
    return [((1-t)**3*p0[0]+3*(1-t)**2*t*a[0]+3*(1-t)*t*t*b[0]+t**3*c[0],
             (1-t)**3*p0[1]+3*(1-t)**2*t*a[1]+3*(1-t)*t*t*b[1]+t**3*c[1]) for t in [i/n for i in range(1, n+1)]]


def circle(cx, cy, r, n=72):
    return [(cx + r*math.cos(2*math.pi*i/n), cy + r*math.sin(2*math.pi*i/n)) for i in range(n)]


def thick_quad(p0, a, p1, w, n=30):
    pts = [((1-t)**2*p0[0]+2*(1-t)*t*a[0]+t*t*p1[0], (1-t)**2*p0[1]+2*(1-t)*t*a[1]+t*t*p1[1]) for t in [i/n for i in range(n+1)]]
    left, right = [], []
    for i, p in enumerate(pts):
        q0 = pts[max(0, i-1)]; q1 = pts[min(n, i+1)]
        dx, dy = q1[0]-q0[0], q1[1]-q0[1]; l = math.hypot(dx, dy)
        nx, ny = -dy/l*w/2, dx/l*w/2
        left.append((p[0]+nx, p[1]+ny)); right.append((p[0]-nx, p[1]-ny))
    return left + right[::-1]


# --- Logo 'Kralle' in SVG-Einheiten (wie logo_gen.py)
size = 96
words = []
cx = 0.0
for ch in "Ball":
    c, adv = glyph(L.reg, ch, size, cx, 0); words += c; cx += adv
cx += size * 0.02
idot = None
for ch in "Grıp":
    c, adv = glyph(L.bold, ch, size, cx, 0); words += c
    if ch == "ı":
        x0, y0, x1, y1 = L.bounds(L.bold, "i", size); r = size * 0.1
        idot = (cx + (x0 + x1) / 2, -y1 + r * 0.9, r)
    cx += adv
ww = cx
W2 = max(260, ww + 40)
tx_text, ty_text = (W2 - ww) / 2, 285
tx_sym = (W2 - 200) / 2
words = [[(x + tx_text, y + ty_text) for x, y in c] for c in words]
idot = (idot[0] + tx_text, idot[1] + ty_text, idot[2])

S = lambda pts: [(x + tx_sym, y) for x, y in pts]
ball = S(circle(100, 126, 44))
r = 44; bx, by = 100, 126; w = 0.11 * r
seams = [S(thick_quad((bx-r*0.95, by-r*0.62), (bx-r*0.28, by), (bx-r*0.95, by+r*0.62), w)),
         S(thick_quad((bx+r*0.95, by-r*0.62), (bx+r*0.28, by), (bx+r*0.95, by+r*0.62), w))]
hub = [S([(56, 12), (144, 12), (144, 34), (56, 34)]), S([(92, 30), (108, 30), (108, 46), (92, 46)]), S(circle(100, 44, 9, 36))]
def rot(pts, ang, cx, cy):
    a = math.radians(ang); c, s_ = math.cos(a), math.sin(a)
    return [(cx + (x-cx)*c - (y-cy)*s_, cy + (x-cx)*s_ + (y-cy)*c) for x, y in pts]
claws = [S(rot([(86, 40)] + cubic((86, 40), (40, 58), (30, 150), (94, 178)) + cubic((94, 178), (52, 152), (48, 84), (98, 50)), L.OFFEN, 92, 44)),
         S(rot([(114, 40)] + cubic((114, 40), (160, 58), (170, 150), (106, 178)) + cubic((106, 178), (148, 152), (152, 84), (102, 50)), -L.OFFEN, 108, 44))]
dot = circle(idot[0], idot[1], idot[2], 36)

allpts = [p for c in words + [ball] + hub + claws for p in c]
xmin = min(p[0] for p in allpts); xmax = max(p[0] for p in allpts)
ymin = min(p[1] for p in allpts); ymax = max(p[1] for p in allpts)
k = H_MM / (ymax - ymin)
mx, my = (xmin + xmax) / 2, (ymin + ymax) / 2
T = lambda c: [((x - mx) * k, (my - y) * k) for x, y in c]   # mm, y nach oben


def poly(c):
    return "polygon([" + ",".join("[%.3f,%.3f]" % p for p in T(c)) + "]);"


def poly_evenodd(cs):
    pts, paths, i = [], [], 0
    for c in cs:
        t = T(c); pts += t; paths.append(list(range(i, i + len(t)))); i += len(t)
    return "polygon(points=[" + ",".join("[%.3f,%.3f]" % p for p in pts) + "], paths=" + str(paths) + ");"


with open(OUT, "w") as f:
    f.write("// ballGrip-Logo 'Kralle' als Gravur, erzeugt aus logo/ballgrip_kralle.svg (Schrift: Outfit, SIL OFL).\n")
    f.write("// Masse in mm, Mitte bei 0,0, y zeigt nach oben. Groesse: %.1f x %.1f mm\n" % ((xmax - xmin) * k, H_MM))
    f.write("logo_w = %.2f;\nlogo_hoehe = %.2f;\n" % ((xmax - xmin) * k, H_MM))
    f.write("module logo_schrift() { %s }\n" % poly_evenodd(words))
    f.write("module logo_krallen() { %s }\n" % " ".join(poly(c) for c in claws + hub))
    f.write("module logo_ball() { %s }\n" % poly(ball))
    f.write("module logo_naehte() { %s }\n" % " ".join(poly(c) for c in seams))
    f.write("module logo_ipunkt() { %s }\n" % poly(dot))
    f.write("""// Steg zwischen Krallen und Ball, damit sie in einer Farbe nicht verschmelzen
module logo_2d(steg=0.6) union(){
    logo_schrift(); logo_krallen(); logo_ipunkt();
    difference(){ logo_ball(); offset(r=steg) logo_krallen(); logo_naehte(); }
}
""")
print("Logo %.1f x %.1f mm, Schrift-Konturen %d" % ((xmax - xmin) * k, H_MM, len(words)))
