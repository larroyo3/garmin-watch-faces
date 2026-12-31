#!/usr/bin/env python3
"""Contours en polygones (main, 6, 7) et génération de six-sept/partage/Formes.mc. Usage : python3 outils/formes.py"""
import math, os

from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.ttLib.removeOverlaps import removeOverlaps
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

ICI = os.path.dirname(os.path.abspath(__file__))


def courbe(depart, segments, n=7):
    """Aplatit des courbes de Bézier (quadratiques ou cubiques) en points."""
    pts = [depart]
    for s in segments:
        p = [pts[-1], *s]
        for i in range(1, n + 1):
            t = i / n
            q = p
            while len(q) > 1:
                q = [((1 - t) * a[0] + t * b[0], (1 - t) * a[1] + t * b[1]) for a, b in zip(q, q[1:])]
            pts.append(q[0])
    return pts


def ellipse(cx, cy, rx, ry, rot, n=16):
    c, s = math.cos(rot), math.sin(rot)
    return [(cx + rx * math.cos(a) * c - ry * math.sin(a) * s, cy + rx * math.cos(a) * s + ry * math.sin(a) * c)
            for a in (i * 2 * math.pi / n for i in range(n))]


# Main paume vers le haut, doigts vers +x, poignet en x = -40
MAIN = courbe((-40, -8), [((-20, -8), (-12, 4), (8, 3)), ((24, 2), (34, -11), (50, -18)), ((62, -22), (66, -9), (56, 2)),
                          ((40, 18), (20, 30), (-6, 31)), ((-22, 31), (-30, 26), (-40, 25))])


def alleger(pts, maxi):
    """Retire un à un les points les moins utiles (aire du triangle avec leurs voisins)."""
    pts = list(pts)
    aire = lambda i: abs((pts[i][0] - pts[i - 1][0]) * (pts[(i + 1) % len(pts)][1] - pts[i - 1][1])
                         - (pts[(i + 1) % len(pts)][0] - pts[i - 1][0]) * (pts[i][1] - pts[i - 1][1]))
    while len(pts) > maxi:
        pts.pop(min(range(len(pts)), key=aire))
    return pts


def contours(c, n=6):
    """Contours d'un chiffre de Nunito Black, centrés, pour une taille de police de 1."""
    f = TTFont(os.path.join(ICI, "polices", "Nunito.ttf"))
    f = instantiateVariableFont(f, {"wght": 900})
    removeOverlaps(f, [f.getBestCmap()[ord(c)]])  # sinon les croisements du contour laissent des trous
    jeu, nom, em = f.getGlyphSet(), f.getBestCmap()[ord(c)], f["head"].unitsPerEm
    stylo = DecomposingRecordingPen(jeu)
    jeu[nom].draw(stylo)
    largeur, res, cur = jeu[nom].width, [], []
    for op, a in stylo.value:
        if op == "moveTo":
            cur = [a[0]]
        elif op == "lineTo":
            cur.append(a[0])
        elif op == "qCurveTo":
            for i in range(len(a) - 1):
                fin = a[i + 1] if i == len(a) - 2 else ((a[i][0] + a[i + 1][0]) / 2, (a[i][1] + a[i + 1][1]) / 2)
                cur = cur[:-1] + courbe(cur[-1], [(a[i], fin)], n)
        elif op == "closePath":
            if cur[0] == cur[-1]:
                cur.pop()
            res.append([((x - largeur / 2) / em, -y / em + .3525) for x, y in cur])
    return res


if __name__ == "__main__":
    six, sept = contours("6"), contours("7")
    tables = {"MAIN": (MAIN, 1), "POUCE": (ellipse(-16, -9, 18, 8.5, -.55), 1),
              "PLI": (courbe((16, 15), [((34, 8), (47, -4))], 5), 1),
              "SIX": (alleger(max(six, key=len), 60), 4), "TROU": (alleger(min(six, key=len), 26), 4),
              "SEPT": (alleger(sept[0], 40), 4)}
    with open(os.path.join(ICI, "..", "six-sept", "partage", "Formes.mc"), "w") as f:
        f.write("import Toybox.Graphics;\nimport Toybox.Lang;\nimport Toybox.Math;\n\n"
                "//! Contours générés par outils/formes.py : x0, y0, x1, y1...\nmodule Formes {\n")
        for nom, (pts, d) in tables.items():
            assert len(pts) <= 64, nom  # limite de fillPolygon
            v = ", ".join(f"{c:.{d}f}" for p in pts for c in p)
            f.write(f"    const {nom} = [{v}] as Array<Float>;\n")
        f.write("""
    //! Place un contour en (x, y) : rotation, puis échelle (sx négatif = miroir)
    function placer(p as Array<Float>, x as Numeric, y as Numeric, sx as Numeric, sy as Numeric, rot as Numeric) as Array<Graphics.Point2D> {
        var co = Math.cos(rot);
        var si = Math.sin(rot);
        var r = new [p.size() / 2] as Array<Graphics.Point2D>;
        for (var i = 0; i < r.size(); i++) {
            var a = p[2 * i];
            var b = p[2 * i + 1];
            r[i] = [x + sx * (a * co - b * si), y + sy * (a * si + b * co)];
        }
        return r;
    }
}
""")
