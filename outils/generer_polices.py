#!/usr/bin/env python3
"""Génère les polices bitmap (.fnt + .png) des deux cadrans. Usage : python3 outils/generer_polices.py  (nécessite Pillow, fonttools et skia-pathops)"""
import math, os
from PIL import Image, ImageDraw, ImageFont

import formes

ICI = os.path.dirname(os.path.abspath(__file__))
RACINE = os.path.dirname(ICI)
TTF = os.path.join(ICI, "polices")
SS = 4  # suréchantillonnage


def police(nom, poids, cap):
    """Police dont les chiffres font `cap` pixels de haut (à l'échelle SS)."""
    def ouvrir(t):
        f = ImageFont.truetype(os.path.join(TTF, nom), t)
        try:
            axes = f.get_variation_axes()
        except OSError:  # police sans graisse variable
            return f
        noms = [a["name"].decode() if isinstance(a["name"], bytes) else a["name"] for a in axes]
        f.set_variation_by_axes([poids if n == "Weight" else a["default"] for a, n in zip(axes, noms)])
        return f
    b = ouvrir(1000).getbbox("H", anchor="ls")
    return ouvrir(round(cap * SS * 1000 / -b[1]))


def ecrire(dossier, nom, glyphes, hauteur):
    """glyphes : {caractère: (image L à la taille finale, avance)}, chaque image a `hauteur` de haut."""
    L, x, y, hl, places = 512, 1, 1, 0, []
    for c, (im, av) in glyphes.items():
        bb = im.getbbox() or (0, 0, 1, 1)
        g = im.crop(bb)
        if x + g.width + 1 > L:
            x, y, hl = 1, y + hl + 1, 0
        places.append((c, g, x, y, bb[0], bb[1], av))
        x += g.width + 1
        hl = max(hl, g.height)
    H = y + hl + 1
    page = Image.new("L", (L, H), 0)
    lignes = []
    for c, g, gx, gy, ox, oy, av in places:
        page.paste(g, (gx, gy))
        lignes.append(f"char id={ord(c)} x={gx} y={gy} width={g.width} height={g.height} "
                      f"xoffset={ox - DECAL} yoffset={oy} xadvance={av} page=0 chnl=15")
    d = os.path.join(RACINE, dossier, "resources", "fonts")
    page.save(os.path.join(d, nom + ".png"))
    with open(os.path.join(d, nom + ".fnt"), "w") as f:
        f.write(f'info face="{nom}" size={hauteur} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=1 aa=1 '
                f'padding=0,0,0,0 spacing=1,1 outline=0\n'
                f'common lineHeight={hauteur} base={hauteur} scaleW={L} scaleH={H} pages=1 packed=0\n'
                f'page id=0 file="{nom}.png"\nchars count={len(lignes)}\n' + "\n".join(lignes) + "\n")


DECAL = 0


