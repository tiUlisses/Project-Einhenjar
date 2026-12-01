#!/usr/bin/env python3
"""Gera os sprites e tiles PLACEHOLDER da demo.

Os personagens sao "bonecos de bolhas" desenhados num mini-render pseudo-3D,
em 8 direcoes, no mesmo formato de folha que os sprites pre-renderizados
finais vao usar (ver docs/arte-pipeline.md):

    folha = 8 linhas (direcoes) x 8 colunas (quadros), quadro 64x96
    direcoes (linha): 0=L, 1=SE, 2=S, 3=SO, 4=O, 5=NO, 6=N, 7=NE (angulo de tela)
    quadros (coluna): 0 parado, 1-4 andando, 5-6 ataque, 7 dano

Uso:  python3 tools/gen_placeholders.py   (escreve tiles e objetos em assets/)

Personagens e animais finais: ver tools/arte/ e docs/arte-pipeline.md.
"""
import math
import os
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR = os.path.join(ROOT, "assets", "sprites")
TIL = os.path.join(ROOT, "assets", "tiles")
FW, FH = 64, 96
COLS, ROWS = 8, 8
SS = 3  # supersampling

# ---------------------------------------------------------------- personagens
# cada personagem: cores e acessorios
CHARS = {
    "atirador": dict(coat=(38, 40, 52), coat2=(24, 25, 34), skin=(176, 124, 92), hat=(30, 26, 24),
                     hat_kind="aba", scarf=(150, 34, 30), legs=(46, 40, 36), weapon="garrucha", long_coat=True),
    "capanga": dict(coat=(110, 74, 44), coat2=(80, 52, 30), skin=(160, 110, 80), hat=(120, 80, 40),
                    hat_kind="couro", scarf=None, legs=(70, 60, 50), weapon="peixeira"),
    "capanga_rifle": dict(coat=(92, 86, 60), coat2=(66, 60, 40), skin=(150, 104, 76), hat=(110, 74, 36),
                          hat_kind="couro", scarf=(60, 60, 60), legs=(60, 54, 46), weapon="rifle"),
    "devedor": dict(coat=(30, 22, 40), coat2=(18, 12, 26), skin=(70, 60, 90), hat=None, hat_kind=None,
                    scarf=None, legs=(24, 18, 30), weapon="corrente", ghost=True),
    "cobrador": dict(coat=(16, 16, 20), coat2=(8, 8, 10), skin=(228, 224, 214), hat=(10, 10, 12),
                     hat_kind="cartola", scarf=(120, 100, 40), legs=(14, 14, 18), weapon="livro",
                     long_coat=True, faceless=True, scale=1.3),
    "tia_simoa": dict(coat=(176, 70, 42), coat2=(140, 50, 30), skin=(92, 58, 40), hat=(230, 200, 90),
                      hat_kind="turbante", scarf=(230, 200, 90), legs=(176, 70, 42), weapon=None, dress=True),
    "dragao": dict(coat=(220, 214, 196), coat2=(180, 170, 150), skin=(84, 54, 38), hat=(196, 168, 100),
                   hat_kind="palha", scarf=(40, 80, 140), legs=(120, 110, 96), weapon="remo"),
    "joana": dict(coat=(70, 96, 70), coat2=(50, 70, 50), skin=(80, 52, 36), hat=(200, 190, 170),
                  hat_kind="turbante", scarf=None, legs=(70, 96, 70), weapon=None, dress=True),
    "jangadeiro": dict(coat=(200, 190, 170), coat2=(160, 150, 130), skin=(110, 74, 52), hat=(190, 160, 96),
                       hat_kind="palha", scarf=None, legs=(90, 84, 74), weapon="remo"),
}

DIR_ANGLES = [i * 45.0 for i in range(8)]  # angulo de tela: 0=L, 90=S (y para baixo)


def shade(c, k):
    return tuple(max(0, min(255, int(v * k))) for v in c[:3])


def project(p, ox, oy, s):
    # p = (gx, gy, z) no chao; projecao isometrica 2:1
    return ox + p[0] * s, oy + p[1] * 0.5 * s - p[2] * s


