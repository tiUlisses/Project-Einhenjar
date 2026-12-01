#!/usr/bin/env python3
"""Gera a arte PLACEHOLDER do prologo em Fortaleza (escola, centro e Passeio Publico).

Tudo aqui e provisorio, no formato final, para o prologo ser jogavel antes da arte
de verdade (lote "Fortaleza piloto" do roadmap do elenco):

    assets/tiles/chao_prologo.png          grama e calcamento (atlas 64x32, 2 colunas)
    assets/sprites/prologo/<objeto>.png    arvore, banca, lousa, banco, palanque, cadeira,
                                           sobrado, sobrado_porta, vitrine, bueiro, alvo
    assets/sprites/alvo_treino.png         folha 8x8 (quadro 96x128) do alvo de treino
    assets/sprites/automato_lume.png       folha 8x8 do Automato de Lume (chefe-tutorial)

Uso:  python3 tools/gen_placeholders_prologo.py
"""
import math
import os
import random

from PIL import Image, ImageDraw

from gen_placeholders import TW, TH, iso_block, noise_tile, shade

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR = os.path.join(ROOT, "assets", "sprites")
PRO = os.path.join(SPR, "prologo")
TIL = os.path.join(ROOT, "assets", "tiles")
FW, FH = 96, 128
FOOT = (48, 116)


# ---------------------------------------------------------------- chao
def gen_tiles():
    tiles = [
        ("grama", (74, 98, 54), 0.22, None),
        ("calcada", (132, 124, 110), 0.18, "pedra"),
    ]
    atlas = Image.new("RGBA", (TW * len(tiles), TH), (0, 0, 0, 0))
    for i, (_n, c, v, p) in enumerate(tiles):
        atlas.alpha_composite(noise_tile(c, v, 101 + i * 13, p), (i * TW, 0))
    atlas.save(os.path.join(TIL, "chao_prologo.png"))