def texte(dossier, nom, ttf, poids, cap, chars, marge, espace=0):
    global DECAL
    DECAL = 6
    f = police(ttf, poids, cap)
    h = cap + 2 * marge
    out = {}
    for c in chars:
        av = f.getlength(c) / SS + espace
        im = Image.new("L", ((round(av) + 2 * DECAL) * SS, h * SS), 0)
        ImageDraw.Draw(im).text(((DECAL + espace / 2) * SS, (marge + cap) * SS), c, font=f, fill=255, anchor="ls")
        out[c] = (im.resize((im.width // SS, h), Image.LANCZOS), round(av))
    ecrire(dossier, nom, out, h)
    DECAL = 0


def texte_incline(dossier, nom, ttf, poids, cap, chars, angle):
    """Glyphes tournés dans des cases carrées : on les pose un par un le long de la diagonale."""
    f = police(ttf, poids, cap)
    n = int(cap * 1.9) // 2 * 2
    out, avances = {}, {}
    for c in chars:
        im = Image.new("L", (n * SS, n * SS), 0)
        ImageDraw.Draw(im).text((n * SS / 2, (n + cap) * SS / 2), c, font=f, fill=255, anchor="ms")
        out[c] = (im.rotate(angle, Image.BICUBIC).resize((n, n), Image.LANCZOS), n)
        avances[c] = round(f.getlength(c) / SS, 1)
    ecrire(dossier, nom, out, n)
    return avances


def mdi(code, n, echelle=1.0):
    im = Image.new("L", (n * SS, n * SS), 0)
    f = ImageFont.truetype(os.path.join(TTF, "MDI.ttf"), round(n * SS * echelle))
    g = Image.new("L", (n * SS * 2, n * SS * 2), 0)
    ImageDraw.Draw(g).text((n * SS // 2, n * SS // 2), chr(code), font=f, fill=255)
    g = g.crop(g.getbbox())
    im.paste(g, ((im.width - g.width) // 2, (im.height - g.height) // 2))
    return im


def soleil(n):
    k = n * SS
    im = Image.new("L", (k, k), 0)
    d = ImageDraw.Draw(im)
    c = k / 2
    d.ellipse((c - k * .27, c - k * .27, c + k * .27, c + k * .27), fill=255)
    for i in range(14):
        a = i * 2 * math.pi / 14
        d.line((c + math.cos(a) * k * .25, c + math.sin(a) * k * .25, c + math.cos(a) * k * .48, c + math.sin(a) * k * .48),
               fill=255, width=round(k * .055))
    return im


def stress(n):
    k = n * SS
    im = Image.new("L", (k, k), 0)
    d = ImageDraw.Draw(im)
    cx, cy, r = k * .5, k * .52, k * .32
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=255)
    d.rounded_rectangle((cx - r * .55, cy + r * .5, cx + r * .55, k * .99), radius=k * .08, fill=255)
    for i in range(400):  # spirale évidée
        t = i / 399
        a, q = t * 2 * math.pi * 2.3, r * .78 * t
        x, y, e = cx + math.cos(a) * q, cy + math.sin(a) * q, k * .024
        d.ellipse((x - e, y - e, x + e, y + e), fill=0)
    e = round(k * .05)
    d.line((k * .04, k * .12, k * .16, k * .26), fill=255, width=e)
    d.line((k * .16, k * .03, k * .27, k * .16), fill=255, width=e)
    d.line([(k * .86, k * .0), (k * .78, k * .13), (k * .92, k * .13), (k * .84, k * .27)], fill=255, width=e, joint="curve")
    return im


def icones(dossier, nom, n, table):
    ecrire(dossier, nom, {c: (im.resize((n, n), Image.LANCZOS), n) for c, im in table.items()}, n)


def lignes(n, traits, epaisseur):
    """Traits à bouts ronds (listes de points en pixels) dans une case de n x n."""
    im = Image.new("L", (n * SS, n * SS), 0)
    d = ImageDraw.Draw(im)
    r = epaisseur * SS / 2
    for t in traits:
        q = [(x * SS, y * SS) for x, y in t]
        d.line(q, fill=255, width=round(2 * r), joint="curve")
        for x, y in q:
            d.ellipse((x - r, y - r, x + r, y + r), fill=255)
    return im


def neon():
    """Chiffres et mains en tubes : halo, tube et coeur, en couches superposables."""
    n, m = 190, 95
    fermer = lambda p: p + [p[0]]
    chiffres = {c: [fermer([(m + x * 112, m + y * 112) for x, y in t]) for t in formes.contours(c)] for c in "67"}
    main = [(-98, 54), *formes.MAIN, (-76, 80)]
    pouce = formes.courbe((-28, 2), [((-18, -20), (0, -15))])
    place = lambda pts, sens: [(m + sens * 1.08 * (x + 20), m + 1.08 * (y - 28)) for x, y in pts]
    glyphes = {**chiffres, "G": [place(main, -1), place(pouce, -1)], "D": [place(main, 1), place(pouce, 1)]}
    # La montre n'a que quelques niveaux de transparence : le halo est fait de trois traits pleins, du plus large au plus fin
    for i, e in enumerate((25, 18, 12)):
        icones("six-sept/neon", f"halo{i + 1}", n, {c: lignes(n, t, e) for c, t in glyphes.items()})
    icones("six-sept/neon", "tube", n, {c: lignes(n, t, 5.5) for c, t in glyphes.items()})
    icones("six-sept/neon", "coeur", n, {c: lignes(n, t, 2.2) for c, t in glyphes.items()})


def foule():
    """Mains levées en silhouette, trois tailles (une par rangée)."""
    n = 230
    for i, k in enumerate((.62, .76, .92)):
        table = {}
        for c, sens in (("G", -1), ("D", 1)):
            im = Image.new("L", (n * SS, n * SS), 0)
            d = ImageDraw.Draw(im)
            p = lambda pts: [((n / 2 + sens * k * x) * SS, (50 + k * y) * SS) for x, y in pts]
            d.polygon(p([(-63, 2), (-58, -8), (-40, -8), (-30, 25), (-23, 30), (-5, 230), (-47, 230)]), fill=255)
            d.polygon(p(formes.MAIN), fill=255)
            d.polygon(p(formes.ellipse(-16, -9, 18, 8.5, -.55)), fill=255)
            d.line(p(formes.courbe((16, 15), [((34, 8), (47, -4))])), fill=165, width=round(3 * k * SS), joint="curve")
            table[c] = im
        icones("six-sept/foule", f"rang{i + 1}", n, table)


CHIFFRES = "0123456789"
MAJ = "ABCDEFGHIJKLMNOPQRSTUVWXYZÉÛË"
RC = "RobotoCondensed.ttf"
ROND = "Nunito.ttf"

if __name__ == "__main__":
    texte("classiques/anneaux", "heure", RC, 700, 60, CHIFFRES + ":", 4, 2)
    texte("classiques/anneaux", "heure_veille", RC, 200, 60, CHIFFRES + ":", 4, 2)
    texte("classiques/anneaux", "petit", RC, 700, 19, CHIFFRES + MAJ + " %,.-", 8, 1.6)
    n = 26
    icones("classiques/anneaux", "icones", n, {
        "F": mdi(0xF0238, n), "H": mdi(0xF02D1, n), "C": mdi(0xF0152, n, 1.05),
        "S": mdi(0xF0DFA, n), "P": mdi(0xF064C, n), "X": stress(n), "D": mdi(0xF034E, n), "B": mdi(0xF0820, n)})

    # ---- Nouvel An
    ACC = CHIFFRES + MAJ + " -"
    for d in ("fetes/rebours", "fetes/disco", "fetes/gatsby", "noel/sapin", "noel/neige", "noel/renne",
              "six-sept/mains", "six-sept/geste", "six-sept/neon", "six-sept/duel", "six-sept/foule"):
        texte(d, "heure_veille", RC, 200, 60, CHIFFRES + ":", 4, 2)
        texte(d, "petit", RC, 700, 17, ACC, 7, 1.5)
    texte("fetes/rebours", "grand", ROND, 900, 74, CHIFFRES, 4)
    texte("fetes/rebours", "moyen", ROND, 900, 44, "BONÉAE", 16)
    texte("fetes/rebours", "annee", ROND, 900, 27, CHIFFRES, 4)
    texte("fetes/rebours", "heure", RC, 700, 20, CHIFFRES + ":", 4, 1.5)
    texte("fetes/disco", "heure", "Monoton-Regular.ttf", 400, 64, CHIFFRES + ":", 6)
    texte("fetes/gatsby", "heure", "Limelight-Regular.ttf", 400, 62, CHIFFRES + ":", 6)
    texte("fetes/gatsby", "romain", "Limelight-Regular.ttf", 400, 19, "IVXLCDM", 4, 4)
    texte("six-sept/mains", "chiffres", ROND, 900, 104, "67", 4)
    texte("six-sept/mains", "heure", ROND, 900, 38, CHIFFRES + ":", 4)
    n = 76
    main = mdi(0xF18B6, n)
    icones("six-sept/mains", "mains", n, {"D": main, "G": main.transpose(Image.FLIP_LEFT_RIGHT)})

    # ---- 6-7
    for d, cap in (("geste", 31), ("neon", 30), ("duel", 27), ("foule", 28)):
        texte("six-sept/" + d, "heure", ROND, 900, cap, CHIFFRES + ":", 4)
        texte("six-sept/" + d, "annee", ROND, 900, 24, CHIFFRES, 4)
    neon()
    foule()

    # ---- Noël
    texte("noel/sapin", "heure", ROND, 900, 66, CHIFFRES, 4)
    texte("noel/neige", "heure", ROND, 900, 58, CHIFFRES + ":", 4)
    texte("noel/renne", "heure", ROND, 900, 36, CHIFFRES + ":", 4)
    texte("noel/renne", "nez", ROND, 900, 25, CHIFFRES + "-", 4)

    texte("classiques/jauges", "heure", ROND, 900, 84, CHIFFRES, 4, 0)
    texte("classiques/jauges", "heure_veille", ROND, 200, 84, CHIFFRES, 4, 0)
    texte("classiques/jauges", "titre", RC, 700, 19, MAJ + " ", 8, 0.6)
    texte("classiques/jauges", "valeur", RC, 400, 24, CHIFFRES + "%-", 4, 0.6)
    texte_incline("classiques/jauges", "incline_haut", RC, 400, 22, CHIFFRES + "%°-", 45)
    av = texte_incline("classiques/jauges", "incline_bas", RC, 400, 22, CHIFFRES + "%°-", -45)
    print("avances du texte incliné :", {c: av[c] for c in "0%°-"})
    n = 36
    icones("classiques/jauges", "icones", n, {
        "S": mdi(0xF0DFA, n), "B": mdi(0xF0820, n), "H": mdi(0xF02D1, n), "P": mdi(0xF064C, n), "X": stress(n),
        "0": soleil(n), "1": mdi(0xF0595, n), "2": mdi(0xF0590, n), "3": mdi(0xF0597, n), "4": mdi(0xF0598, n),
        "5": mdi(0xF0593, n), "6": mdi(0xF0591, n), "7": mdi(0xF059D, n), "8": mdi(0xF0594, n)})