def draw_char(name, cfg, d, frame):
    img = Image.new("RGBA", (FW * SS, FH * SS), (0, 0, 0, 0))
    dr = ImageDraw.Draw(img)
    sc = cfg.get("scale", 1.0)
    s = SS * sc
    ox, oy = FW * SS / 2, FH * SS - 10 * SS
    ang = math.radians(DIR_ANGLES[d])
    # frente no plano do chao (antes da projecao): tela (cos, sin) => chao (cos, 2*sin) normalizado
    fx, fy = math.cos(ang), math.sin(ang) * 2.0
    n = math.hypot(fx, fy)
    fx, fy = fx / n, fy / n
    rx, ry = -fy, fx  # direita
    walk = frame in (1, 2, 3, 4)
    ph = (frame - 1) * math.pi / 2 if walk else 0.0
    bob = abs(math.sin(ph)) * 1.2 if walk else 0.0
    atk = frame in (5, 6)
    hurt = frame == 7
    lean = 2.0 if frame == 6 else (-1.5 if hurt else 0.0)

    parts = []  # (depth, kind, args)

    def at(f, r, z):
        gx = fx * f + rx * r
        gy = fy * f + ry * r
        return (gx, gy, z)

    def blob(f, r, z, rad, col, flat=1.0):
        p = at(f, r, z)
        parts.append((p[1] + z * 0.001, "e", (p, rad, col, flat)))

    # sombra
    # (a sombra e desenhada pela engine, nao pelo sprite)

    coat, coat2, legs = cfg["coat"], cfg["coat2"], cfg["legs"]
    # pernas
    for side in (-1, 1):
        sw = math.sin(ph) * 5 * side if walk else 0
        if cfg.get("dress"):
            continue
        for z in (2, 7, 12):
            blob(sw * (1 - z / 16), side * 3.2, z, 3.2, shade(legs, 0.8 + z / 60))
    # saia/casaco longo
    if cfg.get("dress"):
        for i, z in enumerate((3, 8, 13, 18)):
            blob(0, 0, z + bob, 8.5 - i * 0.9, shade(coat, 0.75 + i * 0.07))
    elif cfg.get("long_coat"):
        for i, z in enumerate((9, 14)):
            blob(-1, 0, z + bob, 7.5 - i * 0.3, shade(coat2, 0.8 + i * 0.1))
    # tronco
    for i, z in enumerate((18, 23, 28)):
        blob(lean * i / 2, 0, z + bob, 7.2 - i * 0.4, shade(coat, 0.85 + i * 0.08))
    if cfg.get("scarf"):
        blob(1.5 + lean, 0, 31 + bob, 4.2, cfg["scarf"], 0.8)
    # bracos
    for side in (-1, 1):
        swing = -math.sin(ph) * 4 * side if walk else 0
        forward = 0
        if atk and side == 1:
            forward = 9 if frame == 6 else 5
        if cfg.get("weapon") in ("rifle", "remo") and side == -1:
            forward = 5
        for k, z in enumerate((28, 23, 19)):
            blob(swing * k / 2 + forward * k / 2 + lean, side * 8.5, z + bob + (forward * k / 4), 2.6,
                 shade(coat2, 0.9 + k * 0.05))
        if side == 1:
            hand = at(swing + forward * 1.2 + lean, 8.5, 18 + bob + forward * 0.6)
    # arma
    w = cfg.get("weapon")
    if w:
        hx, hy, hz = hand
        L = {"garrucha": 9, "peixeira": 8, "rifle": 18, "remo": 20, "livro": 0, "corrente": 12}[w]
        col = {"garrucha": (90, 80, 70), "peixeira": (200, 200, 210), "rifle": (80, 60, 40),
               "remo": (150, 110, 60), "livro": (90, 20, 20), "corrente": (110, 110, 120)}[w]
        if w == "livro":
            parts.append((hy + 0.5, "box", ((hx, hy, hz), 6, 4, (110, 16, 18))))
        else:
            tip = (hx + fx * L, hy + fy * L, hz + (2 if atk else 0))
            parts.append(((hy + tip[1]) / 2 + 0.2, "l", ((hx, hy, hz), tip, col, 2.2 if w != "corrente" else 1.6)))
            if atk and frame == 6 and w in ("garrucha", "rifle"):
                parts.append((tip[1] + 1, "e", (tip, 4.5, (255, 220, 120), 1.0)))
    # cabeca
    head_z = 36 + bob
    skin = cfg["skin"]
    hf = lean * 1.3
    blob(hf, 0, head_z, 5.6, skin)
    # rosto: olhos/nariz so quando olhando para a camera
    facing_cam = fy > -0.2
    if not cfg.get("faceless"):
        if facing_cam:
            for side in (-1, 1):
                blob(hf + 4.8, side * 2.0, head_z + 1, 0.9, (20, 16, 14))
    else:
        if facing_cam:
            blob(hf + 3.5, 0, head_z, 3.8, (240, 238, 230), 0.9)
    if cfg.get("ghost"):
        for side in (-1, 1):
            blob(hf + 4.8, side * 2.0, head_z + 1, 1.2, (200, 60, 255))
    hk, hc = cfg.get("hat_kind"), cfg.get("hat")
    if hk == "aba":
        blob(hf, 0, head_z + 4, 10.5, shade(hc, 0.9), 0.32)
        blob(hf, 0, head_z + 7, 5.0, hc)
    elif hk == "couro":
        blob(hf, 0, head_z + 4, 9.5, shade(hc, 0.9), 0.34)
        blob(hf, 0, head_z + 6.5, 5.0, hc)
        blob(hf + 4, 0, head_z + 6, 3.0, shade(hc, 1.2))
    elif hk == "cartola":
        blob(hf, 0, head_z + 4, 8.0, hc, 0.3)
        for z in (7, 10, 13, 16):
            blob(hf, 0, head_z + z, 4.6, shade(hc, 1.0 + z / 80))
        blob(hf, 0, head_z + 9, 4.8, cfg["scarf"], 0.4)
    elif hk == "palha":
        blob(hf, 0, head_z + 4, 11.0, hc, 0.25)
        blob(hf, 0, head_z + 6, 4.6, shade(hc, 1.1))
    elif hk == "turbante":
        blob(hf - 0.5, 0, head_z + 4, 6.2, hc)
        blob(hf - 1, 0, head_z + 7.5, 4.8, shade(hc, 1.08))

    parts.sort(key=lambda t: t[0])
    for _, kind, a in parts:
        if kind == "e":
            p, rad, col, flat = a
            x, y = project(p, ox, oy, s)
            rr = rad * s
            dr.ellipse([x - rr, y - rr * flat, x + rr, y + rr * flat], fill=col + (255,))
            # luz de topo
            hl = shade(col, 1.25)
            dr.ellipse([x - rr * 0.6, y - rr * flat * 0.9, x + rr * 0.3, y - rr * flat * 0.1], fill=hl + (110,))
        elif kind == "l":
            p0, p1, col, wd = a
            x0, y0 = project(p0, ox, oy, s)
            x1, y1 = project(p1, ox, oy, s)
            dr.line([x0, y0, x1, y1], fill=col + (255,), width=int(wd * s))
        elif kind == "box":
            p, wdt, hgt, col = a
            x, y = project(p, ox, oy, s)
            dr.rectangle([x - wdt * s / 2, y - hgt * s, x + wdt * s / 2, y], fill=col + (255,),
                         outline=(200, 170, 60, 255), width=SS)
    img = img.resize((FW, FH), Image.LANCZOS)
    if hurt:
        r, g, b, a = img.split()
        r = r.point(lambda v: min(255, v + 90))
        img = Image.merge("RGBA", (r, g, b, a))
    # contorno escuro (leitura no fundo noturno)
    a = img.split()[3]
    outline = a.filter(ImageFilter.MaxFilter(3))
    base = Image.new("RGBA", img.size, (8, 6, 10, 0))
    base.putalpha(outline.point(lambda v: 200 if v > 40 else 0))
    base.alpha_composite(img)
    return base


