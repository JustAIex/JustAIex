#!/usr/bin/env python3
"""Legt die Druckteile auf Druckplatten und schreibt sie als 3MF-Dateien nach druck/.

3MF oeffnet jeder gaengige Slicer (Bambu Studio, PrusaSlicer, OrcaSlicer, Cura).
Jedes Teil bleibt ein eigenes Objekt mit Namen, schon in Drucklage gedreht.
Material: PLA. Rendert ausserdem bilder/07_druckplatte.png, wenn openscad und xvfb-run da sind.

Aufruf:  python3 cad/platten.py          (vorher cad/export.sh fuer aktuelle STL-Dateien)
"""
import os, struct, subprocess, sys, tempfile, zipfile
from xml.sax.saxutils import escape

HERE = os.path.dirname(os.path.abspath(__file__))
STL = os.path.join(HERE, "..", "stl")
OUT = os.path.join(HERE, "..", "druck")
BED = 220.0     # Plattenmitte liegt bei BED/2; passt auf Druckbetten ab etwa 22 x 22 cm
GAP = 6.0       # Mindestabstand zwischen den Teilen


def load_stl(name):
    d = open(os.path.join(STL, name + ".stl"), "rb").read()
    n = struct.unpack("<I", d[80:84])[0]
    return [struct.unpack("<9f", d[84 + i * 50 + 12: 84 + i * 50 + 48]) for i in range(n)]


def rot_z(tris, quarter):
    """Dreht um die z-Achse in 90-Grad-Schritten."""
    def r(x, y):
        for _ in range(quarter % 4):
            x, y = -y, x
        return x, y
    out = []
    for t in tris:
        p = []
        for i in range(3):
            x, y = r(t[3 * i], t[3 * i + 1])
            p += [x, y, t[3 * i + 2]]
        out.append(p)
    return out


def indexed(tris):
    """Doppelte Punkte zusammenfassen, auf (0,0,0) verschieben."""
    mn = [min(t[i + k] for t in tris for i in (0, 3, 6)) for k in range(3)]
    idx, verts, faces = {}, [], []
    for t in tris:
        f = []
        for i in (0, 3, 6):
            key = tuple(round(t[i + k] - mn[k], 4) for k in range(3))
            if key not in idx:
                idx[key] = len(verts)
                verts.append(key)
            f.append(idx[key])
        if len(set(f)) == 3:
            faces.append(f)
    size = [max(v[k] for v in verts) for k in range(3)]
    return verts, faces, size


def check_mesh(name, verts, faces):
    """Geschlossen und richtig orientiert: jede Kante genau einmal in jede Richtung."""
    edges = {}
    for a, b, c in faces:
        for e in ((a, b), (b, c), (c, a)):
            edges[e] = edges.get(e, 0) + 1
    bad = sum(1 for e, n in edges.items() if n != 1 or edges.get((e[1], e[0])) != 1)
    vol = 0.0
    for a, b, c in faces:
        (x1, y1, z1), (x2, y2, z2), (x3, y3, z3) = verts[a], verts[b], verts[c]
        vol += (x1 * (y2 * z3 - y3 * z2) - x2 * (y1 * z3 - y3 * z1) + x3 * (y1 * z2 - y2 * z1)) / 6
    if bad or vol <= 0:
        sys.exit("FEHLER in %s: %d offene/falsche Kanten, Volumen %.1f" % (name, bad, vol))
    return vol


def overhang(verts, faces):
    """Flaeche, die steiler als 45 Grad nach unten zeigt und nicht auf dem Bett liegt (mm2)."""
    area = 0.0
    for a, b, c in faces:
        p, q, r = verts[a], verts[b], verts[c]
        u = [q[k] - p[k] for k in range(3)]
        v = [r[k] - p[k] for k in range(3)]
        n = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]]
        ln = sum(x * x for x in n) ** 0.5
        if ln and n[2] / ln < -0.7071 and min(p[2], q[2], r[2]) > 0.3:
            area += ln / 2
    return area


# Teile: (Anzeigename, STL-Datei, Vierteldrehungen um z, x, y der linken unteren Ecke)
PLATTEN = {
    "ballgreifer_druckplatte": [
        ("Gehäuse",          "gehaeuse", 0,   0.0,   0.0),
        ("Elektronikträger", "deck",     0,  78.0,   0.0),
        ("Koppelstange",     "koppel",   0,  78.0,  46.8),
        ("Anschlagring",     "anschlag", 0,   0.0,  70.0),
        ("Schieber",         "spule",    0,  40.0,  70.0),
        ("Knopfschelle oben", "taster",  1,  72.2,  70.0),
        ("Knopfschelle unten", "knopf_unten", 0, 159.2, 80.0),
        ("Kralle 1",         "kralle",   0,   0.0, 110.0),
        ("Kralle 2",         "kralle",   0,  39.8, 110.0),
        ("Kralle 3",         "kralle",   0,  79.6, 110.0),
        ("Kralle 4",         "kralle",   0, 119.4, 110.0),
        ("Sattel",           "sattel",   1, 155.5,   0.0),
        ("Servo-Halteplatte", "servo_halter", 0, 192.2, 80.0),
    ],
}
FARBEN = {"gehaeuse": "SlateGray", "deck": "Tan", "koppel": "Crimson", "anschlag": "DimGray", "spule": "Orange",
          "taster": "LightSlateGray", "kralle": "Tomato", "sattel": "DarkCyan", "servo_halter": "Gold", "knopf_unten": "LightSlateGray"}


