"""Génère toutes les icônes d'UsiFlow à partir d'une seule géométrie (engrenage).

Usage : python3 tool/generer_icones.py   (depuis la racine du dépôt, Pillow requis)

La même géométrie est dessinée dans l'application par `LogoUsiFlow`
(lib/features/commun/widgets.dart) : 12 dents, rayon de tête 0,36, rayon de pied 0,285,
alésage 0,12 avec rainure de clavette (proportions du côté de l'icône).
"""
import math
import os
from PIL import Image, ImageDraw

NAVY = (15, 42, 68, 255)       # #0F2A44
NAVY2 = (31, 95, 139, 255)     # #1F5F8B
AMBRE = (242, 179, 91, 255)    # #F2B35B
BLANC = (255, 255, 255, 255)
SS = 4  # suréchantillonnage pour des bords lisses

DENTS = 12
R_TETE = 0.36
R_PIED = 0.285
R_ALESAGE = 0.12
LARG_TETE = 0.42   # fraction du pas angulaire
LARG_PIED = 0.62


def contour_engrenage(cx, cy, echelle):
    pas = 2 * math.pi / DENTS
    pts = []
    for i in range(DENTS):
        a = i * pas - math.pi / 2
        for ang, r in (
            (a - LARG_PIED * pas / 2, R_PIED),
            (a - LARG_TETE * pas / 2, R_TETE),
            (a + LARG_TETE * pas / 2, R_TETE),
            (a + LARG_PIED * pas / 2, R_PIED),
        ):
            pts.append((cx + math.cos(ang) * r * echelle, cy + math.sin(ang) * r * echelle))
        # arc de pied jusqu'à la dent suivante
        debut = a + LARG_PIED * pas / 2
        fin = a + pas - LARG_PIED * pas / 2
        for k in range(1, 6):
            ang = debut + (fin - debut) * k / 6
            pts.append((cx + math.cos(ang) * R_PIED * echelle, cy + math.sin(ang) * R_PIED * echelle))
    return pts


AMBRE_FONCE = (217, 150, 52, 255)  # moyeu (relief)


def dessiner_engrenage(d, cx, cy, echelle, couleur, trou, moyeu=AMBRE_FONCE):
    d.polygon(contour_engrenage(cx, cy, echelle), fill=couleur)
    if moyeu is not None:
        for r0, c in ((0.215, moyeu), (0.19, couleur)):
            rr = r0 * echelle
            d.ellipse((cx - rr, cy - rr, cx + rr, cy + rr), fill=c)
    r = R_ALESAGE * echelle
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=trou)
    # rainure de clavette (en haut de l'alésage)
    k = 0.035 * echelle
    d.rectangle((cx - k, cy - r - 0.045 * echelle, cx + k, cy - r + k), fill=trou)


def icone_complete(taille, arrondi=True):
    S = taille * SS
    img = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    fond = Image.new('RGBA', (S, S))
    fd = ImageDraw.Draw(fond)
    for y in range(S):  # dégradé vertical bleu nuit → bleu acier très léger
        t = y / S * 0.35
        fd.line([(0, y), (S, y)], fill=tuple(int(NAVY[i] + (NAVY2[i] - NAVY[i]) * t) for i in range(3)) + (255,))
    masque = Image.new('L', (S, S), 0)
    md = ImageDraw.Draw(masque)
    if arrondi:
        md.rounded_rectangle((0, 0, S - 1, S - 1), radius=int(S * 0.22), fill=255)
    else:
        md.rectangle((0, 0, S, S), fill=255)
    img.paste(fond, (0, 0), masque)
    d = ImageDraw.Draw(img)
    dessiner_engrenage(d, S / 2, S / 2, S, AMBRE, NAVY)
    return img.resize((taille, taille), Image.LANCZOS)


def premier_plan(taille, couleur=AMBRE, trou=(0, 0, 0, 0)):
    """Calque Android adaptatif : engrenage dans la zone sûre (66/108)."""
    S = taille * SS
    img = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # diamètre de tête = 58 % du calque (zone sûre Android : 66/108 = 61 %)
    dessiner_engrenage(d, S / 2, S / 2, S * 0.58 / (2 * R_TETE), couleur, trou, moyeu=AMBRE_FONCE if couleur == AMBRE else None)
    return img.resize((taille, taille), Image.LANCZOS)


def main():
    racine = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    os.makedirs(os.path.join(racine, 'assets', 'branding'), exist_ok=True)
    icone_complete(1024).save(os.path.join(racine, 'assets', 'branding', 'usiflow_1024.png'))

    # Windows : .ico multi-résolution
    tailles = [16, 20, 24, 32, 40, 48, 64, 96, 128, 256]
    images = [icone_complete(t) for t in tailles]
    images[-1].save(os.path.join(racine, 'windows', 'runner', 'resources', 'app_icon.ico'),
                    sizes=[(t, t) for t in tailles], append_images=images[:-1])

    # Android : icônes classiques + adaptatives (Android 8+) + monochrome (Android 13+)
    res = os.path.join(racine, 'android', 'app', 'src', 'main', 'res')
    for dossier, t in (('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)):
        rep = os.path.join(res, f'mipmap-{dossier}')
        os.makedirs(rep, exist_ok=True)
        icone_complete(t).save(os.path.join(rep, 'ic_launcher.png'))
        p = round(t * 108 / 48)
        premier_plan(p).save(os.path.join(rep, 'ic_launcher_foreground.png'))
        premier_plan(p, couleur=BLANC).save(os.path.join(rep, 'ic_launcher_monochrome.png'))
    any_dpi = os.path.join(res, 'mipmap-anydpi-v26')
    os.makedirs(any_dpi, exist_ok=True)
    with open(os.path.join(any_dpi, 'ic_launcher.xml'), 'w') as f:
        f.write('''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome"/>
</adaptive-icon>
''')
    with open(os.path.join(res, 'values', 'ic_launcher_background.xml'), 'w') as f:
        f.write('''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#0F2A44</color>
</resources>
''')
    print('Icônes générées.')


if __name__ == '__main__':
    main()