def gen_chars():
    os.makedirs(SPR, exist_ok=True)
    for name, cfg in CHARS.items():
        sheet = Image.new("RGBA", (FW * COLS, FH * ROWS), (0, 0, 0, 0))
        for d in range(ROWS):
            for f in range(COLS):
                sheet.alpha_composite(draw_char(name, cfg, d, f), (f * FW, d * FH))
        sheet.save(os.path.join(SPR, f"{name}.png"))
        print("sprite", name)


# ---------------------------------------------------------------- tiles
TW, TH = 64, 32


def diamond_mask():
    m = Image.new("L", (TW, TH), 0)
    ImageDraw.Draw(m).polygon([(TW / 2, 0), (TW, TH / 2), (TW / 2, TH), (0, TH / 2)], fill=255)
    return m


def noise_tile(base, var, seed, pattern=None):
    import random
    rnd = random.Random(seed)
    img = Image.new("RGBA", (TW, TH), base + (255,))
    px = img.load()
    for y in range(TH):
        for x in range(TW):
            k = 1 + (rnd.random() - 0.5) * var
            c = px[x, y]
            px[x, y] = (int(min(255, c[0] * k)), int(min(255, c[1] * k)), int(min(255, c[2] * k)), 255)
    dr = ImageDraw.Draw(img)
    if pattern == "pedra":
        for i in range(4):
            cx, cy = rnd.randint(6, TW - 6), rnd.randint(4, TH - 4)
            w, h = rnd.randint(7, 11), rnd.randint(4, 6)
            dr.ellipse([cx - w, cy - h, cx + w, cy + h], outline=shade(base, 0.82) + (255,))
    elif pattern == "tabua":
        for i in range(-TW, TW, 8):
            dr.line([i, 0, i + TH * 2, TH], fill=shade(base, 0.55) + (255,), width=1)
    elif pattern == "agua":
        for i in range(5):
            y = rnd.randint(4, TH - 4)
            x = rnd.randint(8, TW - 20)
            dr.arc([x, y - 2, x + 12, y + 3], 200, 340, fill=shade(base, 1.6) + (255,))
    out = Image.new("RGBA", (TW, TH), (0, 0, 0, 0))
    out.paste(img, (0, 0), diamond_mask())
    # borda sutil
    ImageDraw.Draw(out).polygon([(TW / 2, 0), (TW - 1, TH / 2), (TW / 2, TH - 1), (0, TH / 2)],
                                outline=shade(base, 0.7) + (120,))
    return out