def vorschau(objs):
    """Bild der Druckplatte rendern (optional)."""
    zeilen = ['color("Gainsboro") translate([0,0,-1]) cube([%g,%g,1]);' % (BED, BED),
              'color("DarkGray") for(i=[0:20:%g]) { translate([i-0.3,0,0]) cube([0.6,%g,0.05]); translate([0,i-0.3,0]) cube([%g,0.6,0.05]); }' % (BED, BED, BED)]
    for name, verts, faces, tx, ty, stl in objs:
        pts = ",".join("[%g,%g,%g]" % v for v in verts)
        fs = ",".join("[%d,%d,%d]" % (f[0], f[2], f[1]) for f in faces)
        zeilen.append('color("%s") translate([%.3f,%.3f,0]) polyhedron([%s],[%s]);' % (FARBEN[stl], tx, ty, pts, fs))
    d = tempfile.mkdtemp(); scad = os.path.join(d, "platte.scad")
    open(scad, "w").write("\n".join(zeilen))
    bild = os.path.join(HERE, "..", "bilder", "07_druckplatte.png")
    try:
        subprocess.run(["xvfb-run", "-a", "openscad", "--imgsize=1600,1400", "--colorscheme=Tomorrow", "--projection=perspective",
                        "--camera=%g,%g,0,28,0,0,560" % (BED / 2, BED / 2 + 2), "-o", bild, scad], check=True, capture_output=True)
        print("Vorschau: bilder/07_druckplatte.png")
    except (OSError, subprocess.CalledProcessError):
        print("Vorschau uebersprungen (openscad/xvfb-run fehlt)")


def write_3mf(path, title, objs):
    res, build = [], []
    for i, (name, verts, faces, tx, ty, _) in enumerate(objs, 1):
        vs = "".join('<vertex x="%g" y="%g" z="%g"/>' % v for v in verts)
        fs = "".join('<triangle v1="%d" v2="%d" v3="%d"/>' % tuple(f) for f in faces)
        res.append('<object id="%d" name="%s" type="model"><mesh><vertices>%s</vertices><triangles>%s</triangles></mesh></object>'
                   % (i, escape(name), vs, fs))
        build.append('<item objectid="%d" transform="1 0 0 0 1 0 0 0 1 %.3f %.3f 0"/>' % (i, tx, ty))
    model = ('<?xml version="1.0" encoding="UTF-8"?>\n'
             '<model unit="millimeter" xml:lang="de-DE" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02">'
             '<metadata name="Title">%s</metadata><metadata name="Application">cad/platten.py</metadata>'
             '<resources>%s</resources><build>%s</build></model>' % (escape(title), "".join(res), "".join(build)))
    types = ('<?xml version="1.0" encoding="UTF-8"?>\n'
             '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
             '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
             '<Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/></Types>')
    rels = ('<?xml version="1.0" encoding="UTF-8"?>\n'
            '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
            '<Relationship Target="/3D/3dmodel.model" Id="rel0" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/></Relationships>')
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml", types)
        z.writestr("_rels/.rels", rels)
        z.writestr("3D/3dmodel.model", model)


def main():
    os.makedirs(OUT, exist_ok=True)
    cache = {}
    for plate, parts in PLATTEN.items():
        boxes, objs = [], []
        for name, stl, quarter, x, y in parts:
            key = (stl, quarter)
            if key not in cache:
                v, f, size = indexed(rot_z(load_stl(stl), quarter))
                cache[key] = (v, f, size, check_mesh(stl, v, f), overhang(v, f))
            v, f, size, vol, ovh = cache[key]
            boxes.append((name, x, y, x + size[0], y + size[1], size[2]))
            objs.append([name, v, f, x, y, stl])
        # Abstaende pruefen
        for i in range(len(boxes)):
            for j in range(i + 1, len(boxes)):
                a, b = boxes[i], boxes[j]
                if a[1] < b[3] + GAP - 0.05 and b[1] < a[3] + GAP - 0.05 and a[2] < b[4] + GAP - 0.05 and b[2] < a[4] + GAP - 0.05:
                    sys.exit("FEHLER: %s und %s liegen zu dicht" % (a[0], b[0]))
        # Gruppe auf die Plattenmitte schieben
        w = max(b[3] for b in boxes); h = max(b[4] for b in boxes)
        dx, dy = BED / 2 - w / 2, BED / 2 - h / 2
        for o in objs:
            o[3] += dx; o[4] += dy
        write_3mf(os.path.join(OUT, plate + ".3mf"), plate, objs)
        vorschau(objs)
        print("%s.3mf: %d Teile, Platzbedarf %.0f x %.0f mm, hoechstes Teil %.0f mm"
              % (plate, len(objs), w, h, max(b[5] for b in boxes)))
    print("\nGrobe Pruefung auf Ueberhaenge (> 45 Grad, nicht auf dem Bett):")
    for (stl, q), (v, f, size, vol, ovh) in sorted(cache.items()):
        print("  %-9s Volumen %7.1f cm3   Ueberhangflaeche %6.0f mm2" % (stl, vol / 1000, ovh))


if __name__ == "__main__":
    main()