# ---------------------------------------------------------------- objetos
def arvore():
    """Castanhola de praca: tronco curto e copa larga em camadas."""
    img = Image.new("RGBA", (110, 130), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.polygon([(50, 126), (60, 126), (58, 70), (52, 70)], fill=(78, 56, 40))
    d.line([55, 84, 40, 66], fill=(78, 56, 40), width=4)
    d.line([56, 80, 72, 62], fill=(78, 56, 40), width=4)
    rnd = random.Random(7)
    for layer, (col, y0) in enumerate([((44, 70, 40), 56), ((58, 88, 48), 42), ((76, 108, 58), 28)]):
        for _ in range(9):
            cx = 55 + rnd.randint(-36 + layer * 8, 36 - layer * 8)
            cy = y0 + rnd.randint(-8, 10)
            r = rnd.randint(14, 20)
            d.ellipse([cx - r, cy - r * 0.8, cx + r, cy + r * 0.8], fill=col)
    img.save(os.path.join(PRO, "arvore.png"))


def banca():
    """Banca de feira: tabuleiro com toldo listrado."""
    img, dr = iso_block(1, 22, (150, 112, 70), (110, 80, 48), (92, 66, 38))
    full = Image.new("RGBA", (64, 92), (0, 0, 0, 0))
    full.alpha_composite(img, (0, 34))
    d = ImageDraw.Draw(full)
    for x in (6, 58):
        d.line([x, 8, x, 60], fill=(70, 50, 30), width=2)
    for i in range(6):
        col = (190, 60, 44) if i % 2 == 0 else (226, 214, 190)
        x0 = 2 + i * 10
        d.polygon([(x0, 14), (x0 + 10, 9), (x0 + 10, 21), (x0, 26)], fill=col)
    # frutas e sacos em cima
    for cx, cy, c in [(24, 46, (220, 150, 40)), (34, 50, (200, 60, 50)), (42, 46, (120, 160, 60))]:
        d.ellipse([cx - 5, cy - 4, cx + 5, cy + 4], fill=c)
    full.save(os.path.join(PRO, "banca.png"))


def lousa():
    """Lousa de precos de loja, num cavalete."""
    img = Image.new("RGBA", (44, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.line([8, 62, 14, 10], fill=(90, 66, 44), width=3)
    d.line([36, 62, 30, 10], fill=(90, 66, 44), width=3)
    d.rectangle([4, 6, 40, 38], fill=(34, 40, 36), outline=(110, 82, 54), width=2)
    for i, w in enumerate([22, 16, 26, 12]):
        d.line([9, 13 + i * 6, 9 + w, 13 + i * 6], fill=(214, 210, 200), width=1)
    img.save(os.path.join(PRO, "lousa.png"))


def banco():
    img, _dr = iso_block(1, 10, (120, 86, 54), (88, 62, 38), (72, 50, 30))
    full = Image.new("RGBA", (64, 52), (0, 0, 0, 0))
    full.alpha_composite(img, (0, 10))
    d = ImageDraw.Draw(full)
    d.line([6, 26, 32, 12], fill=(88, 62, 38), width=3)
    d.line([32, 12, 58, 26], fill=(72, 50, 30), width=3)
    full.save(os.path.join(PRO, "banco.png"))


def palanque():
    img, dr = iso_block(1, 18, (132, 98, 62), (98, 70, 44), (82, 58, 34))
    for i in range(4):
        dr.line([8 + i * 14, 16 + (i * 14) / 2 - 4, 8 + i * 14, 34 + (i * 14) / 2 - 4], fill=(70, 48, 28), width=1)
    full = Image.new("RGBA", (64, 74), (0, 0, 0, 0))
    full.alpha_composite(img, (0, 24))
    d = ImageDraw.Draw(full)
    # bandeirolas de festa
    for i in range(7):
        x = 4 + i * 9
        col = [(200, 60, 50), (230, 190, 70), (60, 110, 170)][i % 3]
        d.polygon([(x, 4 + i % 2), (x + 8, 4 + i % 2), (x + 4, 12 + i % 2)], fill=col)
    d.line([0, 4, 64, 5], fill=(60, 50, 40), width=1)
    full.save(os.path.join(PRO, "palanque.png"))


def cadeira():
    """Cadeira de espaldar alto do procurador."""
    img = Image.new("RGBA", (36, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rectangle([8, 4, 28, 40], fill=(70, 22, 24), outline=(150, 120, 50), width=2)
    d.polygon([(6, 40), (30, 40), (34, 48), (2, 48)], fill=(90, 30, 30))
    for x in (5, 31):
        d.line([x, 48, x, 62], fill=(60, 40, 24), width=3)
    img.save(os.path.join(PRO, "cadeira.png"))


def sobrado(nome, porta=False, vitrine=False):
    """Fachada caiada de sobrado (1 celula, alta)."""
    img, dr = iso_block(1, 64, (150, 70, 52), (222, 214, 196), (196, 186, 166))
    # barra de cor na base
    dr.polygon([(0, 16 + 52), (32, 32 + 52), (32, 32 + 64), (0, 16 + 64)], fill=(176, 140, 70))
    dr.polygon([(32, 32 + 52), (64, 16 + 52), (64, 16 + 64), (32, 32 + 64)], fill=(150, 118, 58))
    if porta:
        dr.polygon([(10, 16 + 5 + 24), (22, 16 + 11 + 24), (22, 16 + 11 + 60), (10, 16 + 5 + 60)], fill=(70, 46, 30))
    elif vitrine:
        dr.polygon([(4, 16 + 2 + 20), (28, 16 + 14 + 20), (28, 16 + 14 + 50), (4, 16 + 2 + 50)], fill=(60, 90, 110))
        for i in range(4):
            y = 16 + 4 + 26 + i * 6
            dr.line([7, y + 1, 24, y + 9], fill=(226, 220, 200), width=2)
    else:
        dr.polygon([(10, 16 + 5 + 22), (20, 16 + 10 + 22), (20, 16 + 10 + 40), (10, 16 + 5 + 40)], fill=(52, 80, 104))
        dr.polygon([(42, 16 + 10 + 22), (54, 16 + 4 + 22), (54, 16 + 4 + 40), (42, 16 + 10 + 40)], fill=(46, 70, 92))
    img.save(os.path.join(PRO, nome + ".png"))


def bueiro():
    """Boca de tunel de escoamento no chao do beco."""
    img = Image.new("RGBA", (TW, TH), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.polygon([(32, 4), (58, 16), (32, 28), (6, 16)], fill=(26, 24, 30))
    for i in range(5):
        x = 16 + i * 8
        d.line([x, 10 + abs(2 - i) * 1, x, 22 - abs(2 - i) * 1], fill=(80, 76, 84), width=2)
    d.polygon([(32, 4), (58, 16), (32, 28), (6, 16)], outline=(110, 104, 110))
    img.save(os.path.join(PRO, "bueiro.png"))


def alvo_img(shake=0):
    img = Image.new("RGBA", (FW, FH), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    fx, fy = FOOT
    d.ellipse([fx - 14, fy - 5, fx + 14, fy + 5], fill=(0, 0, 0, 90))
    d.line([fx, fy, fx, fy - 46], fill=(96, 70, 44), width=4)
    d.line([fx - 10, fy, fx, fy - 12], fill=(96, 70, 44), width=3)
    d.line([fx + 10, fy, fx, fy - 12], fill=(96, 70, 44), width=3)
    cx, cy = fx + shake, fy - 62
    for r, c in [(18, (226, 216, 190)), (13, (170, 50, 40)), (8, (226, 216, 190)), (3, (170, 50, 40))]:
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=c)
    d.ellipse([cx - 18, cy - 18, cx + 18, cy + 18], outline=(80, 60, 40), width=2)
    return img


def gen_alvo():
    sheet = Image.new("RGBA", (FW * 8, FH * 8), (0, 0, 0, 0))
    for row in range(8):
        for col in range(8):
            sheet.alpha_composite(alvo_img(3 if col == 7 else 0), (col * FW, row * FH))
    sheet.save(os.path.join(SPR, "alvo_treino.png"))


# ---------------------------------------------------------------- Automato de Lume
# Maquina de ferro alta com caldeira no peito (ficha do bestiario). Desenho 2D simples:
# frente (S, SE, SO), lado (L, O) e costas (N, NE, NO), espelhando para o lado esquerdo.
DIRS = ["L", "SE", "S", "SO", "O", "NO", "N", "NE"]
IRON = (74, 76, 84)
IRON_D = (48, 50, 58)
IRON_L = (112, 114, 124)
LUME = (120, 230, 255)


def automato_frame(dir_name, col):
    img = Image.new("RGBA", (FW, FH), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    fx, fy = FOOT
    walk = col in (1, 2, 3, 4)
    bob = [0, -2, 0, -2, 0][col] if walk else 0
    step = [0, 4, 0, -4, 0][col] if walk else 0
    atk = col in (5, 6)
    hurt = col == 7
    tilt = 3 if hurt else 0
    back = dir_name in ("N", "NE", "NO")
    side = dir_name in ("L", "O")
    d.ellipse([fx - 22, fy - 6, fx + 22, fy + 6], fill=(0, 0, 0, 100))
    # pernas (pistoes)
    for sx, off in ((-10, step), (10, -step)):
        x = fx + sx + tilt
        d.rectangle([x - 5, fy - 30 + off * 0.3, x + 5, fy - 2], fill=IRON_D)
        d.rectangle([x - 8, fy - 6, x + 8, fy + 1], fill=IRON)
    # tronco
    ty = fy - 30 + bob
    w = 18 if side else 24
    d.rounded_rectangle([fx - w + tilt, ty - 50, fx + w + tilt, ty], radius=8, fill=IRON, outline=IRON_D, width=2)
    # rebites
    for k in range(4):
        d.ellipse([fx - w + 4 + tilt, ty - 44 + k * 12, fx - w + 7 + tilt, ty - 41 + k * 12], fill=IRON_L)
    # caldeira de Lume no peito
    if not back:
        cx = fx + (6 if side else 0) + tilt
        r = 10 if not atk else 12
        d.ellipse([cx - r - 3, ty - 32 - r - 3, cx + r + 3, ty - 32 + r + 3], fill=IRON_D)
        d.ellipse([cx - r, ty - 32 - r, cx + r, ty - 32 + r], fill=LUME if not hurt else (255, 255, 255))
        d.ellipse([cx - r + 4, ty - 32 - r + 4, cx + r - 4, ty - 32 + r - 4], fill=(220, 250, 255))
    else:
        # chamine nas costas
        d.rectangle([fx - 6 + tilt, ty - 66, fx + 6 + tilt, ty - 44], fill=IRON_D)
        d.rectangle([fx - 8 + tilt, ty - 70, fx + 8 + tilt, ty - 64], fill=IRON)
    # cabeca (cupula com uma fresta)
    d.rounded_rectangle([fx - 12 + tilt, ty - 66, fx + 12 + tilt, ty - 48], radius=6, fill=IRON_L, outline=IRON_D, width=2)
    if not back:
        d.rectangle([fx - 8 + tilt + (4 if side else 0), ty - 60, fx + 8 + tilt + (4 if side else 0), ty - 56], fill=LUME)
    # bracos
    for sx in (-1, 1):
        if side and sx == -1:
            continue
        ax = fx + sx * (w + 6) + tilt
        if atk and col == 5:  # bracos erguidos
            d.rectangle([ax - 5, ty - 74, ax + 5, ty - 40], fill=IRON_D)
            d.rectangle([ax - 8, ty - 82, ax + 8, ty - 70], fill=IRON)
        elif atk:  # pancada no chao
            d.rectangle([ax - 5, ty - 40, ax + 5, ty - 12], fill=IRON_D)
            d.rectangle([ax - 8, ty - 14, ax + 8, ty - 2], fill=IRON)
        else:
            d.rectangle([ax - 5, ty - 46, ax + 5, ty - 14 + bob], fill=IRON_D)
            d.rectangle([ax - 7, ty - 16 + bob, ax + 7, ty - 6 + bob], fill=IRON)
    if dir_name in ("O", "SO", "NO"):
        img = img.transpose(Image.FLIP_LEFT_RIGHT)
        # o pe tem que ficar no mesmo pixel depois de espelhar
        shifted = Image.new("RGBA", (FW, FH), (0, 0, 0, 0))
        shifted.alpha_composite(img, (2 * FOOT[0] - FW, 0))
        img = shifted
    return img


def gen_automato():
    sheet = Image.new("RGBA", (FW * 8, FH * 8), (0, 0, 0, 0))
    for row, dn in enumerate(DIRS):
        for col in range(8):
            sheet.alpha_composite(automato_frame(dn, col), (col * FW, row * FH))
    sheet.save(os.path.join(SPR, "automato_lume.png"))


if __name__ == "__main__":
    os.makedirs(PRO, exist_ok=True)
    gen_tiles()
    arvore()
    banca()
    lousa()
    banco()
    palanque()
    cadeira()
    sobrado("sobrado")
    sobrado("sobrado_porta", porta=True)
    sobrado("vitrine", vitrine=True)
    bueiro()
    gen_alvo()
    gen_automato()
    print("placeholders do prologo ok")