TILES = [  # ordem = coluna no atlas
    ("pedra", (86, 82, 78), 0.25, "pedra"),
    ("tabua", (98, 70, 46), 0.2, "tabua"),
    ("areia", (150, 128, 96), 0.18, None),
    ("agua", (22, 44, 66), 0.15, "agua"),
    ("terra", (84, 64, 48), 0.25, None),
    ("piso", (60, 52, 46), 0.12, "tabua"),
]


def gen_tiles():
    os.makedirs(TIL, exist_ok=True)
    atlas = Image.new("RGBA", (TW * len(TILES), TH), (0, 0, 0, 0))
    for i, (n, c, v, p) in enumerate(TILES):
        atlas.alpha_composite(noise_tile(c, v, i * 17 + 3, p), (i * TW, 0))
    atlas.save(os.path.join(TIL, "chao.png"))
    print("tiles", [t[0] for t in TILES])


# ---------------------------------------------------------------- props
def iso_block(w_cells, h, top, left, right, roof=None):
    """bloco isometrico de w_cells x w_cells celulas e altura h px."""
    W = TW * w_cells
    H = TH * w_cells + h
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    dr = ImageDraw.Draw(img)
    cx = W / 2
    top_pts = [(cx, 0), (W, TH * w_cells / 2), (cx, TH * w_cells), (0, TH * w_cells / 2)]
    dr.polygon([(0, TH * w_cells / 2), (cx, TH * w_cells), (cx, TH * w_cells + h), (0, TH * w_cells / 2 + h)], fill=left)
    dr.polygon([(cx, TH * w_cells), (W, TH * w_cells / 2), (W, TH * w_cells / 2 + h), (cx, TH * w_cells + h)], fill=right)
    dr.polygon(top_pts, fill=top)
    return img, dr


def gen_props():
    os.makedirs(SPR, exist_ok=True)
    # caixote (1 celula, 26px)
    img, dr = iso_block(1, 26, (140, 104, 62), (100, 72, 42), (80, 56, 32))
    for x in (10, 22):
        dr.line([x, 16 + x / 2.0 - 5, x, 42 + x / 2.0 - 5], fill=(60, 40, 24), width=2)
    img.save(os.path.join(SPR, "caixote.png"))
    # barril
    b = Image.new("RGBA", (40, 52), (0, 0, 0, 0))
    d = ImageDraw.Draw(b)
    d.rectangle([6, 10, 34, 44], fill=(96, 62, 36))
    d.ellipse([6, 38, 34, 50], fill=(96, 62, 36))
    d.ellipse([6, 4, 34, 16], fill=(120, 82, 48))
    for y in (18, 34):
        d.line([6, y, 34, y], fill=(50, 50, 56), width=2)
    b.save(os.path.join(SPR, "barril.png"))
    # parede de armazem (bloco 2x2 alto)
    img, dr = iso_block(2, 90, (70, 60, 56), (110, 96, 80), (88, 76, 64))
    for i in range(3):
        y = 50 + i * 26
        dr.rectangle([18, y + 10 - i * 0, 30, y + 26], fill=(255, 190, 90) if i == 1 else (30, 30, 36))
    img.save(os.path.join(SPR, "armazem.png"))
    # parede de 1 celula (muro do armazem)
    img, dr = iso_block(1, 56, (64, 56, 52), (112, 98, 82), (90, 78, 66))
    dr.line([0, 16 + 20, 32, 32 + 20], fill=(70, 60, 50), width=1)
    dr.line([32, 32 + 20, 64, 16 + 20], fill=(60, 52, 44), width=1)
    img.save(os.path.join(SPR, "parede.png"))
    # poste de Lume
    p = Image.new("RGBA", (20, 90), (0, 0, 0, 0))
    d = ImageDraw.Draw(p)
    d.rectangle([8, 18, 12, 88], fill=(30, 30, 34))
    d.polygon([(3, 6), (17, 6), (15, 20), (5, 20)], fill=(40, 40, 46))
    d.rectangle([6, 9, 14, 18], fill=(150, 240, 255))
    p.save(os.path.join(SPR, "poste_lume.png"))
    # jangada com vela
    j = Image.new("RGBA", (110, 110), (0, 0, 0, 0))
    d = ImageDraw.Draw(j)
    d.polygon([(10, 92), (90, 76), (100, 84), (20, 102)], fill=(150, 112, 70))
    for k in range(5):
        d.line([14 + k * 17, 98 - k * 3, 22 + k * 17, 88 - k * 3], fill=(110, 80, 50), width=2)
    d.line([55, 86, 55, 12], fill=(90, 70, 50), width=3)
    d.polygon([(57, 12), (57, 80), (96, 70)], fill=(226, 220, 200))
    j.save(os.path.join(SPR, "jangada.png"))
    # mesa com livro-caixa
    img, dr = iso_block(1, 16, (110, 80, 50), (80, 56, 34), (66, 46, 28))
    dr.rectangle([24, 8, 40, 18], fill=(110, 16, 18), outline=(200, 170, 60))
    img.save(os.path.join(SPR, "mesa_livro.png"))
    # marcador de quest (!) e alvo
    m = Image.new("RGBA", (20, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(m)
    d.rectangle([7, 2, 13, 20], fill=(255, 210, 60), outline=(60, 40, 0))
    d.rectangle([7, 24, 13, 30], fill=(255, 210, 60), outline=(60, 40, 0))
    m.save(os.path.join(SPR, "marcador.png"))
    # moeda / item no chao
    c = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(c)
    d.ellipse([2, 4, 14, 12], fill=(220, 180, 60), outline=(120, 90, 20))
    c.save(os.path.join(SPR, "reis.png"))
    c = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(c)
    d.polygon([(8, 1), (14, 8), (8, 15), (2, 8)], fill=(120, 230, 255), outline=(30, 90, 120))
    c.save(os.path.join(SPR, "lume.png"))
    print("props ok")


if __name__ == "__main__":
    import sys
    # Os personagens agora saem da pipeline do Blender (tools/arte/). Os bonecos de
    # bolhas antigos (64x96) so sao gerados com --personagens-antigos.
    if "--personagens-antigos" in sys.argv:
        gen_chars()
    gen_tiles()
    gen_props()
